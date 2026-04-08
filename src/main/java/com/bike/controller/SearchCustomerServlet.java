 
 package com.bike.controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import com.bike.util.DBConnection;

@WebServlet("/SearchCustomerServlet")
public class SearchCustomerServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Universal search query (Bike No or Phone No)
        String searchQuery = request.getParameter("searchQuery");
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();

        if (searchQuery == null || searchQuery.trim().isEmpty()) {
            out.print("{\"found\": false, \"message\": \"Empty query\"}");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {
            // Logic: Bike Number-layum check pannum, Phone-layum check pannum
            String sql = "SELECT id, name, phone, bike_number, bike_model FROM customers WHERE bike_number = ? OR phone = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, searchQuery);
            ps.setString(2, searchQuery);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                // Data-ah JSON format-la anupuroam
                // Tip: String building pannumbodhu escape characters handle pannanum
                StringBuilder json = new StringBuilder();
                json.append("{");
                json.append("\"found\": true,");
                json.append("\"id\": ").append(rs.getInt("id")).append(",");
                json.append("\"name\": \"").append(rs.getString("name")).append("\",");
                json.append("\"phone\": \"").append(rs.getString("phone")).append("\",");
                json.append("\"bikeno\": \"").append(rs.getString("bike_number")).append("\",");
                json.append("\"model\": \"").append(rs.getString("bike_model")).append("\"");
                json.append("}");
                out.print(json.toString());
            } else {
                out.print("{\"found\": false}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"error\": true, \"message\": \"" + e.getMessage() + "\"}");
        }
    }
}