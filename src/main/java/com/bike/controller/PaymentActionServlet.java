  package com.bike.controller;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import com.bike.util.DBConnection;
@WebServlet("/PaymentActionServlet")
public class PaymentActionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Integer ownerId = (Integer) session.getAttribute("owner_id");
        if (ownerId == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        String action = request.getParameter("action");
        String id = request.getParameter("id");
        String customerId = request.getParameter("customerId");
        String customerPhone = request.getParameter("phone");
        try (Connection con = DBConnection.getConnection()) { 
            
            // If this is a new payment (add), get customer_id from phone
            if ("add".equals(action)) {
                // Get customer_id from customers table using phone
                String getCustomerSql = "SELECT id FROM customers WHERE phone = ?";
                try (PreparedStatement ps = con.prepareStatement(getCustomerSql)) {
                    ps.setString(1, customerPhone);
                    ResultSet rs = ps.executeQuery();
                    
                    int custId = 0;
                    if(rs.next()) {
                        custId = rs.getInt("id"); // This will be 3 for kokila
                    }
                    
                    // Insert with correct customer_id
                    String insertSql = "INSERT INTO payments (customer_id, name, phone, bike_no, amount, status, owner_id) VALUES (?, ?, ?, ?, ?, 'Pending', ?)";
                    try (PreparedStatement insertPs = con.prepareStatement(insertSql)) {
                        insertPs.setInt(1, custId); // Set customer_id properly!
                        insertPs.setString(2, request.getParameter("name"));
                        insertPs.setString(3, customerPhone);
                        insertPs.setString(4, request.getParameter("bikeNo"));
                        insertPs.setDouble(5, Double.parseDouble(request.getParameter("amount")));
                        insertPs.setInt(6, ownerId);
                        insertPs.executeUpdate();
                    }
                }
            }
            // For marking as paid
            else if ("paid".equals(action)) {
                String sql = "UPDATE payments SET status = 'Paid' WHERE id = ? AND owner_id = ?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, Integer.parseInt(id));
                    ps.setInt(2, ownerId); 
                    ps.executeUpdate();
                }
            }
            // For delete
            else if ("delete".equals(action)) {
                String sql = "UPDATE payments SET is_deleted = 1 WHERE id = ? AND owner_id = ?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, Integer.parseInt(id));
                    ps.setInt(2, ownerId);
                    ps.executeUpdate();
                }
            }
            
        } catch (Exception e) {
            e.printStackTrace();
        }
        response.sendRedirect("viewPayments"); 
    }
}    