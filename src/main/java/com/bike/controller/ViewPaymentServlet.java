 package com.bike.controller;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import com.bike.dao.PaymentDAO;
import com.bike.model.Payment;
@WebServlet("/viewPayments")
public class ViewPaymentServlet extends HttpServlet {
   /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

   protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
       
       // Back button logic (Prevent Caching)
       response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
       response.setHeader("Pragma", "no-cache"); // HTTP 1.0
       response.setDateHeader("Expires", 0); // Proxies

       HttpSession session = request.getSession();
       Integer ownerId = (Integer) session.getAttribute("owner_id");

       if (ownerId == null) {
           response.sendRedirect("login.jsp");
           return;
       }

       PaymentDAO dao = new PaymentDAO();
       List<Payment> list = dao.getAllPaymentsByOwner(ownerId);
       
       request.setAttribute("paymentList", list);
       
       // File name correct-ah check panniko bro (paymentRecords.jsp or payment.Records.jsp)
       request.getRequestDispatcher("paymentRecords.jsp").forward(request, response);
   }
}