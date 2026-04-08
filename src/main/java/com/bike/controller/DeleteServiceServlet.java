 package com.bike.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import com.bike.util.DBConnection;

@WebServlet("/DeleteServiceServlet")
public class DeleteServiceServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String srvId = request.getParameter("srvId"); 

        if (srvId == null || srvId.isEmpty()) {
            response.sendRedirect("addcustomer.jsp?status=id_error");
            return;
        }

        Connection con = null;
        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false); // Transaction Start

            // 1. Get Customer ID from 'service_entry' table
            int customerId = -1;
            String getCustSql = "SELECT customer_id FROM service_entry WHERE id = ?";
            PreparedStatement ps0 = con.prepareStatement(getCustSql);
            ps0.setString(1, srvId);
            ResultSet rs = ps0.executeQuery();
            if(rs.next()) {
                customerId = rs.getInt("customer_id");
            }

            // 2. Delete from service_entry table
            String sql1 = "DELETE FROM service_entry WHERE id = ?";
            PreparedStatement ps1 = con.prepareStatement(sql1);
            ps1.setString(1, srvId);
            ps1.executeUpdate();

            // 3. Delete from customers table
            // Note: If you want to delete the whole customer profile
            if(customerId != -1) {
                String sql2 = "DELETE FROM customers WHERE id = ?";
                PreparedStatement ps2 = con.prepareStatement(sql2);
                ps2.setInt(1, customerId);
                ps2.executeUpdate();
                
                // 4. Delete from users table (Optional, but recommended for clean DB)
                String sql3 = "DELETE FROM users WHERE id = ?";
                PreparedStatement ps3 = con.prepareStatement(sql3);
                ps3.setInt(1, customerId);
                ps3.executeUpdate();
            }

            con.commit(); 
            response.sendRedirect("addcustomer.jsp?status=deleted");

        } catch (Exception e) {
            if (con != null) try { con.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            e.printStackTrace();
            response.sendRedirect("addcustomer.jsp?status=error");
        } finally {
            try { if (con != null) con.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
    }
}