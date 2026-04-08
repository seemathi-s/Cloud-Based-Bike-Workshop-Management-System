 package com.bike.controller;

import com.bike.dao.UserDAO;
import com.bike.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/SetupPasswordServlet")
public class SetupPasswordServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String phone           = request.getParameter("phone");
        String username        = request.getParameter("username");
        String password        = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        // Null / empty check
        if (phone == null || username == null || password == null ||
            phone.trim().isEmpty() || username.trim().isEmpty() || password.trim().isEmpty()) {
            response.sendRedirect("setupPassword.jsp?phone=" + phone + "&error=All fields are required");
            return;
        }

        // Password match check
        if (!password.equals(confirmPassword)) {
            response.sendRedirect("setupPassword.jsp?phone=" + phone + "&error=Passwords do not match");
            return;
        }

        // Username length check
        if (username.trim().length() < 3) {
            response.sendRedirect("setupPassword.jsp?phone=" + phone + "&error=Username must be at least 3 characters");
            return;
        }

        UserDAO userDAO = new UserDAO();

        // Username already taken check
        User existingUser = userDAO.findUserByUsername(username.trim());
        if (existingUser != null) {
            response.sendRedirect("setupPassword.jsp?phone=" + phone + "&error=Username already taken. Choose another.");
            return;
        }

        // Setup account in DB
        boolean success = userDAO.setupCustomerAccount(phone, username.trim(), password);

        if (success) {
            // Auto login — set session
            User user = userDAO.checkLogin(username.trim(), password);
            if (user != null) {
                HttpSession session = request.getSession();
                session.setAttribute("userID",     user.getId());
                session.setAttribute("userName",   user.getUsername());
                session.setAttribute("userRole",   user.getRole());
                session.setAttribute("customerId", user.getId());

                // ✅ index.jsp-க்கு போகும் — "Get Started" button-ல் "View Customer Dashboard" show ஆகும்
                response.sendRedirect("index.jsp");
            } else {
                response.sendRedirect("login.jsp?message=Account created! Please login.");
            }
        } else {
            response.sendRedirect("setupPassword.jsp?phone=" + phone + "&error=Setup failed. Please try again.");
        }
    }
}