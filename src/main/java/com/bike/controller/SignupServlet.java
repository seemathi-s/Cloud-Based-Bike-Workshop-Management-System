 package com.bike.controller;

import com.bike.model.User;
import com.bike.dao.UserDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/SignupServlet")
public class SignupServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String email    = request.getParameter("email");
        String password = request.getParameter("password");
        String role     = request.getParameter("role");
        String phone    = request.getParameter("phone");
        String shopName = "Shop Owner".equals(role) ? request.getParameter("shopName") : null;

        UserDAO dao = new UserDAO();

        // ✅ Customer already exists → OTP page redirect
        if ("Customer".equals(role) && dao.isUserExistsByPhone(phone)) {
            String otp = generateOTP();
            HttpSession session = request.getSession();
            session.setAttribute("otp",      otp);
            session.setAttribute("otpPhone", phone);
            session.setAttribute("otpTime",  System.currentTimeMillis());

            response.sendRedirect("verifyOTP.jsp?phone=" + phone + "&demo=" + otp
                + "&message=Account already exists. Please verify via OTP.");
            return;
        }

        // ✅ New user object
        User user = new User();
        user.setUsername(username);
        user.setEmail(email);
        user.setPassword(password);
        user.setRole(role);
        user.setPhone(phone);
        user.setShopName(shopName);

        if ("Customer".equals(role)) {
            // ✅ Customer → is_password_set = 0 (OTP verify பண்ணி password setup பண்ணணும்)
            boolean created = dao.registerCustomer(user); // is_password_set = 0

            if (created) {
                String otp = generateOTP();
                HttpSession session = request.getSession();
                session.setAttribute("otp",      otp);
                session.setAttribute("otpPhone", phone);
                session.setAttribute("otpTime",  System.currentTimeMillis());

                response.sendRedirect("verifyOTP.jsp?phone=" + phone + "&demo=" + otp);
            } else {
                response.sendRedirect("signup.jsp?error=1");
            }

        } else {
            // ✅ Shop Owner → is_password_set = 1 (direct login)
            boolean created = dao.registerUser(user); // is_password_set = 1

            if (created) {
                response.sendRedirect("login.jsp?success=1");
            } else {
                response.sendRedirect("signup.jsp?error=1");
            }
        }
    }

    private String generateOTP() {
        int otp = 100000 + new java.util.Random().nextInt(900000);
        return String.valueOf(otp);
    }
}