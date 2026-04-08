 package com.bike.controller;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;
import java.io.IOException;

@WebServlet("/setLanguage")
public class LanguageServlet extends HttpServlet {
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String lang = req.getParameter("lang");
        HttpSession session = req.getSession();
        if (lang != null && (lang.equals("en") || lang.equals("ta")))
            session.setAttribute("lang", lang);
        String redirect = req.getParameter("redirect");
        if (redirect == null || redirect.isEmpty()) redirect = "index.jsp";
        res.sendRedirect(redirect);
    }
}