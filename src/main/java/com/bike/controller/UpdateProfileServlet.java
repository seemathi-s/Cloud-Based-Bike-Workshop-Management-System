  package com.bike.controller;

import com.bike.util.DBConnection;
import jakarta.servlet.*;
import jakarta.servlet.annotation.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.*;

@WebServlet("/UpdateProfileServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,  // 2MB
    maxFileSize = 1024 * 1024 * 10,       // 10MB
    maxRequestSize = 1024 * 1024 * 50     // 50MB
)
public class UpdateProfileServlet extends HttpServlet {
    
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        // LOGIN-la enna attribute name kudutheengalo adhaiye use pannunga (userID or owner_id)
        Integer ownerId = (Integer) session.getAttribute("owner_id"); 
        String currentOwner = (String) session.getAttribute("username");

        if (ownerId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // Form details
        String shopName = request.getParameter("shopName");
        String ownerName = request.getParameter("ownerName");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String state = request.getParameter("state");
        String city = request.getParameter("city");
        String address = request.getParameter("address");

        // --- 🛠️ DYNAMIC UPLOAD PATH (Fixes the C: drive error) ---
        // Idhu unga project-oda deployed folder-la 'uploads' create pannum
        String uploadPath = getServletContext().getRealPath("/") + "uploads";
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }
        // -------------------------------------------------------

        // Image paths
        String photoPath = saveFile(request.getPart("userPhoto"), uploadPath);
        String logoPath = saveFile(request.getPart("shopLogo"), uploadPath);
        String qrPath = saveFile(request.getPart("paymentQR"), uploadPath);

        try (Connection con = DBConnection.getConnection()) {
            
            PreparedStatement checkSt = con.prepareStatement("SELECT id FROM shop_profiles WHERE owner_id = ?");
            checkSt.setInt(1, ownerId);
            ResultSet rs = checkSt.executeQuery();

            String sql;
            boolean isUpdate = rs.next();

            if (isUpdate) {
                // Image update pannala-na pazhaya image-ae iruka IFNULL use pandrom
                sql = "UPDATE shop_profiles SET shop_name=?, owner_name=?, phone=?, email=?, state=?, city=?, address=?, " +
                      "user_photo = IFNULL(?, user_photo), " +
                      "shop_logo = IFNULL(?, shop_logo), " +
                      "payment_qr = IFNULL(?, payment_qr), owner_username=? " +
                      "WHERE owner_id = ?";
            } else {
                sql = "INSERT INTO shop_profiles (shop_name, owner_name, phone, email, state, city, address, user_photo, shop_logo, payment_qr, owner_username, owner_id) " +
                      "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            }

            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, shopName);
            ps.setString(2, ownerName);
            ps.setString(3, phone);
            ps.setString(4, email);
            ps.setString(5, state);
            ps.setString(6, city);
            ps.setString(7, address);
            ps.setString(8, photoPath); 
            ps.setString(9, logoPath);
            ps.setString(10, qrPath);
            ps.setString(11, currentOwner);
            ps.setInt(12, ownerId); 

            ps.executeUpdate();
            
            // Redirect with success message
            response.sendRedirect("ownerDashboard.jsp?page=profile&msg=success");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("ownerDashboard.jsp?page=profile&msg=error");
        }
    }

    private String saveFile(Part part, String uploadPath) throws IOException {
        if (part == null || part.getSubmittedFileName() == null || part.getSubmittedFileName().isEmpty()) {
            return null; 
        }
        
        String fileName = System.currentTimeMillis() + "_" + part.getSubmittedFileName().replaceAll("\\s+", "_");
        String fullPath = uploadPath + File.separator + fileName;
        
        // Write file to the server path
        part.write(fullPath);
        
        // Return only relative path to save in DB
        return "uploads/" + fileName; 
    }
}