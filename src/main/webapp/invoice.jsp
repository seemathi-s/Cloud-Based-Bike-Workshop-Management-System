 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.bike.util.DBConnection" %>
<%
    // 1. Get ResultSet from Servlet
    ResultSet bill = (ResultSet) request.getAttribute("billData");
    
    String sName="BikeCare Pro", sAddr="", sPh="", logo="", qr="", cName="", cPhone="", bNo="", date="", status="";
    int bId = 0, ownerId = 0;
    double grandTotal = 0;

    // Check if data exists
    if(bill != null && bill.next()) {
        try {
            // New Project Column Names Mapping
            ownerId = bill.getInt("owner_id");
            cName = bill.getString("name"); // mapping from 'name'
            cPhone = bill.getString("phone");
            bNo = bill.getString("bike_no"); // mapping from 'bike_no'
            bId = bill.getInt("id"); // mapping from 'id'
            status = bill.getString("status");
            
            // 2. Fetch Shop Profile (SaaS Branding)
            try (Connection con = DBConnection.getConnection()) {
                PreparedStatement ps = con.prepareStatement("SELECT * FROM shop_profiles WHERE owner_id = ?");
                ps.setInt(1, ownerId);
                ResultSet rsS = ps.executeQuery();
                if(rsS.next()) {
                    sName = rsS.getString("shop_name");
                    sAddr = rsS.getString("address");
                    sPh = rsS.getString("phone");
                    logo = (rsS.getString("shop_logo") != null) ? rsS.getString("shop_logo") : "";
                    qr = (rsS.getString("payment_qr") != null) ? rsS.getString("payment_qr") : "";
                }
            }
        } catch(Exception e) { 
            e.printStackTrace(); 
        }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=yes">
    <title>Invoice #BK-<%= bId %> - BikeCare</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body { 
            font-family: 'Inter', sans-serif; 
            background: #f3f4f6; 
            padding: 20px; 
            color: #1f2937; 
            min-height: 100vh;
        }
        
        /* ========== BUTTONS (No Print) ========== */
        .action-buttons {
            text-align: center;
            margin-bottom: 20px;
            display: flex;
            justify-content: center;
            gap: 12px;
            flex-wrap: wrap;
        }
        .btn-print {
            padding: 10px 24px;
            cursor: pointer;
            background: linear-gradient(135deg, #3b82f6, #2563eb);
            color: white;
            border: none;
            border-radius: 50px;
            font-weight: 600;
            font-size: 0.85rem;
            transition: 0.3s;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .btn-print:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(59,130,246,0.3);
        }
        .btn-back {
            padding: 10px 24px;
            cursor: pointer;
            background: white;
            color: #6b7280;
            border: 1.5px solid #e5e7eb;
            border-radius: 50px;
            font-weight: 600;
            font-size: 0.85rem;
            transition: 0.3s;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .btn-back:hover {
            background: #f3f4f6;
            color: #4b5563;
        }
        
        /* ========== INVOICE CARD ========== */
        .invoice-card { 
            max-width: 900px; 
            margin: 0 auto; 
            background: white; 
            border-radius: 20px; 
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.1); 
            overflow: hidden; 
        }
        
        /* ========== HEADER ========== */
        .header { 
            background: linear-gradient(135deg, #1e293b, #0f172a);
            color: white; 
            padding: 30px 35px; 
            display: flex; 
            justify-content: space-between; 
            align-items: center; 
            flex-wrap: wrap;
            gap: 20px;
        }
        .header h1 { 
            margin: 0; 
            font-size: 1.8rem; 
            letter-spacing: -1px; 
            font-weight: 700;
        }
        .shop-address {
            opacity: 0.8; 
            font-size: 0.8rem; 
            margin-top: 8px; 
            line-height: 1.5;
        }
        .shop-logo { 
            width: 70px; 
            height: 70px; 
            border-radius: 12px; 
            object-fit: cover; 
            border: 2px solid rgba(255,255,255,0.2);
            background: white;
        }
        
        /* ========== BILL META ========== */
        .bill-meta { 
            padding: 25px 35px; 
            display: grid; 
            grid-template-columns: 1fr 1fr; 
            gap: 20px;
            border-bottom: 1px solid #e5e7eb; 
            background: #fafbfc;
        }
        .meta-section h4 { 
            color: #6b7280; 
            font-size: 0.7rem; 
            text-transform: uppercase; 
            letter-spacing: 1px;
            margin-bottom: 10px; 
        }
        .customer-name {
            font-weight: 700; 
            font-size: 1.1rem; 
            margin: 0 0 4px 0;
        }
        .customer-detail {
            margin: 4px 0;
            font-size: 0.85rem;
            color: #4b5563;
        }
        .bike-number {
            color: #3b82f6; 
            font-weight: 600; 
            font-size: 0.85rem;
            margin-top: 6px;
        }
        .invoice-status {
            font-weight: 700;
            padding: 4px 12px;
            border-radius: 50px;
            display: inline-block;
            font-size: 0.75rem;
        }
        .status-paid {
            background: #d1fae5;
            color: #065f46;
        }
        .status-pending {
            background: #fee2e2;
            color: #991b1b;
        }
        
        /* ========== TABLE ========== */
        .table-area { 
            padding: 25px 35px; 
            overflow-x: auto;
        }
        .invoice-table { 
            width: 100%; 
            border-collapse: collapse; 
            min-width: 500px;
        }
        .invoice-table th { 
            text-align: left; 
            padding: 12px 8px; 
            color: #6b7280; 
            border-bottom: 2px solid #f3f4f6; 
            font-size: 0.7rem; 
            text-transform: uppercase; 
            letter-spacing: 0.5px;
            font-weight: 600;
        }
        .invoice-table td { 
            padding: 14px 8px; 
            border-bottom: 1px solid #f3f4f6; 
            font-size: 0.85rem; 
        }
        .text-center { text-align: center; }
        .text-right { text-align: right; }
        .font-bold { font-weight: 600; }
        
        /* ========== GRAND TOTAL ========== */
        .grand-total-section { 
            background: #f8fafc; 
            padding: 20px 35px; 
            display: flex; 
            justify-content: flex-end; 
            border-top: 1px solid #e5e7eb;
        }
        .total-box { 
            text-align: right; 
        }
        .total-label {
            font-size: 0.75rem;
            color: #6b7280;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 1px;
        }
        .total-amount { 
            font-size: 1.8rem; 
            font-weight: 800; 
            color: #1e293b; 
            line-height: 1.2;
        }
        
        /* ========== FOOTER ========== */
        .footer { 
            padding: 25px 35px; 
            display: flex; 
            justify-content: space-between; 
            align-items: center; 
            flex-wrap: wrap;
            gap: 20px;
            background: white; 
            border-top: 1px solid #e5e7eb;
        }
        .footer-text {
            font-size: 0.7rem; 
            color: #9ca3af; 
            line-height: 1.6;
        }
        .qr-section {
            text-align: center;
        }
        .qr-image {
            width: 70px; 
            border: 1px solid #e5e7eb; 
            border-radius: 12px; 
            padding: 5px;
        }
        .qr-label {
            font-size: 0.6rem; 
            font-weight: 600; 
            margin-top: 6px; 
            color: #6b7280;
        }
        
        /* ========== ERROR PAGE ========== */
        .error-container {
            text-align: center; 
            margin-top: 80px; 
            font-family: 'Inter', sans-serif;
            max-width: 500px;
            margin-left: auto;
            margin-right: auto;
            padding: 40px 20px;
            background: white;
            border-radius: 20px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
        }
        .error-icon {
            font-size: 4rem;
            color: #ef4444;
            margin-bottom: 20px;
        }
        .error-title {
            color: #ef4444; 
            font-size: 1.5rem; 
            margin-bottom: 10px;
        }
        .error-message {
            color: #6b7280;
            margin-bottom: 25px;
        }
        .error-link {
            background: #3b82f6;
            color: white;
            text-decoration: none;
            padding: 10px 25px;
            border-radius: 50px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        
        /* ========== PRINT STYLES ========== */
        @media print {
            .action-buttons { 
                display: none; 
            }
            body { 
                padding: 0; 
                background: white; 
            }
            .invoice-card { 
                box-shadow: none; 
                border-radius: 0;
            }
            .header {
                background: #1e293b;
                -webkit-print-color-adjust: exact;
                print-color-adjust: exact;
            }
            .status-paid, .status-pending {
                -webkit-print-color-adjust: exact;
                print-color-adjust: exact;
            }
        }
        
        /* ========== RESPONSIVE ========== */
        @media (max-width: 768px) {
            body {
                padding: 15px;
            }
            .header {
                padding: 20px 25px;
                flex-direction: column;
                text-align: center;
            }
            .header h1 {
                font-size: 1.4rem;
            }
            .shop-address {
                font-size: 0.7rem;
            }
            .bill-meta {
                padding: 20px 25px;
                grid-template-columns: 1fr;
                gap: 15px;
            }
            .meta-section[style*="text-align: right"] {
                text-align: left;
            }
            .table-area {
                padding: 20px 25px;
            }
            .invoice-table th, 
            .invoice-table td {
                padding: 10px 6px;
                font-size: 0.75rem;
            }
            .grand-total-section {
                padding: 15px 25px;
            }
            .total-amount {
                font-size: 1.4rem;
            }
            .footer {
                padding: 20px 25px;
                flex-direction: column;
                text-align: center;
            }
            .action-buttons {
                gap: 10px;
            }
            .btn-print, .btn-back {
                padding: 8px 18px;
                font-size: 0.75rem;
            }
        }
        
        @media (max-width: 576px) {
            body {
                padding: 10px;
            }
            .header {
                padding: 15px 20px;
            }
            .bill-meta {
                padding: 15px 20px;
            }
            .table-area {
                padding: 15px 20px;
            }
            .invoice-table th, 
            .invoice-table td {
                padding: 8px 4px;
                font-size: 0.7rem;
            }
            .customer-name {
                font-size: 0.95rem;
            }
            .grand-total-section {
                padding: 12px 20px;
            }
            .total-amount {
                font-size: 1.2rem;
            }
            .footer {
                padding: 15px 20px;
            }
            .qr-image {
                width: 55px;
            }
        }
        
        @media (max-width: 400px) {
            .invoice-table {
                min-width: 400px;
            }
        }
    </style>
</head>
<body>

    <!-- Action Buttons (No Print) -->
    <div class="action-buttons">
        <button onclick="window.print()" class="btn-print">
            <i class="fas fa-print"></i> Print Invoice
        </button>
        <a href="viewPayments" class="btn-back">
            <i class="fas fa-arrow-left"></i> Back to Records
        </a>
    </div>

    <div class="invoice-card">
        <!-- Header Section -->
        <div class="header">
            <div>
                <h1><%= sName %></h1>
                <div class="shop-address">
                    <%= sAddr %><br>
                    <i class="fas fa-phone-alt" style="margin-right: 5px;"></i> <%= sPh %>
                </div>
            </div>
            <% if(!logo.isEmpty()){ %> 
                <img src="<%= request.getContextPath() %>/<%= logo %>" class="shop-logo" onerror="this.src='https://cdn-icons-png.flaticon.com/512/3198/3198336.png'"> 
            <% } else { %>
                <div style="width: 70px; height: 70px; background: rgba(255,255,255,0.1); border-radius: 12px; display: flex; align-items: center; justify-content: center;">
                    <i class="fas fa-motorcycle" style="font-size: 2rem; opacity: 0.5;"></i>
                </div>
            <% } %>
        </div>

        <!-- Bill Meta -->
        <div class="bill-meta">
            <div class="meta-section">
                <h4><i class="fas fa-user"></i> Bill To</h4>
                <p class="customer-name"><%= cName %></p>
                <p class="customer-detail"><i class="fas fa-phone-alt"></i> <%= cPhone %></p>
                <p class="bike-number"><i class="fas fa-motorcycle"></i> <%= bNo.toUpperCase() %></p>
            </div>
            <div class="meta-section">
                <h4><i class="fas fa-file-invoice"></i> Invoice Details</h4>
                <p class="customer-detail"><strong>Invoice #:</strong> BK-<%= bId %></p>
                <p class="customer-detail">
                    <strong>Status:</strong> 
                    <span class="invoice-status <%= status.equalsIgnoreCase("Paid") ? "status-paid" : "status-pending" %>">
                        <i class="fas <%= status.equalsIgnoreCase("Paid") ? "fa-check-circle" : "fa-clock" %>"></i>
                        <%= status.toUpperCase() %>
                    </span>
                </p>
            </div>
        </div>

        <!-- Service Items Table -->
        <div class="table-area">
            <table class="invoice-table">
                <thead>
                    <tr>
                        <th>Service Description</th>
                        <th class="text-center">Labour</th>
                        <th class="text-center">Parts</th>
                        <th class="text-right">Subtotal</th>
                    </tr>
                </thead>
                <tbody>
                    <% 
                    // Using do-while because bill.next() was already called above
                    do { 
                        double pCost = bill.getDouble("product_cost");
                        double lCost = bill.getDouble("labour_cost");
                        double rowTotal = pCost + lCost;
                        grandTotal += rowTotal;
                    %>
                    <tr>
                        <td><%= bill.getString("product_name") %></td>
                        <td class="text-center">₹<%= lCost %></td>
                        <td class="text-center">₹<%= pCost %></td>
                        <td class="text-right font-bold">₹<%= rowTotal %></td>
                    </tr>
                    <% } while(bill.next()); %>
                </tbody>
            </table>
        </div>

        <!-- Grand Total -->
        <div class="grand-total-section">
            <div class="total-box">
                <div class="total-label">GRAND TOTAL</div>
                <div class="total-amount">₹<%= String.format("%.2f", grandTotal) %></div>
            </div>
        </div>

        <!-- Footer -->
        <div class="footer">
            <div class="footer-text">
                <i class="fas fa-laptop"></i> This is a computer generated invoice.<br>
                <i class="fas fa-heart" style="color: #ef4444;"></i> Thank you for your business!
            </div>
            <% if(!qr.isEmpty()){ %>
                <div class="qr-section">
                    <img src="<%= request.getContextPath() %>/<%= qr %>" class="qr-image" onerror="this.style.display='none'">
                    <div class="qr-label"><i class="fas fa-qrcode"></i> SCAN TO PAY</div>
                </div>
            <% } %>
        </div>
    </div>
</body>
</html>
<% } else { %>
    <div class="error-container">
        <div class="error-icon">
            <i class="fas fa-exclamation-triangle"></i>
        </div>
        <h2 class="error-title">Invoice Not Found</h2>
        <p class="error-message">Please check if the bill ID is correct or contact support.</p>
        <a href="viewPayments" class="error-link">
            <i class="fas fa-arrow-left"></i> Go Back
        </a>
    </div>
<% } %>