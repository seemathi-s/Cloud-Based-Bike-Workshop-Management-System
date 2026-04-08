 package com.bike.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import com.bike.util.DBConnection;

@WebServlet("/UpdateCustomerServlet")
public class UpdateCustomerServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Form Data fetch panrom
        String id = request.getParameter("id");
        String name = request.getParameter("name");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String bikeModel = request.getParameter("bikeModel");
        String bikeNumber = request.getParameter("bikeNumber");

        Connection con = null;
        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false); // Transaction start (Safety-ku)

            // 1. Update USERS table (Phone & Email change aana sync aaganum)
            String userSql = "UPDATE users SET username=?, phone=?, email=? WHERE id=?";
            PreparedStatement psUser = con.prepareStatement(userSql);
            psUser.setString(1, phone); // Username-ah phone-ah vechirukkom
            psUser.setString(2, phone);
            psUser.setString(3, email);
            psUser.setString(4, id);
            psUser.executeUpdate();

            // 2. Update CUSTOMERS table
            String custSql = "UPDATE customers SET name=?, phone=?, email=?, bike_model=?, bike_number=? WHERE id=?";
            PreparedStatement psCust = con.prepareStatement(custSql);
            psCust.setString(1, name);
            psCust.setString(2, phone);
            psCust.setString(3, email);
            psCust.setString(4, bikeModel);
            psCust.setString(5, bikeNumber);
            psCust.setString(6, id);
            psCust.executeUpdate();

            // 3. Update SERVICE_ENTRY table (Dashboard sync-ku idhu mukhkiyam)
            // Name, Phone, Bike No ingayum maaranum appo thaan bill correct-aa varum
            String servSql = "UPDATE service_entry SET customer_name=?, phone=?, bike_number=?, bike_model=? WHERE customer_id=?";
            PreparedStatement psServ = con.prepareStatement(servSql);
            psServ.setString(1, name);
            psServ.setString(2, phone);
            psServ.setString(3, bikeNumber);
            psServ.setString(4, bikeModel);
            psServ.setString(5, id);
            psServ.executeUpdate();

            con.commit(); // Ellaam ok-na save pannu
            response.sendRedirect("addcustomer.jsp?status=updated");

        } catch (Exception e) {
            if (con != null) try { con.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            e.printStackTrace();
            response.sendRedirect("addcustomer.jsp?status=error");
        } finally {
            try { if (con != null) con.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
    }
}