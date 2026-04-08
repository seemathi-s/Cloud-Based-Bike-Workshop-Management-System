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

@WebServlet("/ServiceServlet")
public class ServiceServlet extends HttpServlet {
    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        // Session name mismatch aagaama iruka rendu options-ayum check pannuvom
        Integer ownerId = (Integer) session.getAttribute("owner_id"); 
        if (ownerId == null) ownerId = (Integer) session.getAttribute("userID");

        if (ownerId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        Connection con = null;
        try {
            // JSP-la irundhu vara parameters
            String custIdStr = request.getParameter("customerId");
            String customerName = request.getParameter("customerName");
            String phone = request.getParameter("phone");
            String bikeNumber = request.getParameter("bikeNumber"); // 🌟 Mukkiyam: Form field name "bikeNumber"-nu irukanum
            String bikeModel = request.getParameter("bikeModel");
            String serviceType = request.getParameter("serviceType");
            String serviceDate = request.getParameter("serviceDate");

            int customerId = Integer.parseInt(custIdStr);
            String[] productNames = request.getParameterValues("productName");
            String[] productCosts = request.getParameterValues("productCost");
            String[] rowLabourCosts = request.getParameterValues("rowLabourCost");

            con = DBConnection.getConnection();
            con.setAutoCommit(false); 

            String sqlPayment = "INSERT INTO payments (customer_id, name, phone, bike_no, amount, status, owner_id, is_deleted) VALUES (?, ?, ?, ?, 0, 'Pending', ?, 0)";
            PreparedStatement psPay = con.prepareStatement(sqlPayment, Statement.RETURN_GENERATED_KEYS);
            psPay.setInt(1, customerId);      // ✅ இது மட்டும் new
            psPay.setString(2, customerName);
            psPay.setString(3, phone);
            psPay.setString(4, bikeNumber);
            psPay.setInt(5, ownerId);
            psPay.executeUpdate();

            int generatedPaymentId = 0;
            ResultSet rsKeys = psPay.getGeneratedKeys();
            if (rsKeys.next()) generatedPaymentId = rsKeys.getInt(1);

            // 2. Insert into service_entry
            // 🌟 Error Fix: 'bike_number' column-ah inga add pannirukaen
            String sqlService = "INSERT INTO service_entry (customer_id, customer_name, phone, bike_number, bike_model, service_type, service_date, product_name, product_cost, labour_cost, total_amount, payment_id, owner_id, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Completed')";
            PreparedStatement psService = con.prepareStatement(sqlService);

            double grandTotal = 0;
            if (productNames != null) {
                for (int i = 0; i < productNames.length; i++) {
                    double p = (productCosts[i] != null && !productCosts[i].isEmpty()) ? Double.parseDouble(productCosts[i]) : 0;
                    double l = (rowLabourCosts[i] != null && !rowLabourCosts[i].isEmpty()) ? Double.parseDouble(rowLabourCosts[i]) : 0;
                    double rowTotal = p + l;
                    grandTotal += rowTotal;

                    psService.setInt(1, customerId);
                    psService.setString(2, customerName);
                    psService.setString(3, phone);
                    psService.setString(4, bikeNumber); // Manual insert to avoid 'no default value' error
                    psService.setString(5, bikeModel);
                    psService.setString(6, serviceType);
                    psService.setString(7, serviceDate);
                    psService.setString(8, productNames[i]);
                    psService.setDouble(9, p);
                    psService.setDouble(10, l);
                    psService.setDouble(11, rowTotal);
                    psService.setInt(12, generatedPaymentId);
                    psService.setInt(13, ownerId);
                    psService.addBatch();
                }
                psService.executeBatch();
            }

            // 3. Update Payment Amount with final total
            String sqlUpdatePay = "UPDATE payments SET amount = ? WHERE id = ?";
            PreparedStatement psUp = con.prepareStatement(sqlUpdatePay);
            psUp.setDouble(1, grandTotal);
            psUp.setInt(2, generatedPaymentId);
            psUp.executeUpdate();
            
            con.commit();
            response.sendRedirect("serviceEntry.jsp?status=success");

        } catch (Exception e) {
            if (con != null) try { con.rollback(); } catch (SQLException ex) {}
            e.printStackTrace();
            response.sendRedirect("serviceEntry.jsp?error=db_error");
        } finally {
            if (con != null) try { con.close(); } catch (SQLException e) {}
        }
    }
}