 package com.bike.controller;

import java.io.IOException;
import java.net.URLEncoder;
import java.sql.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import com.bike.util.DBConnection;

@WebServlet("/WhatsAppBillServlet")
public class WhatsAppBillServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");
        if(idParam == null || idParam.isEmpty()) {
            response.sendRedirect("viewPayments");
            return;
        }

        try {
            int paymentId = Integer.parseInt(idParam);

            String custName  = "";
            String phone     = "";
            String bikeNo    = "";
            String status    = "";
            double totalAmt  = 0;
            String shopName  = "BikeCare";
            StringBuilder serviceLines = new StringBuilder();

            try (Connection con = DBConnection.getConnection()) {

                // 1. Payment + shop details
                PreparedStatement ps1 = con.prepareStatement(
                    "SELECT p.name, p.phone, p.bike_no, p.status, p.amount, " +
                    "sp.shop_name " +
                    "FROM payments p " +
                    "LEFT JOIN shop_profiles sp ON sp.owner_id = p.owner_id " +
                    "WHERE p.id = ? LIMIT 1");
                ps1.setInt(1, paymentId);
                ResultSet rs1 = ps1.executeQuery();
                if(rs1.next()) {
                    custName = rs1.getString("name")    != null ? rs1.getString("name")     : "";
                    phone    = rs1.getString("phone")   != null ? rs1.getString("phone")    : "";
                    bikeNo   = rs1.getString("bike_no") != null ? rs1.getString("bike_no")  : "";
                    status   = rs1.getString("status")  != null ? rs1.getString("status")   : "Pending";
                    totalAmt = rs1.getDouble("amount");
                    if(rs1.getString("shop_name") != null) shopName = rs1.getString("shop_name");
                }

                // 2. Service entry details
                PreparedStatement ps2 = con.prepareStatement(
                    "SELECT product_name, product_cost, labour_cost, total_amount " +
                    "FROM service_entry WHERE payment_id = ? ORDER BY id ASC");
                ps2.setInt(1, paymentId);
                ResultSet rs2 = ps2.executeQuery();

                while(rs2.next()) {
                    String svc    = rs2.getString("product_name") != null ? rs2.getString("product_name") : "-";
                    double parts  = rs2.getDouble("product_cost");
                    double labour = rs2.getDouble("labour_cost");
                    double total  = rs2.getDouble("total_amount");
                    // ✅ Service row - total இல்லாம
                    serviceLines.append("  • ").append(svc)
                                .append(" | Parts: Rs.").append((int)parts)
                                .append(" | Labour: Rs.").append((int)labour)
                                .append("\n");
                }
            }

            // 3. Build WhatsApp message
            String msg =
                "Hi " + custName + ",\n\n" +
                "*Invoice from " + shopName + "*\n" +
                "BMS-" + paymentId + " | " + bikeNo + "\n" +
                "-------------------------------\n" +
                "*Services:*\n" +
                (serviceLines.length() > 0 ? serviceLines.toString() : "  General Service\n") +
                "-------------------------------\n" +
                "*Total Amount: Rs." + totalAmt + "*\n" +
                "*Status: " + status.toUpperCase() + "*\n\n" +
                "Please pay at your earliest convenience.\n" +
                "Thank you! - BikeCare";

            // 4. Redirect to WhatsApp
            String encoded = URLEncoder.encode(msg, "UTF-8");
            String waUrl = "https://wa.me/91" + phone + "?text=" + encoded;
            response.sendRedirect(waUrl);

        } catch(Exception e) {
            e.printStackTrace();
            response.sendRedirect("viewPayments?error=whatsapp_error");
        }
    }
}