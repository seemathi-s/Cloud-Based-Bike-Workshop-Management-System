 package com.bike.controller;

import com.bike.dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/VerifyOTPServlet")
public class VerifyOTPServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String phone      = request.getParameter("phone");
        String enteredOtp = request.getParameter("otp");

        HttpSession session = request.getSession();
        String storedOtp = (String) session.getAttribute("otp");
        String otpPhone  = (String) session.getAttribute("otpPhone");
        Long   otpTime   = (Long)   session.getAttribute("otpTime");

        // Null check
        if (phone == null || phone.trim().isEmpty() ||
            enteredOtp == null || enteredOtp.trim().isEmpty()) {
            response.sendRedirect("signup.jsp?error=Invalid request");
            return;
        }

        // Phone mismatch check
        if (otpPhone == null || !phone.equals(otpPhone)) {
            response.sendRedirect("signup.jsp?error=Phone number mismatch. Try again.");
            return;
        }

        // OTP expiry check (5 minutes)
        long currentTime = System.currentTimeMillis();
        if (otpTime == null || (currentTime - otpTime) > 5 * 60 * 1000L) {
            response.sendRedirect("verifyOTP.jsp?phone=" + phone + "&error=OTP expired. Request a new one.");
            return;
        }

        // OTP verify
        if (storedOtp != null && storedOtp.equals(enteredOtp.trim())) {

            session.removeAttribute("otp");
            session.removeAttribute("otpTime");
            session.removeAttribute("otpPhone");

            UserDAO userDAO = new UserDAO();
            com.bike.model.User user = userDAO.findUserByPhone(phone);

            // KEY FIX: NULL CHECK - user null aana NPE varum
            if (user == null) {
                response.sendRedirect("signup.jsp?error=User not found. Contact support.");
                return;
            }

            if (user.getIsPasswordSet() == 1) {
                // Already has password - go to login
                session.setAttribute("loginPhone", phone);
                response.sendRedirect("login.jsp?message=Account already active. Please login.");
            } else {
                // First time - setup password
                response.sendRedirect("setupPassword.jsp?phone=" + phone);
            }

        } else {
            response.sendRedirect("verifyOTP.jsp?phone=" + phone + "&error=Invalid OTP. Try again.");
        }
    }
}