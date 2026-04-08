 package com.bike.controller;

import com.bike.dao.PaymentDAO;
import com.bike.model.Payment;
import java.io.IOException;
import java.sql.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import com.bike.util.DBConnection;

@WebServlet("/SendReminderServlet")
public class SendReminderServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String paymentIdStr = request.getParameter("paymentId");
            String custIdStr    = request.getParameter("custId");

            if(paymentIdStr == null || paymentIdStr.isEmpty() ||
               custIdStr    == null || custIdStr.isEmpty()) {
                response.sendRedirect("viewPayments?error=Invalid+parameters");
                return;
            }

            int paymentId = Integer.parseInt(paymentIdStr);
            int custId    = Integer.parseInt(custIdStr);

            PaymentDAO payDAO = new PaymentDAO();
            Payment payment   = payDAO.getPaymentById(paymentId);

            if(payment == null) {
                response.sendRedirect("viewPayments?error=Payment+not+found");
                return;
            }

            String shopName = null, serviceType = null, serviceDate = null;
            try (Connection con = DBConnection.getConnection()) {
                String sql = "SELECT sp.shop_name, " +
                             "GROUP_CONCAT(DISTINCT se.service_type ORDER BY se.id SEPARATOR ', ') AS service_types, " +
                             "DATE(p.created_at) AS service_date " +
                             "FROM payments p " +
                             "LEFT JOIN shop_profiles sp ON sp.owner_id = p.owner_id " +
                             "LEFT JOIN service_entry se ON se.payment_id = p.id " +
                             "WHERE p.id = ? " +
                             "GROUP BY p.id, sp.shop_name, DATE(p.created_at)";
                PreparedStatement ps = con.prepareStatement(sql);
                ps.setInt(1, paymentId);
                ResultSet rs = ps.executeQuery();
                if(rs.next()) {
                    shopName    = rs.getString("shop_name");
                    serviceType = rs.getString("service_types");
                    serviceDate = rs.getString("service_date");
                }
            } catch(Exception e) { e.printStackTrace(); }

            request.setAttribute("paymentId",    paymentId);
            request.setAttribute("customerId",   custId);
            request.setAttribute("customerName", payment.getName());
            request.setAttribute("phone",        maskPhone(payment.getPhone()));
            request.setAttribute("realPhone",    payment.getPhone());
            request.setAttribute("amount",       payment.getAmount());
            request.setAttribute("billNo",       "BMS-" + paymentId);
            request.setAttribute("ownerId",      payment.getOwnerId());
            request.setAttribute("status",       payment.getStatus() != null ? payment.getStatus() : "Pending");
            request.setAttribute("shopName",     shopName    != null ? shopName    : "Bike Smart");
            request.setAttribute("serviceType",  serviceType != null ? serviceType : "General Service");
            request.setAttribute("serviceDate",  serviceDate != null ? serviceDate : "-");

            request.getRequestDispatcher("reminderPopup.jsp").forward(request, response);

        } catch(Exception e) {
            e.printStackTrace();
            response.sendRedirect("viewPayments");
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String action        = request.getParameter("action");
            String paymentIdStr  = request.getParameter("paymentId");
            String customerIdStr = request.getParameter("customerId");
            String ownerIdStr    = request.getParameter("ownerId");

            int paymentId  = (paymentIdStr  != null && !paymentIdStr.isEmpty())  ? Integer.parseInt(paymentIdStr)  : 0;
            int customerId = (customerIdStr != null && !customerIdStr.isEmpty()) ? Integer.parseInt(customerIdStr) : 0;
            int ownerId    = (ownerIdStr    != null && !ownerIdStr.isEmpty())    ? Integer.parseInt(ownerIdStr)    : 0;

            if("send".equals(action) && paymentId > 0) {

                try (Connection con = DBConnection.getConnection()) {

                    // Payment details fetch
                    String custName = "", phone = "", bikeNo = "", shopName = "BikeCare";
                    double amount = 0;
                    String status = "Pending";

                    PreparedStatement pPs = con.prepareStatement(
                        "SELECT p.name, p.phone, p.bike_no, p.amount, p.status, " +
                        "sp.shop_name FROM payments p " +
                        "LEFT JOIN shop_profiles sp ON sp.owner_id = p.owner_id " +
                        "WHERE p.id = ? LIMIT 1");
                    pPs.setInt(1, paymentId);
                    ResultSet pRs = pPs.executeQuery();
                    if(pRs.next()) {
                        custName = pRs.getString("name")     != null ? pRs.getString("name")     : "";
                        phone    = pRs.getString("phone")    != null ? pRs.getString("phone")    : "";
                        bikeNo   = pRs.getString("bike_no")  != null ? pRs.getString("bike_no")  : "";
                        amount   = pRs.getDouble("amount");
                        status   = pRs.getString("status")   != null ? pRs.getString("status")   : "Pending";
                        if(pRs.getString("shop_name") != null) shopName = pRs.getString("shop_name");
                    }

                    // ✅ WhatsApp message
                    String message =
                        "Hi " + custName + ",\n\n" +
                        "*Payment Reminder from " + shopName + "*\n" +
                        "--------------------------------\n" +
                        "*Bill No:* BMS-" + paymentId + "\n" +
                        "*Bike No:* " + bikeNo + "\n" +
                        "*Amount Due:* Rs." + amount + "\n" +
                        "*Status:* " + status.toUpperCase() + "\n" +
                        "--------------------------------\n\n" +
                        "Please pay at your earliest convenience.\n" +
                        "Thank you! - BikeCare";

                    // ✅ reminder_messages table-ல insert பண்ணு (customer dashboard inbox)
                    PreparedStatement insPs = con.prepareStatement(
                        "INSERT INTO reminder_messages " +
                        "(payment_id, customer_id, owner_id, message, reminder_day, is_read) " +
                        "VALUES (?, ?, ?, ?, 1, 0)");
                    insPs.setInt(1, paymentId);
                    insPs.setInt(2, customerId);
                    insPs.setInt(3, ownerId);
                    insPs.setString(4, message);
                    insPs.executeUpdate();

                    // ✅ payments table update
                    PreparedStatement updPs = con.prepareStatement(
                        "UPDATE payments SET reminder_sent = 1, reminder_viewed = 0, " +
                        "reminder_count = reminder_count + 1, last_reminder_date = CURDATE() " +
                        "WHERE id = ?");
                    updPs.setInt(1, paymentId);
                    updPs.executeUpdate();

                } catch(Exception e) { e.printStackTrace(); }
            }

            response.sendRedirect("viewPayments?reminderSent=BMS-" + paymentId);

        } catch(Exception e) {
            e.printStackTrace();
            response.sendRedirect("viewPayments");
        }
    }

    private String maskPhone(String phone) {
        if(phone != null && phone.length() >= 10) {
            return phone.substring(0, 2) + "*****" + phone.substring(7);
        }
        return "XXXXXXXXXX";
    }
}
