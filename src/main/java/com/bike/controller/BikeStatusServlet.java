 package com.bike.controller;

import java.io.*;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/bikeStatus")
public class BikeStatusServlet extends HttpServlet {

    private Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection("jdbc:mysql://localhost:3306/bike_services", "root", "1330");
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Integer ownerId = (Integer) session.getAttribute("userID");

        if(ownerId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        List<Map<String, Object>> jobsList    = new ArrayList<>();
        List<Map<String, Object>> customersList = new ArrayList<>();
        String shopType = "wash";

        Connection con = null;
        try {
            con = getConnection();

            // Shop type
            PreparedStatement shopPs = con.prepareStatement(
                "SELECT shop_type FROM shop_settings WHERE owner_id = ?");
            shopPs.setInt(1, ownerId);
            ResultSet shopRs = shopPs.executeQuery();
            if(shopRs.next()) {
                shopType = shopRs.getString("shop_type");
                if(shopType == null) shopType = "wash";
            }
            shopRs.close(); shopPs.close();

            // Customers
            PreparedStatement custPs = con.prepareStatement(
                "SELECT * FROM customers WHERE owner_id = ? ORDER BY id DESC");
            custPs.setInt(1, ownerId);
            ResultSet custRs = custPs.executeQuery();
            while(custRs.next()) {
                Map<String, Object> cust = new HashMap<>();
                cust.put("id",          custRs.getInt("id"));
                cust.put("name",        custRs.getString("name")        != null ? custRs.getString("name")        : "");
                cust.put("phone",       custRs.getString("phone")       != null ? custRs.getString("phone")       : "");
                cust.put("bikeNumber",  custRs.getString("bike_number") != null ? custRs.getString("bike_number") : "");
                cust.put("bikeModel",   custRs.getString("bike_model")  != null ? custRs.getString("bike_model")  : "");
                customersList.add(cust);
            }
            custRs.close(); custPs.close();

            // Active jobs
            PreparedStatement jobPs = con.prepareStatement(
                "SELECT * FROM bike_service_tracking WHERE owner_id = ? AND (status != 'COMPLETED' OR status IS NULL) ORDER BY id DESC");
            jobPs.setInt(1, ownerId);
            ResultSet jobRs = jobPs.executeQuery();
            while(jobRs.next()) {
                Map<String, Object> job = new HashMap<>();
                job.put("id",            jobRs.getInt("id"));
                job.put("billNo",        "BMS-" + jobRs.getInt("id"));
                job.put("customerName",  jobRs.getString("customer_name") != null ? jobRs.getString("customer_name") : "");
                job.put("phone",         jobRs.getString("phone")         != null ? jobRs.getString("phone")         : "");
                job.put("bikeNumber",    jobRs.getString("bike_number")   != null ? jobRs.getString("bike_number")   : "");
                job.put("bikeModel",     jobRs.getString("bike_model")    != null ? jobRs.getString("bike_model")    : "");
                job.put("serviceType",   jobRs.getString("service_type")  != null ? jobRs.getString("service_type")  : "");
                job.put("currentStage",  jobRs.getString("current_stage") != null ? jobRs.getString("current_stage") : "JOB_CARD");
                job.put("mechanicNotes", jobRs.getString("mechanic_notes")!= null ? jobRs.getString("mechanic_notes"): "");
                job.put("serviceDate",   jobRs.getString("service_date")  != null ? jobRs.getString("service_date")  : "");
                job.put("percentage",    getStagePercentage(jobRs.getString("current_stage")));
                jobsList.add(job);
            }
            jobRs.close(); jobPs.close();

        } catch(Exception e) {
            e.printStackTrace();
        } finally {
            if(con != null) try { con.close(); } catch(Exception e) { e.printStackTrace(); }
        }

        request.setAttribute("jobsList",      jobsList);
        request.setAttribute("customersList", customersList);
        request.setAttribute("shopType",      shopType);
        request.getRequestDispatcher("bikeStatus.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Integer ownerId = (Integer) session.getAttribute("userID");

        if(ownerId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");

        // ── updateStage ──
        if("updateStage".equals(action)) {
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            PrintWriter out = response.getWriter();

            Connection con = null;
            try {
                int    serviceId = Integer.parseInt(request.getParameter("serviceId"));
                String newStage  = request.getParameter("newStage");
                String notes     = request.getParameter("notes");

                con = getConnection();

                // ── Stage + Notes update ──
                PreparedStatement updatePs = con.prepareStatement(
                    "UPDATE bike_service_tracking " +
                    "SET current_stage = ?, mechanic_notes = ?, last_updated = NOW() " +
                    "WHERE id = ? AND owner_id = ?");
                updatePs.setString(1, newStage);
                updatePs.setString(2, notes);
                updatePs.setInt(3, serviceId);
                updatePs.setInt(4, ownerId);
                updatePs.executeUpdate();
                updatePs.close();

                // ✅ READY ஆகும்போது next_service_date = today + 3 months auto set
                if("READY".equals(newStage)) {
                    LocalDate nextServiceDate = LocalDate.now().plusMonths(3);

                    PreparedStatement readyPs = con.prepareStatement(
                        "UPDATE bike_service_tracking " +
                        "SET next_service_date = ?, " +
                        "    is_completed = 1, " +
                        "    status = 'COMPLETED' " +
                        "WHERE id = ? AND owner_id = ?");
                    readyPs.setDate(1, java.sql.Date.valueOf(nextServiceDate));
                    readyPs.setInt(2, serviceId);
                    readyPs.setInt(3, ownerId);
                    readyPs.executeUpdate();
                    readyPs.close();
                }

                out.write("{\"success\":true}");

            } catch(Exception e) {
                e.printStackTrace();
                out.write("{\"success\":false,\"message\":\"" + e.getMessage().replace("\"", "'") + "\"}");
            } finally {
                if(con != null) try { con.close(); } catch(Exception e) { e.printStackTrace(); }
            }
            return;
        }

        // ── createJob ──
        if("createJob".equals(action)) {
            Connection con = null;
            try {
                String customerIdStr = request.getParameter("customerId");
                String serviceType   = request.getParameter("serviceType");

                if(customerIdStr == null || customerIdStr.trim().isEmpty()) {
                    session.setAttribute("message", "ERROR: Customer not selected!");
                    response.sendRedirect("bikeStatus");
                    return;
                }
                if(serviceType == null || serviceType.trim().isEmpty()) {
                    serviceType = "Water Wash";
                }

                int customerId = Integer.parseInt(customerIdStr.trim());
                con = getConnection();

                PreparedStatement custPs = con.prepareStatement(
                    "SELECT * FROM customers WHERE id = ? AND owner_id = ?");
                custPs.setInt(1, customerId);
                custPs.setInt(2, ownerId);
                ResultSet custRs = custPs.executeQuery();

                if(custRs.next()) {
                    String customerName = custRs.getString("name");
                    String phone        = custRs.getString("phone");
                    String bikeNumber   = custRs.getString("bike_number");
                    String bikeModel    = custRs.getString("bike_model");
                    custRs.close(); custPs.close();

                    PreparedStatement insertPs = con.prepareStatement(
                        "INSERT INTO bike_service_tracking " +
                        "(customer_id, customer_name, phone, bike_number, bike_model, " +
                        " service_type, current_stage, status, owner_id, service_date, is_active, is_completed) " +
                        "VALUES (?, ?, ?, ?, ?, ?, 'JOB_CARD', 'PENDING', ?, CURDATE(), 1, 0)");
                    insertPs.setInt(1, customerId);
                    insertPs.setString(2, customerName);
                    insertPs.setString(3, phone);
                    insertPs.setString(4, bikeNumber);
                    insertPs.setString(5, bikeModel);
                    insertPs.setString(6, serviceType);
                    insertPs.setInt(7, ownerId);
                    insertPs.executeUpdate();
                    insertPs.close();

                    session.setAttribute("message", "Job card created for " + customerName + "!");
                } else {
                    custRs.close(); custPs.close();
                    session.setAttribute("message", "ERROR: Customer not found!");
                }

            } catch(NumberFormatException e) {
                e.printStackTrace();
                session.setAttribute("message", "ERROR: Invalid customer ID - " + e.getMessage());
            } catch(Exception e) {
                e.printStackTrace();
                session.setAttribute("message", "ERROR: " + e.getMessage());
            } finally {
                if(con != null) try { con.close(); } catch(Exception e) { e.printStackTrace(); }
            }

            response.sendRedirect("bikeStatus");
            return;
        }

        response.sendRedirect("bikeStatus");
    }

    private int getStagePercentage(String stage) {
        if(stage == null) return 0;
        switch(stage) {
            case "JOB_CARD":   return 10;
            case "INSPECTION": return 30;
            case "WATER_WASH": return 50;
            case "REPAIR":     return 70;
            case "SERVICING":  return 50;
            case "WASH":       return 75;
            case "DRYING":     return 80;
            case "POLISH":     return 95;
            case "READY":      return 100;
            default:           return 0;
        }
    }
}