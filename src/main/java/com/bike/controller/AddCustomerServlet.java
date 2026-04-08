  package com.bike.controller;

import java.io.IOException;
import java.sql.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import com.bike.util.DBConnection;
import com.bike.dao.UserDAO;        // Add this import
import com.bike.dao.CustomerDAO;    // Add this import
import com.bike.model.User;          // Add this import

@WebServlet("/AddCustomerServlet")
public class AddCustomerServlet extends HttpServlet {
    
    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        // 1. Data Fetching
        String name = request.getParameter("customerName");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String bikeModel = request.getParameter("bikeModel");
        String bikeNumber = request.getParameter("bikeNumber");
        String serviceDate = request.getParameter("serviceDate");
        String serviceType = request.getParameter("serviceType");
        
        if(serviceType == null || serviceType.isEmpty()) serviceType = "General Service";

        HttpSession session = request.getSession();
        Integer ownerId = (Integer) session.getAttribute("userID");

        if (ownerId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // ✅ CREATE DAO OBJECTS
        UserDAO userDAO = new UserDAO();
        CustomerDAO customerDAO = new CustomerDAO();

        Connection con = null;
        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false); // Transaction Start

            int sharedUserId = 0;

            // STEP 1: Check if User exists by Phone
            String checkUser = "SELECT id FROM users WHERE phone = ?";
            PreparedStatement psCheck = con.prepareStatement(checkUser);
            psCheck.setString(1, phone);
            ResultSet rsCheck = psCheck.executeQuery();

            if (rsCheck.next()) {
                // ✅ User already exists - use existing ID
                sharedUserId = rsCheck.getInt("id");
                
                // ✅ Check if already in customers table for this owner
                boolean alreadyAdded = customerDAO.isCustomerAddedForOwner(sharedUserId, ownerId);
                
                if(!alreadyAdded) {
                    // Insert into CUSTOMERS table with existing ID
                    String custSql = "INSERT INTO customers (id, name, phone, email, bike_model, bike_number, service_date, owner_id) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
                    PreparedStatement ps1 = con.prepareStatement(custSql);
                    ps1.setInt(1, sharedUserId);
                    ps1.setString(2, name); 
                    ps1.setString(3, phone);
                    ps1.setString(4, email);
                    ps1.setString(5, bikeModel);
                    ps1.setString(6, bikeNumber);
                    ps1.setString(7, serviceDate);
                    ps1.setInt(8, ownerId);
                    ps1.executeUpdate();
                }
                
            } else {
                // ✅ New user - insert into USERS table first
                String userSql = "INSERT INTO users (username, email, phone, password, role, is_password_set) VALUES (?, ?, ?, NULL, 'CUSTOMER', 0)";
                PreparedStatement ps0 = con.prepareStatement(userSql, Statement.RETURN_GENERATED_KEYS);
                ps0.setString(1, phone); 
                ps0.setString(2, email != null ? email : "");
                ps0.setString(3, phone);
                ps0.executeUpdate();

                ResultSet rsKey = ps0.getGeneratedKeys();
                if (rsKey.next()) {
                    sharedUserId = rsKey.getInt(1);
                }

                // Insert into CUSTOMERS table
                String custSql = "INSERT INTO customers (id, name, phone, email, bike_model, bike_number, service_date, owner_id) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
                PreparedStatement ps1 = con.prepareStatement(custSql);
                ps1.setInt(1, sharedUserId);
                ps1.setString(2, name); 
                ps1.setString(3, phone);
                ps1.setString(4, email);
                ps1.setString(5, bikeModel);
                ps1.setString(6, bikeNumber);
                ps1.setString(7, serviceDate);
                ps1.setInt(8, ownerId);
                ps1.executeUpdate();
            }

            // STEP 4: Insert into SERVICE_ENTRY table (for billing)
            String servSql = "INSERT INTO service_entry (customer_id, customer_name, phone, bike_number, bike_model, service_type, service_date, status) VALUES (?, ?, ?, ?, ?, ?, ?, 'Pending')";
            PreparedStatement ps2 = con.prepareStatement(servSql);
            ps2.setInt(1, sharedUserId);
            ps2.setString(2, name);
            ps2.setString(3, phone);
            ps2.setString(4, bikeNumber);
            ps2.setString(5, bikeModel);
            ps2.setString(6, serviceType);
            ps2.setString(7, serviceDate);
            ps2.executeUpdate();

            con.commit(); // Success - Save everything
            response.sendRedirect("addcustomer.jsp?status=success");

        } catch (Exception e) {
            if (con != null) { 
                try { 
                    con.rollback(); 
                } catch (SQLException ex) { 
                    ex.printStackTrace(); 
                } 
            }
            e.printStackTrace();
            response.sendRedirect("addcustomer.jsp?status=error");
        } finally {
            if (con != null) { 
                try { 
                    con.close(); 
                } catch (SQLException e) { 
                    e.printStackTrace(); 
                } 
            }
        }
    }
}