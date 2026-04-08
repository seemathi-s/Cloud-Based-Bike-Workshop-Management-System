package com.bike.controller;

import com.bike.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.*;

@WebServlet("/adminUserAction")
public class AdminUserActionServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // ✅ Admin session check
        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("userRole"))) {
            response.sendRedirect("login.jsp?error=Access Denied");
            return;
        }

        String action = request.getParameter("action"); // block / unblock / delete
        String userId = request.getParameter("id");

        if (action == null || userId == null) {
            response.sendRedirect("adminDashboard");
            return;
        }

        int id;
        try {
            id = Integer.parseInt(userId);
        } catch (Exception e) {
            response.sendRedirect("adminDashboard");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            if ("block".equals(action)) {
                // ✅ Block user — is_active = 0
                PreparedStatement ps = con.prepareStatement(
                    "UPDATE users SET is_active = 0 WHERE id = ?");
                ps.setInt(1, id);
                ps.executeUpdate();
                response.sendRedirect("adminDashboard?msg=blocked&section=users");

            } else if ("unblock".equals(action)) {
                // ✅ Unblock user — is_active = 1
                PreparedStatement ps = con.prepareStatement(
                    "UPDATE users SET is_active = 1 WHERE id = ?");
                ps.setInt(1, id);
                ps.executeUpdate();
                response.sendRedirect("adminDashboard?msg=unblocked&section=users");

            } else if ("delete".equals(action)) {
                // ✅ Delete user
                PreparedStatement ps = con.prepareStatement(
                    "DELETE FROM users WHERE id = ?");
                ps.setInt(1, id);
                ps.executeUpdate();
                response.sendRedirect("adminDashboard?msg=deleted&section=users");

            } else {
                response.sendRedirect("adminDashboard");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("adminDashboard?msg=error");
        }
    }
}