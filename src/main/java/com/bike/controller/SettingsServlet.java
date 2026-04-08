 package com.bike.controller;

import java.io.*;
import java.sql.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import com.bike.util.DBConnection;

@WebServlet("/settings")
public class SettingsServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Integer ownerId = (Integer) session.getAttribute("userID");
        if(ownerId == null) { response.sendRedirect("login.jsp"); return; }

        try (Connection con = DBConnection.getConnection()) {

            // Load settings — if not exist, insert defaults
            PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM owner_settings WHERE owner_id = ?");
            ps.setInt(1, ownerId);
            ResultSet rs = ps.executeQuery();

            if(!rs.next()) {
                // Insert default settings
                PreparedStatement ins = con.prepareStatement(
                    "INSERT INTO owner_settings (owner_id, theme, whatsapp_reminder, " +
                    "reminder_day1, reminder_day3, reminder_day5, reminder_day7, reminder_template) " +
                    "VALUES (?, 'light', 1, 1, 1, 1, 0, ?)");
                ins.setInt(1, ownerId);
                ins.setString(2, getDefaultTemplate());
                ins.executeUpdate();
                ins.close();

                // Re-fetch
                ps = con.prepareStatement("SELECT * FROM owner_settings WHERE owner_id = ?");
                ps.setInt(1, ownerId);
                rs = ps.executeQuery();
                rs.next();
            }

            request.setAttribute("theme",            rs.getString("theme"));
            request.setAttribute("whatsappReminder", rs.getInt("whatsapp_reminder"));
            request.setAttribute("reminderDay1",     rs.getInt("reminder_day1"));
            request.setAttribute("reminderDay3",     rs.getInt("reminder_day3"));
            request.setAttribute("reminderDay5",     rs.getInt("reminder_day5"));
            request.setAttribute("reminderDay7",     rs.getInt("reminder_day7"));
            request.setAttribute("reminderTemplate", rs.getString("reminder_template"));

            String msg = (String) session.getAttribute("settingsMsg");
            session.removeAttribute("settingsMsg");
            request.setAttribute("settingsMsg", msg);

            request.getRequestDispatcher("settings.jsp").forward(request, response);

        } catch(Exception e) {
            e.printStackTrace();
            response.sendRedirect("ownerDashboard");
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Integer ownerId = (Integer) session.getAttribute("userID");
        if(ownerId == null) { response.sendRedirect("login.jsp"); return; }

        String action = request.getParameter("action");

        try (Connection con = DBConnection.getConnection()) {

            if("saveTheme".equals(action)) {
                String theme = request.getParameter("theme");
                if(theme == null) theme = "light";

                PreparedStatement ps = con.prepareStatement(
                    "UPDATE owner_settings SET theme = ? WHERE owner_id = ?");
                ps.setString(1, theme);
                ps.setInt(2, ownerId);
                ps.executeUpdate();

                // Save theme in session too (for navbar use)
                session.setAttribute("theme", theme);
                session.setAttribute("settingsMsg", "✅ Theme saved successfully!");

            } else if("saveNotifications".equals(action)) {
                int whatsapp   = "on".equals(request.getParameter("whatsapp_reminder"))   ? 1 : 0;
                int day1       = "on".equals(request.getParameter("reminder_day1"))        ? 1 : 0;
                int day3       = "on".equals(request.getParameter("reminder_day3"))        ? 1 : 0;
                int day5       = "on".equals(request.getParameter("reminder_day5"))        ? 1 : 0;
                int day7       = "on".equals(request.getParameter("reminder_day7"))        ? 1 : 0;
                String template = request.getParameter("reminder_template");
                if(template == null) template = getDefaultTemplate();

                PreparedStatement ps = con.prepareStatement(
                    "UPDATE owner_settings SET " +
                    "whatsapp_reminder=?, reminder_day1=?, reminder_day3=?, " +
                    "reminder_day5=?, reminder_day7=?, reminder_template=? " +
                    "WHERE owner_id=?");
                ps.setInt(1, whatsapp);
                ps.setInt(2, day1);
                ps.setInt(3, day3);
                ps.setInt(4, day5);
                ps.setInt(5, day7);
                ps.setString(6, template);
                ps.setInt(7, ownerId);
                ps.executeUpdate();

                session.setAttribute("settingsMsg", "✅ Notification settings saved!");
            }

        } catch(Exception e) {
            e.printStackTrace();
            session.setAttribute("settingsMsg", "❌ Error: " + e.getMessage());
        }

        response.sendRedirect("settings");
    }

    private String getDefaultTemplate() {
        return "Dear {name},\n\nThis is a reminder for your pending payment of Rs.{amount} for {service} service on {date}.\n\nBill No: {billno}\n\nPlease clear the payment at your earliest convenience.\n\nThank you,\n{shopname}";
    }
}