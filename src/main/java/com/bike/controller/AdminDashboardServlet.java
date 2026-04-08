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
import java.util.*;

@WebServlet("/adminDashboard")
public class AdminDashboardServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("userRole"))) {
            response.sendRedirect("login.jsp?error=Access Denied");
            return;
        }

        // ✅ Mark message as read (when admin clicks)
        String markReadId = request.getParameter("markRead");
        if (markReadId != null) {
            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(
                     "UPDATE contact_messages SET is_read=1 WHERE id=?")) {
                ps.setInt(1, Integer.parseInt(markReadId));
                ps.executeUpdate();
            } catch (Exception e) { e.printStackTrace(); }
            response.sendRedirect("adminDashboard");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            // ✅ Stats
            int totalUsers     = getCount(con, "SELECT COUNT(*) FROM users");
            int totalOwners    = getCount(con, "SELECT COUNT(*) FROM users WHERE role='SHOP OWNER'");
            int totalCustomers = getCount(con, "SELECT COUNT(*) FROM users WHERE role='CUSTOMER'");
            int totalBills     = getCount(con, "SELECT COUNT(*) FROM payments");
            int unreadMessages = getCount(con, "SELECT COUNT(*) FROM contact_messages WHERE is_read=0");
            double totalRevenue = getDouble(con, "SELECT COALESCE(SUM(amount),0) FROM payments WHERE status='Paid'");

            request.setAttribute("totalUsers",     totalUsers);
            request.setAttribute("totalOwners",    totalOwners);
            request.setAttribute("totalCustomers", totalCustomers);
            request.setAttribute("totalBills",     totalBills);
            request.setAttribute("totalRevenue",   totalRevenue);
            request.setAttribute("unreadMessages", unreadMessages);

            // ✅ All users
            List<Map<String,String>> userList = new ArrayList<>();
            ResultSet rs1 = con.createStatement().executeQuery("SELECT * FROM users ORDER BY id DESC");
            while (rs1.next()) {
                Map<String,String> u = new HashMap<>();
                u.put("id",            String.valueOf(rs1.getInt("id")));
                u.put("username",      rs1.getString("username")  != null ? rs1.getString("username")  : "-");
                u.put("email",         rs1.getString("email")     != null ? rs1.getString("email")     : "-");
                u.put("phone",         rs1.getString("phone")     != null ? rs1.getString("phone")     : "-");
                u.put("role",          rs1.getString("role")      != null ? rs1.getString("role")      : "-");
                u.put("shopName",      rs1.getString("shop_name") != null ? rs1.getString("shop_name") : "-");
                u.put("isPasswordSet", String.valueOf(rs1.getInt("is_password_set")));
                u.put("isActive",      String.valueOf(rs1.getInt("is_active")));
                u.put("createdAt",     rs1.getString("created_at") != null ? rs1.getString("created_at").substring(0,10) : "-");
                userList.add(u);
            }
            request.setAttribute("userList", userList);

            // ✅ All bills
            List<Map<String,String>> billList = new ArrayList<>();
            ResultSet rs2 = con.createStatement().executeQuery(
                "SELECT p.id, p.amount, p.status, DATE(p.created_at) as sdate, " +
                "c.name as cname, sp.shop_name " +
                "FROM payments p " +
                "LEFT JOIN customers c ON c.id = p.customer_id " +
                "LEFT JOIN shop_profiles sp ON sp.owner_id = p.owner_id " +
                "ORDER BY p.id DESC LIMIT 100");
            while (rs2.next()) {
                Map<String,String> b = new HashMap<>();
                b.put("id",       String.valueOf(rs2.getInt("id")));
                b.put("amount",   String.valueOf(rs2.getDouble("amount")));
                b.put("status",   rs2.getString("status")    != null ? rs2.getString("status")    : "-");
                b.put("date",     rs2.getString("sdate")     != null ? rs2.getString("sdate")     : "-");
                b.put("customer", rs2.getString("cname")     != null ? rs2.getString("cname")     : "-");
                b.put("shop",     rs2.getString("shop_name") != null ? rs2.getString("shop_name") : "-");
                billList.add(b);
            }
            request.setAttribute("billList", billList);

            // ✅ Contact messages
            List<Map<String,String>> messageList = new ArrayList<>();
            ResultSet rs3 = con.createStatement().executeQuery(
                "SELECT * FROM contact_messages ORDER BY created_at DESC");
            while (rs3.next()) {
                Map<String,String> m = new HashMap<>();
                m.put("id",        String.valueOf(rs3.getInt("id")));
                m.put("name",      rs3.getString("name")    != null ? rs3.getString("name")    : "-");
                m.put("email",     rs3.getString("email")   != null ? rs3.getString("email")   : "-");
                m.put("subject",   rs3.getString("subject") != null ? rs3.getString("subject") : "-");
                m.put("message",   rs3.getString("message") != null ? rs3.getString("message") : "-");
                m.put("isRead",    String.valueOf(rs3.getInt("is_read")));
                m.put("createdAt", rs3.getString("created_at") != null ? rs3.getString("created_at").substring(0,16) : "-");
                messageList.add(m);
            }
            request.setAttribute("messageList", messageList);

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.getRequestDispatcher("adminDashboard.jsp").forward(request, response);
    }

    private int getCount(Connection con, String sql) {
        try { ResultSet rs = con.createStatement().executeQuery(sql); if(rs.next()) return rs.getInt(1); } catch(Exception e){ e.printStackTrace(); }
        return 0;
    }
    private double getDouble(Connection con, String sql) {
        try { ResultSet rs = con.createStatement().executeQuery(sql); if(rs.next()) return rs.getDouble(1); } catch(Exception e){ e.printStackTrace(); }
        return 0.0;
    }
}