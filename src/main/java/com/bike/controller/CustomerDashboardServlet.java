 package com.bike.controller;

import com.bike.dao.BillDAO;
import com.bike.dao.CustomerDAO;
import com.bike.model.Bill;
import com.bike.model.Customer;
import java.io.IOException;
import java.sql.*;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import com.bike.util.DBConnection;

@WebServlet("/customerDashboard")
public class CustomerDashboardServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Integer sessionUserId = (Integer) session.getAttribute("userID");
        String custIdParam = request.getParameter("custId");

        int customerId;
        if(custIdParam != null && !custIdParam.isEmpty()) {
            customerId = Integer.parseInt(custIdParam);
        } else if(sessionUserId != null) {
            customerId = sessionUserId;
        } else {
            response.sendRedirect("login.jsp");
            return;
        }

        try {
            CustomerDAO custDAO = new CustomerDAO();
            Customer customer = custDAO.getCustomerById(customerId);

            if(customer == null) {
                response.sendRedirect("index.jsp?error=Customer+not+found");
                return;
            }

            BillDAO billDAO = new BillDAO();
            List<Bill> bills = billDAO.getCustomerBills(customerId);

            // ── Stats ──
            double totalSpent = 0;
            int paidCount = 0, pendingCount = 0;
            Set<String> uniqueShops = new HashSet<>();
            for(Bill bill : bills) {
                String status = bill.getStatus();
                if(status != null && (status.equalsIgnoreCase("PAID") ||
                   status.equalsIgnoreCase("Paid") ||
                   status.equalsIgnoreCase("COMPLETED"))) {
                    totalSpent += bill.getAmount();
                    paidCount++;
                } else {
                    pendingCount++;
                }
                if(bill.getShopName() != null) uniqueShops.add(bill.getShopName());
            }

            // ── Service History ──
            List<Map<String, String>> historyList = new ArrayList<>();
            try (Connection hCon = DBConnection.getConnection()) {
                PreparedStatement hPs = hCon.prepareStatement(
                    "SELECT p.id, CONCAT('BMS-', p.id) AS bill_no, " +
                    "DATE(p.created_at) AS service_date, " +
                    "COALESCE(sp.shop_name, '-') AS shop_name, " +
                    "COALESCE(bst.service_type, 'General Service') AS service_type, " +
                    "COALESCE(bst.current_stage, '-') AS final_stage, " +
                    "COALESCE(bst.mechanic_notes, '') AS mechanic_notes, " +
                    "p.amount, p.status " +
                    "FROM payments p " +
                    "LEFT JOIN shop_profiles sp ON sp.owner_id = p.owner_id " +
                    "LEFT JOIN bike_service_tracking bst " +
                    "  ON bst.id = (SELECT id FROM bike_service_tracking " +
                    "               WHERE customer_id = p.customer_id " +
                    "               AND service_date = DATE(p.created_at) " +
                    "               ORDER BY id DESC LIMIT 1) " +
                    "WHERE p.customer_id = ? ORDER BY p.created_at DESC"
                );
                hPs.setInt(1, customerId);
                ResultSet hRs = hPs.executeQuery();
                while(hRs.next()) {
                    Map<String, String> row = new LinkedHashMap<>();
                    row.put("id",          String.valueOf(hRs.getInt("id")));
                    row.put("billNo",      hRs.getString("bill_no"));
                    row.put("date",        hRs.getString("service_date") != null ? hRs.getString("service_date") : "-");
                    row.put("shopName",    hRs.getString("shop_name")    != null ? hRs.getString("shop_name")    : "-");
                    row.put("serviceType", hRs.getString("service_type") != null ? hRs.getString("service_type") : "-");
                    row.put("finalStage",  hRs.getString("final_stage")  != null ? hRs.getString("final_stage")  : "-");
                    row.put("notes",       hRs.getString("mechanic_notes")!= null ? hRs.getString("mechanic_notes"): "");
                    row.put("amount",      String.valueOf(hRs.getDouble("amount")));
                    row.put("status",      hRs.getString("status") != null ? hRs.getString("status") : "Pending");
                    historyList.add(row);
                }
            } catch(Exception he) { he.printStackTrace(); }

            // ── ✅ Next Service Logic ──
            Map<String, String> nextService = new LinkedHashMap<>();
            try (Connection nCon = DBConnection.getConnection()) {
                PreparedStatement nPs = nCon.prepareStatement(
                    "SELECT id, service_date, service_type, " +
                    "next_service_date, next_service_km, current_km " +
                    "FROM bike_service_tracking " +
                    "WHERE customer_id = ? " +
                    "ORDER BY service_date DESC LIMIT 1"
                );
                nPs.setInt(1, customerId);
                ResultSet nRs = nPs.executeQuery();

                if(nRs.next()) {
                    LocalDate today         = LocalDate.now();
                    LocalDate lastSvcDate   = nRs.getDate("service_date") != null ?
                                              nRs.getDate("service_date").toLocalDate() : null;
                    LocalDate nextSvcDateDB = nRs.getDate("next_service_date") != null ?
                                              nRs.getDate("next_service_date").toLocalDate() : null;
                    Integer nextKm   = nRs.getObject("next_service_km") != null ? nRs.getInt("next_service_km") : null;
                    Integer currKm   = nRs.getObject("current_km")      != null ? nRs.getInt("current_km")      : null;
                    String svcType   = nRs.getString("service_type");
                    int trackId      = nRs.getInt("id");

                    // Date-based: manual override > auto (last + 3 months)
                    LocalDate nextByAuto   = lastSvcDate != null ? lastSvcDate.plusMonths(3) : null;
                    LocalDate nextSvcFinal = nextSvcDateDB != null ? nextSvcDateDB : nextByAuto;

                    long daysLeft = nextSvcFinal != null ?
                                    ChronoUnit.DAYS.between(today, nextSvcFinal) : -999;

                    // Status
                    String statusText, statusColor, statusEmoji;
                    if(daysLeft == -999)         { statusText="No Data";   statusColor="#aaa";     statusEmoji="❓"; }
                    else if(daysLeft < 0)        { statusText="Overdue!";  statusColor="#ff6b6b";  statusEmoji="🚨"; }
                    else if(daysLeft <= 7)       { statusText="Due Soon!"; statusColor="#ff6b6b";  statusEmoji="⚠️"; }
                    else if(daysLeft <= 30)      { statusText="Coming Up"; statusColor="#ffa500";  statusEmoji="🔔"; }
                    else                         { statusText="On Track";  statusColor="#4ecdc4";  statusEmoji="✅"; }

                    // KM status
                    String kmStatus = "", kmColor = "#aaa";
                    if(nextKm != null && currKm != null) {
                        int kmLeft = nextKm - currKm;
                        if(kmLeft <= 0)       { kmStatus="KM Overdue!"; kmColor="#ff6b6b"; }
                        else if(kmLeft <= 500){ kmStatus="KM Due Soon ("+kmLeft+" km left)"; kmColor="#ffa500"; }
                        else                  { kmStatus=kmLeft+" km remaining"; kmColor="#4ecdc4"; }
                    }

                    nextService.put("trackId",       String.valueOf(trackId));
                    nextService.put("lastSvcDate",    lastSvcDate   != null ? lastSvcDate.toString()   : "-");
                    nextService.put("nextSvcDate",    nextSvcFinal  != null ? nextSvcFinal.toString()  : "-");
                    nextService.put("nextSvcDateDB",  nextSvcDateDB != null ? nextSvcDateDB.toString() : "");
                    nextService.put("nextByAuto",     nextByAuto    != null ? nextByAuto.toString()    : "-");
                    nextService.put("daysLeft",       String.valueOf(daysLeft));
                    nextService.put("svcType",        svcType != null ? svcType : "-");
                    nextService.put("statusText",     statusText);
                    nextService.put("statusColor",    statusColor);
                    nextService.put("statusEmoji",    statusEmoji);
                    nextService.put("currentKm",      currKm  != null ? String.valueOf(currKm)  : "");
                    nextService.put("nextKm",         nextKm  != null ? String.valueOf(nextKm)  : "");
                    nextService.put("kmStatus",       kmStatus);
                    nextService.put("kmColor",        kmColor);
                    nextService.put("hasData",        "true");
                } else {
                    nextService.put("hasData", "false");
                }
            } catch(Exception ne) { ne.printStackTrace(); nextService.put("hasData","false"); }

            // ── Reminder popup ──
            String reminderPaymentId = null;
            try (Connection con = DBConnection.getConnection()) {
                PreparedStatement ps = con.prepareStatement(
                    "SELECT id FROM payments " +
                    "WHERE customer_id = ? AND reminder_sent = 1 AND reminder_viewed = 0 " +
                    "ORDER BY id DESC LIMIT 1");
                ps.setInt(1, customerId);
                ResultSet rs = ps.executeQuery();
                if(rs.next()) {
                    reminderPaymentId = String.valueOf(rs.getInt("id"));
                    PreparedStatement upPs = con.prepareStatement(
                        "UPDATE payments SET reminder_viewed = 1 WHERE id = ?");
                    upPs.setInt(1, rs.getInt("id"));
                    upPs.executeUpdate();
                }
            } catch(Exception e) { e.printStackTrace(); }

            // ── Set all attributes ──
            request.setAttribute("customerName",      customer.getName());
            request.setAttribute("bikeModel",         customer.getBikeModel());
            request.setAttribute("bikeNumber",        customer.getBikeNumber());
            request.setAttribute("bills",             bills);
            request.setAttribute("totalBills",        bills.size());
            request.setAttribute("paidBills",         paidCount);
            request.setAttribute("pendingBills",      pendingCount);
            request.setAttribute("totalShops",        uniqueShops.size());
            request.setAttribute("totalSpent",        totalSpent);
            request.setAttribute("customerId",        customerId);
            request.setAttribute("historyList",       historyList);
            request.setAttribute("nextService",       nextService);   // ✅ Next service data
            request.setAttribute("reminderPaymentId", reminderPaymentId);
            request.setAttribute("showReminder",      reminderPaymentId != null);

            request.getRequestDispatcher("customerDashboard.jsp").forward(request, response);

        } catch(Exception e) {
            e.printStackTrace();
            response.sendRedirect("index.jsp?error=" + e.getMessage());
        }
    }

    // ── ✅ POST: Update KM or Next Service Date ──
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        int trackId   = Integer.parseInt(request.getParameter("trackId"));

        try (Connection con = DBConnection.getConnection()) {

            if("updateKm".equals(action)) {
                // Customer enters current KM
                int currentKm  = Integer.parseInt(request.getParameter("currentKm"));
                int nextKm     = currentKm + 3000; // next service every 3000 km
                PreparedStatement ps = con.prepareStatement(
                    "UPDATE bike_service_tracking SET current_km=?, next_service_km=? WHERE id=?");
                ps.setInt(1, currentKm);
                ps.setInt(2, nextKm);
                ps.setInt(3, trackId);
                ps.executeUpdate();

            } else if("updateNextDate".equals(action)) {
                // Owner/Customer manually sets next date
                String nextDate = request.getParameter("nextDate");
                PreparedStatement ps = con.prepareStatement(
                    "UPDATE bike_service_tracking SET next_service_date=? WHERE id=?");
                ps.setString(1, nextDate);
                ps.setInt(2, trackId);
                ps.executeUpdate();
            }

        } catch(Exception e) { e.printStackTrace(); }

        // Redirect back to next-service tab
        String custId = request.getParameter("customerId");
        response.sendRedirect("customerDashboard?custId=" + custId + "#next-service");
    }
}