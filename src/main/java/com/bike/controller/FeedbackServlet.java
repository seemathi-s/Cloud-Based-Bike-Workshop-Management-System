 package com.bike.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import com.bike.util.DBConnection;

@WebServlet("/FeedbackServlet")
public class FeedbackServlet extends HttpServlet {
    
    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String name = request.getParameter("name");
        String role = request.getParameter("role");
        int rating = Integer.parseInt(request.getParameter("rating"));
        String message = request.getParameter("message");
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "INSERT INTO feedback (name, role, rating, message) VALUES (?, ?, ?, ?)";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, name);
            ps.setString(2, role);
            ps.setInt(3, rating);
            ps.setString(4, message);
            ps.executeUpdate();
            
            // ✅ PRG Pattern - Redirect to home page with success message
            response.sendRedirect("index.jsp?feedback=success");
            
        } catch(Exception e) {
            e.printStackTrace();
            response.sendRedirect("feedback.jsp?error=failed");
        }
    }
}