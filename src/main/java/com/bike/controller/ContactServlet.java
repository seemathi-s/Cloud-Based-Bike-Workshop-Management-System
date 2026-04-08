 package com.bike.controller;

import com.bike.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.*;

@WebServlet("/contactServlet")
public class ContactServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name    = request.getParameter("name");
        String email   = request.getParameter("email");
        String subject = request.getParameter("subject");
        String message = request.getParameter("message");

        // ✅ Null check
        if (name == null || email == null || subject == null || message == null ||
            name.trim().isEmpty() || message.trim().isEmpty()) {
            response.sendRedirect("index.jsp?contact=error");
            return;
        }

        String sql = "INSERT INTO contact_messages (name, email, subject, message) VALUES (?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, name.trim());
            ps.setString(2, email.trim());
            ps.setString(3, subject.trim());
            ps.setString(4, message.trim());
            ps.executeUpdate();

            // ✅ Success → index.jsp-ல் success message
            response.sendRedirect("index.jsp?contact=success");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("index.jsp?contact=error");
        }
    }
}