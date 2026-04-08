  package com.bike.controller;

import java.io.IOException;
import java.sql.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import com.bike.util.DBConnection;

@WebServlet("/ownerDashboard")
public class OwnerDashboardServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Integer ownerId = (Integer) session.getAttribute("owner_id");

        if (ownerId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            int totalCustomers = 0;
            int totalBikes = 0;
            int servicesThisMonth = 0;
            int pendingServices = 0;
            double totalRevenue = 0;
            double pendingRevenue = 0;

            // 1️⃣ Total Customers
            PreparedStatement ps1 = con.prepareStatement(
                    "SELECT COUNT(*) FROM customers WHERE owner_id=?");
            ps1.setInt(1, ownerId);
            ResultSet rs1 = ps1.executeQuery();
            if (rs1.next()) {
                totalCustomers = rs1.getInt(1);
            }

            // 2️⃣ Total Bikes
            PreparedStatement ps2 = con.prepareStatement(
                    "SELECT COUNT(DISTINCT bike_number) FROM service_entry WHERE owner_id=?");
            ps2.setInt(1, ownerId);
            ResultSet rs2 = ps2.executeQuery();
            if (rs2.next()) {
                totalBikes = rs2.getInt(1);
            }

            // 3️⃣ Services This Month
            PreparedStatement ps3 = con.prepareStatement(
                    "SELECT COUNT(*) FROM service_entry WHERE owner_id=? AND MONTH(service_date)=MONTH(CURRENT_DATE())");
            ps3.setInt(1, ownerId);
            ResultSet rs3 = ps3.executeQuery();
            if (rs3.next()) {
                servicesThisMonth = rs3.getInt(1);
            }

            // 4️⃣ Pending Services
            PreparedStatement ps4 = con.prepareStatement(
                    "SELECT COUNT(*) FROM service_entry WHERE owner_id=? AND status='Pending'");
            ps4.setInt(1, ownerId);
            ResultSet rs4 = ps4.executeQuery();
            if (rs4.next()) {
                pendingServices = rs4.getInt(1);
            }

            // 5️⃣ Total Revenue
            PreparedStatement ps5 = con.prepareStatement(
                    "SELECT IFNULL(SUM(amount),0) FROM payments WHERE owner_id=? AND status='Paid' AND is_deleted=0");
            ps5.setInt(1, ownerId);
            ResultSet rs5 = ps5.executeQuery();
            if (rs5.next()) {
                totalRevenue = rs5.getDouble(1);
            }

            // 6️⃣ Pending Revenue
            PreparedStatement ps6 = con.prepareStatement(
                    "SELECT IFNULL(SUM(amount),0) FROM payments WHERE owner_id=? AND status='Pending' AND is_deleted=0");
            ps6.setInt(1, ownerId);
            ResultSet rs6 = ps6.executeQuery();
            if (rs6.next()) {
                pendingRevenue = rs6.getDouble(1);
            }

            // JSP-ku send pannum
            request.setAttribute("totalCustomers", totalCustomers);
            request.setAttribute("totalBikes", totalBikes);
            request.setAttribute("servicesThisMonth", servicesThisMonth);
            request.setAttribute("pendingServicesCount", pendingServices);
            request.setAttribute("monthlyRevenue", totalRevenue);
            request.setAttribute("pendingRevenue", pendingRevenue);

            request.getRequestDispatcher("ownerDashboard.jsp").forward(request, response);
            

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}