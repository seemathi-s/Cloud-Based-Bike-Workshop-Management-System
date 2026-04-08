 package com.bike.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import com.bike.util.DBConnection;

@WebServlet("/ViewInvoiceServlet")
public class ViewInvoiceServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();

        Integer userId  = (Integer) session.getAttribute("userID");
        String  role    = (String)  session.getAttribute("userRole");

        if(userId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // ✅ Role-based check
        boolean isOwner = "SHOP OWNER".equalsIgnoreCase(role);

        // Support both ?id= and ?paymentId=
        String idParam = request.getParameter("id");
        if(idParam == null || idParam.isEmpty()) {
            idParam = request.getParameter("paymentId");
        }

        if(idParam == null || idParam.isEmpty()) {
            response.sendRedirect(isOwner ? "viewPayments" : "customerDashboard");
            return;
        }

        try {
            int paymentId = Integer.parseInt(idParam);
            Connection con = DBConnection.getConnection();

            PreparedStatement ps;

            if(isOwner) {
                // ✅ Owner - owner_id check
                String sql = "SELECT p.*, s.product_name, s.product_cost, s.labour_cost " +
                             "FROM payments p " +
                             "JOIN service_entry s ON p.id = s.payment_id " +
                             "WHERE p.id = ? AND p.owner_id = ?";
                ps = con.prepareStatement(sql);
                ps.setInt(1, paymentId);
                ps.setInt(2, userId);
            } else {
                // ✅ Customer - customer_id check
                String sql = "SELECT p.*, s.product_name, s.product_cost, s.labour_cost " +
                             "FROM payments p " +
                             "JOIN service_entry s ON p.id = s.payment_id " +
                             "WHERE p.id = ? AND p.customer_id = ?";
                ps = con.prepareStatement(sql);
                ps.setInt(1, paymentId);
                ps.setInt(2, userId);
            }

            ResultSet rs = ps.executeQuery();
            request.setAttribute("billData", rs);
            request.setAttribute("isOwner", isOwner);
            request.getRequestDispatcher("invoice.jsp").forward(request, response);

        } catch(Exception e) {
            e.printStackTrace();
            response.sendRedirect(isOwner ? "viewPayments" : "customerDashboard");
        }
    }
}