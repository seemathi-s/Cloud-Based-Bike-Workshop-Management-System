 package com.bike.controller;

import com.bike.dao.UserDAO;
import com.bike.model.User;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // ✅ Admin credentials — இங்க மாத்துங்க
    private static final String ADMIN_USERNAME = "admin";
    private static final String ADMIN_PASSWORD = "admin123";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String user = request.getParameter("username");
        String pass = request.getParameter("password");

        // ✅ ADMIN CHECK — DB தேவையில்லை
        if (ADMIN_USERNAME.equals(user) && ADMIN_PASSWORD.equals(pass)) {
            HttpSession session = request.getSession();
            session.setAttribute("userID",   0);
            session.setAttribute("username", "admin");
            session.setAttribute("userName", "Admin");
            session.setAttribute("userRole", "ADMIN");
            response.sendRedirect( "index.jsp?loginSuccess=true");
            return;
        }

        // ✅ Normal user login
        UserDAO dao = new UserDAO();
        User validuser = dao.checkLogin(user, pass);

        if (validuser != null) {

            // ✅ Blocked user check
            UserDAO blockDao = new UserDAO();
            com.bike.model.User fullUser = blockDao.findUserByUsername(user);
            if (fullUser != null && fullUser.getIsActive() == 0) {
                response.sendRedirect("login.jsp?error=Your account has been blocked. Contact admin.");
                return;
            }

            HttpSession session = request.getSession();
            session.setAttribute("owner_id", validuser.getId());
            session.setAttribute("userID",   validuser.getId());
            session.setAttribute("username", validuser.getUsername());
            session.setAttribute("userRole", validuser.getRole());
            session.setAttribute("userName", validuser.getUsername());

            String role = validuser.getRole();

            if ("SHOP OWNER".equalsIgnoreCase(role)) {
                response.sendRedirect("index.jsp?loginSuccess=true");

            } else if ("CUSTOMER".equalsIgnoreCase(role)) {
                response.sendRedirect("index.jsp?loginSuccess=true");

            } else {
                response.sendRedirect("login.jsp?error=Invalid Role");
            }

        } else {
            response.sendRedirect("login.jsp?error=Invalid Credentials");
        }
    }
}