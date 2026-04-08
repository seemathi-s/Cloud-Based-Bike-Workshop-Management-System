 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.bike.model.Payment, com.bike.dao.PaymentDAO" %>

<%
    Integer ownerId = (Integer) session.getAttribute("userID");
    if(ownerId == null) { response.sendRedirect("login.jsp"); return; }

    List<Payment> list = (List<Payment>) request.getAttribute("paymentList");
    if(list == null) {
        PaymentDAO dao = new PaymentDAO();
        list = dao.getAllPaymentsByOwner(ownerId);
    }

    double todayTotal=0, weekTotal=0, pendingTotal=0;
    int completedCount=0;
    java.time.LocalDate today = java.time.LocalDate.now();
    java.time.LocalDate weekAgo = today.minusDays(7);

    for(Payment p : list) {
        String st = p.getStatus()!=null ? p.getStatus() : "Pending";
        double amt = p.getAmount();
        if("Paid".equalsIgnoreCase(st)) {
            completedCount++;
            if(p.getCreatedAt()!=null) {
                java.time.LocalDate pDate = p.getCreatedAt().toLocalDateTime().toLocalDate();
                if(pDate.equals(today))       todayTotal += amt;
                if(!pDate.isBefore(weekAgo))  weekTotal  += amt;
            }
        } else { pendingTotal += amt; }
    }

    java.util.LinkedHashSet<String> months = new java.util.LinkedHashSet<>();
    for(Payment p : list) {
        if(p.getCreatedAt()!=null) {
            String ts = p.getCreatedAt().toString();
            if(ts.length()>=7) months.add(ts.substring(0,7));
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=yes">
    <title>Payment Records | BikeCare</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        *{margin:0;padding:0;box-sizing:border-box;font-family:'Poppins',sans-serif;}
        body{background:#f0f2f5;color:#333;min-height:100vh;}
        
        /* ========== NAVBAR - FULL RESPONSIVE ========== */
        .navbar {
            background: #ffffff;
            padding: 12px 5%;
            position: fixed;
            width: 100%;
            top: 0;
            left: 0;
            z-index: 1000;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid #e0e0e0;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
            flex-wrap: wrap;
            gap: 10px;
        }
        
        .logo {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 1.3rem;
            font-weight: 700;
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            text-decoration: none;
        }
        .logo i { font-size: 1.2rem; }
        
        .nav-links {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }
        .nav-links a {
            color: #555;
            text-decoration: none;
            padding: 6px 12px;
            font-weight: 500;
            font-size: 0.8rem;
            transition: 0.3s;
            white-space: nowrap;
        }
        .nav-links a:hover { color: #4ecdc4; }
        .nav-links a i { margin-right: 4px; font-size: 0.75rem; }
        
        .user-info {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 4px 12px;
            background: #f8f9fa;
            border-radius: 50px;
            border: 1px solid #e0e0e0;
        }
        .user-info span {
            color: #4ecdc4;
            font-weight: 600;
            font-size: 0.75rem;
            white-space: nowrap;
        }
        .logout-btn {
            color: #ff6b6b;
            padding: 4px 8px;
            border-left: 1px solid #e0e0e0;
            text-decoration: none;
            font-weight: 500;
            font-size: 0.75rem;
            white-space: nowrap;
        }
        
        .main-container{padding: 100px 5% 50px; min-height:100vh;}
        .page-header{display:flex;justify-content:space-between;align-items:center;margin-bottom:22px;flex-wrap:wrap;gap:12px;}
        .page-title{font-size:1.2rem;font-weight:700;color:#333;}
        .page-title i{color:#4ecdc4;margin-right:8px;}
        .btn-back{background:transparent;border:2px solid #4ecdc4;color:#4ecdc4;padding:7px 20px;border-radius:50px;font-weight:600;font-size:0.8rem;text-decoration:none;transition:0.3s;display:inline-flex;align-items:center;gap:6px;}
        .btn-back:hover{background:#4ecdc4;color:white;}

        /* Stats - Responsive */
        .stats-grid{display:grid;grid-template-columns:repeat(auto-fit, minmax(200px, 1fr));gap:16px;margin-bottom:22px;}
        .stat-card{background:white;border-radius:18px;padding:18px;box-shadow:0 4px 20px rgba(0,0,0,0.05);border:1px solid #f0f2f5;transition:0.2s;}
        .stat-card:hover{transform:translateY(-3px);}
        .stat-icon{width:38px;height:38px;border-radius:12px;display:flex;align-items:center;justify-content:center;margin-bottom:10px;font-size:0.9rem;}
        .stat-label{font-size:0.65rem;font-weight:600;color:#aaa;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:4px;}
        .stat-value{font-size:1.3rem;font-weight:700;color:#1e293b;line-height:1;}
        .stat-badge{display:inline-block;font-size:0.6rem;font-weight:600;padding:2px 6px;border-radius:50px;margin-left:5px;vertical-align:middle;}
        .badge-green{background:#d1fae5;color:#065f46;}
        .badge-red{background:#fee2e2;color:#991b1b;}

        /* Filter Card - Responsive */
        .filter-card{background:white;border-radius:16px;padding:18px;margin-bottom:18px;box-shadow:0 4px 20px rgba(0,0,0,0.05);}
        .filter-title{font-size:0.8rem;font-weight:600;color:#aaa;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:12px;display:flex;align-items:center;gap:6px;}
        .filter-title i{color:#4ecdc4;}
        .filter-row1{display:flex;gap:10px;align-items:center;flex-wrap:wrap;margin-bottom:12px;}
        .filter-row2{display:flex;gap:10px;align-items:center;flex-wrap:wrap;}
        .search-wrap{position:relative;flex:1;min-width:180px;}
        .search-icon-in{position:absolute;left:12px;top:50%;transform:translateY(-50%);color:#4ecdc4;font-size:0.8rem;}
        .f-input{border:1.5px solid #e0e0e0;border-radius:10px;padding:8px 12px;font-size:0.8rem;outline:none;background:#f8f9fa;width:100%;}
        .search-input-pad{padding-left:35px;}
        .f-input:focus{border-color:#4ecdc4;background:white;box-shadow:0 0 0 3px rgba(78,205,196,0.1);}
        .f-select{border:1.5px solid #e0e0e0;border-radius:10px;padding:8px 12px;font-size:0.8rem;background:#f8f9fa;cursor:pointer;}
        .date-range-group{display:flex;align-items:center;gap:6px;background:#f8f9fa;border:1.5px solid #e0e0e0;border-radius:10px;padding:5px 12px;flex-wrap:wrap;}
        .date-range-label{font-size:0.7rem;font-weight:600;color:#aaa;white-space:nowrap;}
        .date-inp{border:none;background:transparent;font-size:0.75rem;outline:none;color:#333;cursor:pointer;}
        .quick-btns{display:flex;gap:6px;flex-wrap:wrap;}
        .quick-btn{padding:5px 12px;border:1.5px solid #e0e0e0;border-radius:50px;font-size:0.7rem;font-weight:600;cursor:pointer;background:white;color:#888;transition:0.2s;}
        .quick-btn:hover{border-color:#4ecdc4;color:#4ecdc4;}
        .quick-btn.active{background:linear-gradient(45deg,#ff6b6b,#4ecdc4);color:white;border-color:transparent;}
        .apply-btn{background:linear-gradient(45deg,#ff6b6b,#4ecdc4);border:none;color:white;padding:8px 20px;border-radius:10px;font-weight:600;font-size:0.8rem;cursor:pointer;}
        .clear-btn{background:transparent;border:1.5px solid #e0e0e0;color:#aaa;padding:8px 16px;border-radius:10px;font-size:0.8rem;cursor:pointer;}
        .clear-btn:hover{border-color:#ff6b6b;color:#ff6b6b;}

        /* Active Filters */
        .active-filters{display:flex;gap:6px;flex-wrap:wrap;margin-top:10px;}
        .filter-pill{background:#e6f7f5;color:#4ecdc4;border:1px solid #b2ebe8;padding:3px 8px;border-radius:50px;font-size:0.7rem;font-weight:600;display:flex;align-items:center;gap:5px;}
        .filter-pill .pill-x{cursor:pointer;color:#aaa;font-size:0.7rem;}
        .filter-pill .pill-x:hover{color:#ff6b6b;}

        /* Table - Responsive */
        .table-container{background:white;border-radius:20px;box-shadow:0 4px 20px rgba(0,0,0,0.05);overflow-x:auto;margin-bottom:24px;}
        .table-header-bar{display:flex;justify-content:space-between;align-items:center;padding:12px 16px;border-bottom:1px solid #f0f2f5;flex-wrap:wrap;gap:10px;}
        .table-title{font-size:0.85rem;font-weight:600;color:#333;display:flex;align-items:center;gap:6px;}
        .record-info{font-size:0.7rem;color:#aaa;background:#f8f9fa;padding:3px 10px;border-radius:50px;}
        .payment-table{width:100%;border-collapse:collapse;min-width:750px;}
        .payment-table th{background:#f8fafc;color:#4ecdc4;border-bottom:2px solid #e0e0e0;font-weight:600;font-size:0.75rem;padding:12px 10px;text-align:center;}
        .payment-table td{color:#555;border-bottom:1px solid #f0f2f5;padding:10px 8px;font-size:0.8rem;text-align:center;}
        .payment-table tr:hover{background:#fafbfc;}
        .bill-badge{background:#e6f7f5;color:#4ecdc4;padding:3px 8px;border-radius:8px;font-weight:700;font-size:0.7rem;display:inline-block;}
        .bike-badge{background:#f8f9fa;color:#555;border:1px solid #e0e0e0;padding:2px 8px;border-radius:8px;font-size:0.7rem;}
        .status-paid{background:#d1fae5;color:#065f46;padding:2px 8px;border-radius:50px;font-size:0.65rem;font-weight:600;}
        .status-pending{background:#fee2e2;color:#991b1b;padding:2px 8px;border-radius:50px;font-size:0.65rem;font-weight:600;}
        .amount-text{background:linear-gradient(45deg,#ff6b6b,#4ecdc4);-webkit-background-clip:text;-webkit-text-fill-color:transparent;font-weight:700;}
        .btn-action{font-size:0.65rem;padding:3px 8px;border-radius:7px;font-weight:600;color:white!important;text-decoration:none;display:inline-block;margin:2px;}
        .btn-paid{background:#4ecdc4;}
        .btn-paid:hover{background:#38b2ac;}
        .btn-remind{background:#ff85a2;}
        .btn-view{background:#667eea;}
        .btn-del{background:#ff6b6b;}
        .btn-whatsapp{background:linear-gradient(45deg,#25D366,#128C7E);color:white!important;border-radius:50px;padding:3px 10px;text-decoration:none;font-weight:600;font-size:0.65rem;display:inline-flex;align-items:center;gap:3px;}

        /* Pagination */
        .pagination-wrap{display:flex;justify-content:space-between;align-items:center;padding:12px 16px;border-top:1px solid #f0f2f5;flex-wrap:wrap;gap:10px;}
        .page-info{font-size:0.75rem;color:#aaa;}
        .pagination-btns{display:flex;gap:5px;align-items:center;flex-wrap:wrap;}
        .pg-btn{min-width:30px;height:30px;border-radius:8px;border:1.5px solid #e0e0e0;background:white;color:#555;font-size:0.7rem;font-weight:600;cursor:pointer;display:flex;align-items:center;justify-content:center;padding:0 8px;}
        .pg-btn:hover{border-color:#4ecdc4;color:#4ecdc4;}
        .pg-btn.active{background:linear-gradient(45deg,#ff6b6b,#4ecdc4);color:white;border-color:transparent;}
        .pg-btn:disabled{opacity:0.3;cursor:not-allowed;}
        .per-page-wrap{display:flex;align-items:center;gap:6px;font-size:0.7rem;color:#aaa;}
        .per-page-select{border:1.5px solid #e0e0e0;border-radius:8px;padding:4px 8px;font-size:0.7rem;cursor:pointer;}
        .empty-state{text-align:center;padding:40px;color:#aaa;}
        .empty-state i{font-size:2rem;display:block;margin-bottom:10px;color:#e0e0e0;}

        /* ========== RESPONSIVE BREAKPOINTS ========== */
        @media (max-width: 768px) {
            .navbar {
                flex-direction: column;
                text-align: center;
                padding: 10px 3%;
            }
            .nav-links {
                justify-content: center;
                width: 100%;
            }
            .nav-links a {
                padding: 5px 10px;
                font-size: 0.75rem;
            }
            .user-info {
                margin-top: 5px;
            }
            .main-container {
                padding: 130px 3% 40px;
            }
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
                gap: 12px;
            }
            .stat-card {
                padding: 14px;
            }
            .stat-value {
                font-size: 1.1rem;
            }
            .filter-row1, .filter-row2 {
                flex-direction: column;
                align-items: stretch;
            }
            .search-wrap {
                width: 100%;
            }
            .f-select {
                width: 100%;
            }
            .date-range-group {
                justify-content: space-between;
                width: 100%;
            }
            .quick-btns {
                justify-content: center;
                width: 100%;
            }
            .apply-btn, .clear-btn {
                width: 100%;
                text-align: center;
            }
            .table-header-bar {
                flex-direction: column;
                align-items: flex-start;
            }
            .pagination-wrap {
                flex-direction: column;
                text-align: center;
            }
        }
        
        @media (max-width: 576px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }
            .page-header {
                flex-direction: column;
                align-items: flex-start;
            }
            .btn-back {
                width: 100%;
                justify-content: center;
            }
            .payment-table th, .payment-table td {
                font-size: 0.7rem;
                padding: 8px 5px;
            }
            .bill-badge {
                font-size: 0.6rem;
                padding: 2px 6px;
            }
            .btn-action {
                padding: 2px 6px;
                font-size: 0.6rem;
            }
            .btn-whatsapp {
                padding: 2px 8px;
                font-size: 0.6rem;
            }
            .nav-links a {
                padding: 4px 8px;
                font-size: 0.7rem;
            }
            .nav-links a i {
                display: none;
            }
            .user-info span {
                font-size: 0.7rem;
            }
            .logout-btn {
                font-size: 0.7rem;
            }
        }
        
        @media (max-width: 400px) {
            .nav-links {
                gap: 5px;
            }
            .nav-links a {
                padding: 4px 6px;
                font-size: 0.65rem;
            }
            .user-info {
                padding: 3px 8px;
            }
            .user-info span {
                font-size: 0.65rem;
            }
            .logo {
                font-size: 1.1rem;
            }
            .logo i {
                font-size: 1rem;
            }
        }
    </style>
</head>
<body>

<nav class="navbar">
    <a href="index.jsp" class="logo"><i class="fas fa-motorcycle"></i><span>BikeCare</span></a>
    <div class="nav-links">
        <a href="ownerDashboard"><i class="fas fa-tachometer-alt"></i> Dashboard</a>
        <a href="addcustomer.jsp"><i class="fas fa-user-plus"></i> Add Customer</a>
        <a href="bikeStatus"><i class="fas fa-tools"></i> Service Status</a>
        <div class="user-info">
            <span><i class="fas fa-user-circle"></i> ${sessionScope.userName} (OWNER)</span>
            <a href="LogoutServlet" class="logout-btn"><i class="fas fa-sign-out-alt"></i> Logout</a>
        </div>
    </div>
</nav>

<div class="main-container">
    <div class="container">

        <div class="page-header">
            <div class="page-title"><i class="fas fa-file-invoice-dollar"></i> Payment Records</div>
            <a href="ownerDashboard" class="btn-back"><i class="fas fa-arrow-left"></i> Back to Dashboard</a>
        </div>

        <!-- Stats -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon" style="background:#fff0f0;color:#ff6b6b;"><i class="fas fa-rupee-sign"></i></div>
                <div class="stat-label">Today's Collection</div>
                <div class="stat-value">₹ <%= String.format("%,.0f",todayTotal) %><span class="stat-badge badge-green">Today</span></div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background:#e6f7f5;color:#4ecdc4;"><i class="fas fa-calendar-week"></i></div>
                <div class="stat-label">Weekly Total</div>
                <div class="stat-value">₹ <%= String.format("%,.0f",weekTotal) %></div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background:#fff9e6;color:#d4a017;"><i class="fas fa-clock"></i></div>
                <div class="stat-label">Pending Payments</div>
                <div class="stat-value">₹ <%= String.format("%,.0f",pendingTotal) %><span class="stat-badge badge-red">Due</span></div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background:#e6f7f5;color:#4ecdc4;"><i class="fas fa-check-circle"></i></div>
                <div class="stat-label">Completed</div>
                <div class="stat-value"><%= completedCount %></div>
            </div>
        </div>

        <!-- Filter Card -->
        <div class="filter-card">
            <div class="filter-title"><i class="fas fa-filter"></i> Search & Filter</div>
            <div class="filter-row1">
                <div class="search-wrap">
                    <i class="fas fa-search search-icon-in"></i>
                    <input type="text" id="searchInput" class="f-input search-input-pad" placeholder="Bill No, Customer name, Bike No..." oninput="applyFilter()">
                </div>
                <select id="statusFilter" class="f-select" onchange="applyFilter()">
                    <option value="">All Status</option>
                    <option value="pending">⏳ Pending</option>
                    <option value="paid">✅ Paid</option>
                </select>
                <select id="monthFilter" class="f-select" onchange="syncMonthToDate(); applyFilter()">
                    <option value="">📅 All Months</option>
                    <% for(String m : months) {
                        String[] parts = m.split("-");
                        String[] mn = {"","Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"};
                        int mi = Integer.parseInt(parts[1]);
                        String ml = mn[mi] + " " + parts[0];
                    %>
                    <option value="<%= m %>"><%= ml %></option>
                    <% } %>
                </select>
            </div>
            <div class="filter-row2">
                <div class="date-range-group">
                    <span class="date-range-label"><i class="fas fa-calendar"></i> From</span>
                    <input type="date" id="dateFrom" class="date-inp" onchange="clearMonth();applyFilter()">
                    <span class="date-sep">→</span>
                    <span class="date-range-label">To</span>
                    <input type="date" id="dateTo" class="date-inp" onchange="clearMonth();applyFilter()">
                </div>
                <div class="quick-btns">
                    <button class="quick-btn" onclick="setQuick('today',this)">Today</button>
                    <button class="quick-btn" onclick="setQuick('yesterday',this)">Yesterday</button>
                    <button class="quick-btn" onclick="setQuick('week',this)">This Week</button>
                    <button class="quick-btn" onclick="setQuick('month',this)">This Month</button>
                    <button class="quick-btn" onclick="setQuick('last30',this)">Last 30 Days</button>
                </div>
                <button class="apply-btn" onclick="applyFilter()"><i class="fas fa-search"></i> Search</button>
                <button class="clear-btn" onclick="clearFilter()"><i class="fas fa-times"></i> Clear</button>
            </div>
            <div class="active-filters" id="activePills"></div>
        </div>

        <!-- Table -->
        <div class="table-container">
            <div class="table-header-bar">
                <div class="table-title"><i class="fas fa-list"></i> All Transactions</div>
                <div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;">
                    <div class="per-page-wrap">
                        Show
                        <select class="per-page-select" id="perPageSelect" onchange="changePerPage()">
                            <option value="10" selected>10</option>
                            <option value="25">25</option>
                            <option value="50">50</option>
                            <option value="99999">All</option>
                        </select>
                        per page
                    </div>
                    <span class="record-info" id="recordInfo">-- records</span>
                </div>
            </div>

            <div class="table-responsive">
                <table class="payment-table" id="paymentTable">
                    <thead>
                        <tr>
                            <th>Bill No</th>
                            <th>Customer</th>
                            <th>Bike No</th>
                            <th>Date & Time</th>
                            <th>Amount</th>
                            <th>Status</th>
                            <th>Actions</th>
                            <th>WhatsApp</th>
                        </tr>
                    </thead>
                    <tbody id="tableBody">
                    <% if(list.isEmpty()) { %>
                        <tr><td colspan="8" class="empty-state"><i class="fas fa-inbox"></i>No payment records found.</td></tr>
                    <% } else {
                        for(Payment pay : list) {
                            String status = (pay.getStatus()!=null)?pay.getStatus():"Pending";
                            int customerId = pay.getCustomerId();
                            String dateVal="-",timeVal="",monthVal="",dateRaw="";
                            if(pay.getCreatedAt()!=null){
                                String ts = pay.getCreatedAt().toString();
                                dateVal  = ts.substring(0,10);
                                timeVal  = ts.length()>15?ts.substring(11,16):"";
                                monthVal = ts.length()>=7?ts.substring(0,7):"";
                                dateRaw  = dateVal;
                            }
                            boolean isPaid="Paid".equalsIgnoreCase(status);
                    %>
                        <tr data-date="<%= dateRaw %>"
                            data-month="<%= monthVal %>"
                            data-status="<%= status.toLowerCase() %>"
                            data-search="bms-<%= pay.getId() %> <%= pay.getName().toLowerCase() %> <%= pay.getPhone() %> <%= pay.getBikeNo().toLowerCase() %>">
                            <td><span class="bill-badge">BMS-<%= pay.getId() %></span></td>
                            <td><div><%= pay.getName() %></div><div style="color:#aaa;font-size:0.65rem;"><%= pay.getPhone() %></div></td>
                            <td><span class="bike-badge"><%= pay.getBikeNo() %></span></td>
                            <td><div><%= dateVal %></div><div style="color:#aaa;font-size:0.6rem;"><%= timeVal %></div></td>
                            <td><span class="amount-text">₹<%= pay.getAmount() %></span></td>
                            <td><span class="<%= isPaid?"status-paid":"status-pending" %>"><%= isPaid?"✅ PAID":"⏳ PENDING" %></span></td>
                            <td>
                                <div style="display:flex;justify-content:center;gap:4px;flex-wrap:wrap;">
                                    <% if(!isPaid) { %>
                                        <a href="PaymentActionServlet?action=paid&id=<%= pay.getId() %>" class="btn-action btn-paid">Paid</a>
                                        <% if(customerId>0) { %><a href="SendReminderServlet?paymentId=<%= pay.getId() %>&custId=<%= customerId %>" class="btn-action btn-remind"><i class="fas fa-bell"></i></a><% } %>
                                    <% } %>
                                    <a href="ViewInvoiceServlet?id=<%= pay.getId() %>" class="btn-action btn-view"><i class="fas fa-eye"></i></a>
                                    <a href="PaymentActionServlet?action=delete&id=<%= pay.getId() %>" class="btn-action btn-del" onclick="return confirm('Delete this payment record?')"><i class="fas fa-trash"></i></a>
                                </div>
                            </td>
                            <td>
                                <a href="WhatsAppBillServlet?id=<%= pay.getId() %>" target="_blank" class="btn-whatsapp">
                                    <i class="fab fa-whatsapp"></i> Bill
                                </a>
                            </td>
                        </tr>
                    <% } } %>
                    </tbody>
                </table>
            </div>

            <div class="pagination-wrap" id="paginationWrap">
                <div class="page-info" id="pageInfo">Showing 0 of 0</div>
                <div class="pagination-btns" id="paginationBtns"></div>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    var allRows=[],filteredRows=[],currentPage=1,perPage=10;

    window.onload=function(){
        allRows=Array.from(document.querySelectorAll('#tableBody tr[data-date]'));
        filteredRows=allRows.slice();
        renderTable();
    };

    function setQuick(type, btn) {
        document.querySelectorAll('.quick-btn').forEach(b=>b.classList.remove('active'));
        btn.classList.add('active');
        var now=new Date();
        var from,to;
        to = fmtDate(now);
        if(type==='today'){
            from=fmtDate(now);
        } else if(type==='yesterday'){
            var y=new Date(now); y.setDate(y.getDate()-1);
            from=fmtDate(y); to=fmtDate(y);
        } else if(type==='week'){
            var w=new Date(now); w.setDate(w.getDate()-w.getDay());
            from=fmtDate(w);
        } else if(type==='month'){
            from=fmtDate(new Date(now.getFullYear(),now.getMonth(),1));
        } else if(type==='last30'){
            var l=new Date(now); l.setDate(l.getDate()-30);
            from=fmtDate(l);
        }
        document.getElementById('dateFrom').value=from;
        document.getElementById('dateTo').value=to;
        document.getElementById('monthFilter').value='';
        applyFilter();
    }

    function fmtDate(d){
        return d.getFullYear()+'-'+String(d.getMonth()+1).padStart(2,'0')+'-'+String(d.getDate()).padStart(2,'0');
    }

    function syncMonthToDate(){
        var mv=document.getElementById('monthFilter').value;
        if(!mv){
            document.getElementById('dateFrom').value='';
            document.getElementById('dateTo').value='';
            return;
        }
        var yr=parseInt(mv.split('-')[0]), mo=parseInt(mv.split('-')[1]);
        var firstDay=new Date(yr,mo-1,1);
        var lastDay =new Date(yr,mo,0);
        document.getElementById('dateFrom').value=fmtDate(firstDay);
        document.getElementById('dateTo').value  =fmtDate(lastDay);
        document.querySelectorAll('.quick-btn').forEach(b=>b.classList.remove('active'));
    }

    function clearMonth(){
        document.getElementById('monthFilter').value='';
        document.querySelectorAll('.quick-btn').forEach(b=>b.classList.remove('active'));
    }

    function applyFilter(){
        var search  = document.getElementById('searchInput').value.toLowerCase().trim();
        var status  = document.getElementById('statusFilter').value.toLowerCase();
        var fromVal = document.getElementById('dateFrom').value;
        var toVal   = document.getElementById('dateTo').value;

        filteredRows=allRows.filter(function(row){
            var rowSearch = (row.getAttribute('data-search')||'').toLowerCase();
            var rowStatus = (row.getAttribute('data-status')||'').toLowerCase();
            var rowDate   = row.getAttribute('data-date')||'';

            var matchSearch = !search || rowSearch.includes(search);
            var matchStatus = !status || rowStatus.includes(status);
            var matchFrom   = !fromVal || rowDate >= fromVal;
            var matchTo     = !toVal   || rowDate <= toVal;

            return matchSearch && matchStatus && matchFrom && matchTo;
        });

        currentPage=1;
        renderTable();
        updatePills(search, status, fromVal, toVal);
    }

    function updatePills(search, status, from, to){
        var wrap=document.getElementById('activePills');
        wrap.innerHTML='';
        if(search) addPill(wrap,'🔍 '+search,()=>{document.getElementById('searchInput').value='';applyFilter();});
        if(status) addPill(wrap,'Status: '+status,()=>{document.getElementById('statusFilter').value='';applyFilter();});
        if(from||to){
            var label=(from&&to)?from+' → '+to:(from?'From: '+from:'To: '+to);
            addPill(wrap,'📅 '+label,()=>{
                document.getElementById('dateFrom').value='';
                document.getElementById('dateTo').value='';
                document.getElementById('monthFilter').value='';
                document.querySelectorAll('.quick-btn').forEach(b=>b.classList.remove('active'));
                applyFilter();
            });
        }
    }
    function addPill(wrap,text,onClose){
        var p=document.createElement('span');
        p.className='filter-pill';
        p.innerHTML=text+' <span class="pill-x" title="Remove">✕</span>';
        p.querySelector('.pill-x').onclick=onClose;
        wrap.appendChild(p);
    }

    function clearFilter(){
        document.getElementById('searchInput').value='';
        document.getElementById('statusFilter').value='';
        document.getElementById('monthFilter').value='';
        document.getElementById('dateFrom').value='';
        document.getElementById('dateTo').value='';
        document.querySelectorAll('.quick-btn').forEach(b=>b.classList.remove('active'));
        filteredRows=allRows.slice();
        currentPage=1;
        renderTable();
        document.getElementById('activePills').innerHTML='';
    }

    function changePerPage(){
        perPage=parseInt(document.getElementById('perPageSelect').value);
        currentPage=1;
        renderTable();
    }

    function renderTable(){
        var total=filteredRows.length;
        var totalPgs=Math.max(1,Math.ceil(total/perPage));
        if(currentPage>totalPgs) currentPage=totalPgs;
        var start=(currentPage-1)*perPage;
        var end=Math.min(start+perPage,total);

        allRows.forEach(r=>r.style.display='none');
        filteredRows.slice(start,end).forEach(r=>r.style.display='');

        var empty=document.getElementById('emptyRow');
        if(total===0){
            if(!empty){
                var tr=document.createElement('tr');tr.id='emptyRow';
                tr.innerHTML='<td colspan="8" class="empty-state"><i class="fas fa-search"></i>No records found for selected filters.</td>';
                document.getElementById('tableBody').appendChild(tr);
            }
        } else { if(empty) empty.remove(); }

        document.getElementById('recordInfo').textContent=total+' records';
        document.getElementById('pageInfo').textContent=total===0?'No records':'Showing '+(start+1)+'-'+end+' of '+total;
        renderPagination(totalPgs);
    }

    function renderPagination(totalPgs){
        var wrap=document.getElementById('paginationBtns'); wrap.innerHTML='';
        var prev=mkBtn('<i class="fas fa-chevron-left"></i>',currentPage<=1);
        prev.onclick=()=>{if(currentPage>1){currentPage--;renderTable();}};
        wrap.appendChild(prev);

        var sp=Math.max(1,currentPage-2),ep=Math.min(totalPgs,sp+4);
        if(ep-sp<4) sp=Math.max(1,ep-4);

        if(sp>1){var b=mkBtn('1',false);b.onclick=()=>{currentPage=1;renderTable();};wrap.appendChild(b);
            if(sp>2){var d=mkBtn('…',true);d.style.border='none';wrap.appendChild(d);}}

        for(var i=sp;i<=ep;i++){(function(pg){
            var b=mkBtn(pg,false);
            if(pg===currentPage)b.classList.add('active');
            b.onclick=()=>{currentPage=pg;renderTable();};
            wrap.appendChild(b);
        })(i);}

        if(ep<totalPgs){
            if(ep<totalPgs-1){var d2=mkBtn('…',true);d2.style.border='none';wrap.appendChild(d2);}
            var bl=mkBtn(totalPgs,false);bl.onclick=()=>{currentPage=totalPgs;renderTable();};wrap.appendChild(bl);}

        var next=mkBtn('<i class="fas fa-chevron-right"></i>',currentPage>=totalPgs);
        next.onclick=()=>{if(currentPage<totalPgs){currentPage++;renderTable();}};
        wrap.appendChild(next);
    }

    function mkBtn(label,disabled){
        var b=document.createElement('button');
        b.className='pg-btn';b.innerHTML=label;
        if(disabled)b.disabled=true;
        return b;
    }
</script>
</body>
</html>