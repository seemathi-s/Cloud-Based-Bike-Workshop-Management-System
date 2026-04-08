 package com.bike.controller;

import com.bike.dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Random;

@WebServlet("/SendOTPServlet")
public class SendOTPServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String phone = request.getParameter("phone");
        
        if(phone == null || phone.trim().isEmpty()) {
            response.sendRedirect("customerVerify.jsp?error=Phone number required");
            return;
        }
        
        // Check if user exists
        UserDAO userDAO = new UserDAO();
        boolean exists = userDAO.userExists(phone);
        
        if(!exists) {
            response.sendRedirect("signup.jsp?phone=" + phone + "&error=No account found with this number");
            return;
        }
        
        // Generate 6-digit OTP
        String otp = String.format("%06d", new Random().nextInt(999999));
        
        // Store in session
        HttpSession session = request.getSession();
        session.setAttribute("otp", otp);
        session.setAttribute("otpPhone", phone);
        session.setAttribute("otpTime", System.currentTimeMillis());
        
        // In production: Send SMS here
        System.out.println("=================================");
        System.out.println("OTP for " + phone + " is: " + otp);
        System.out.println("=================================");
        
        // For demo, auto fill OTP in URL (remove in production)
        response.sendRedirect("verifyOTP.jsp?phone=" + phone + "&demo=" + otp);
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Handle resend OTP
        String resend = request.getParameter("resend");
        if(resend != null) {
            HttpSession session = request.getSession();
            String phone = (String) session.getAttribute("otpPhone");
            
            if(phone != null) {
                // Generate new OTP
                String otp = String.format("%06d", new Random().nextInt(999999));
                session.setAttribute("otp", otp);
                session.setAttribute("otpTime", System.currentTimeMillis());
                
                System.out.println("=================================");
                System.out.println("NEW OTP for " + phone + " is: " + otp);
                System.out.println("=================================");
                
                response.sendRedirect("verifyOTP.jsp?phone=" + phone + "&demo=" + otp);
                return;
            }
        }
        response.sendRedirect("customerVerify.jsp");
    }
}