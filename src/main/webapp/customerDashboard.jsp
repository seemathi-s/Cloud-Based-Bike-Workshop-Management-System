 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.Map, java.util.ArrayList, com.bike.model.Bill, com.bike.util.LanguageHelper" %>
<%
    java.util.Properties msg = LanguageHelper.getMessages(session);

    List<Bill> bills = (List<Bill>) request.getAttribute("bills");
    String customerName = (String) request.getAttribute("customerName");
    String bikeModel = (String) request.getAttribute("bikeModel");
    String bikeNumber = (String) request.getAttribute("bikeNumber");
    Integer totalBills = (Integer) request.getAttribute("totalBills");
    Integer pendingBills = (Integer) request.getAttribute("pendingBills");
    Integer paidBills = (Integer) request.getAttribute("paidBills");
    Integer totalShops = (Integer) request.getAttribute("totalShops");
    Double totalSpent = (Double) request.getAttribute("totalSpent");
    Integer customerId = (Integer) request.getAttribute("customerId");

    if(customerName == null) customerName = "Customer";
    if(bikeModel == null) bikeModel = "Bike";
    if(bikeNumber == null) bikeNumber = "TN 00 AA 0000";
    if(totalBills == null) totalBills = 0;
    if(pendingBills == null) pendingBills = 0;
    if(paidBills == null) paidBills = 0;
    if(totalShops == null) totalShops = 0;
    if(totalSpent == null) totalSpent = 0.0;
    if(customerId == null) customerId = 0;

    String reminderPaymentId = (String) request.getAttribute("reminderPaymentId");
    Boolean showReminderAttr = (Boolean) request.getAttribute("showReminder");
    boolean showReminder = showReminderAttr != null && showReminderAttr && reminderPaymentId != null;

    List<Map<String,String>> historyList = (List<Map<String,String>>) request.getAttribute("historyList");
    if(historyList == null) historyList = new ArrayList<>();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=yes">
    <title>My Dashboard - BikeCare</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Inter',sans-serif; }
        body { background:#f5f7fa; min-height:100vh; }
        
        /* ========== RESPONSIVE LAYOUT ========== */
        .dashboard-wrapper { display:flex; min-height:100vh; position:relative; }
        
        /* SIDEBAR - Responsive */
        .sidebar { 
            width:280px; 
            background:white; 
            box-shadow:2px 0 10px rgba(0,0,0,0.03); 
            padding:30px 0; 
            position:fixed; 
            left:0;
            top:0;
            height:100vh; 
            overflow-y:auto; 
            z-index:1000;
            transition:transform 0.3s ease;
        }
        .sidebar-header { padding:0 25px 30px 25px; border-bottom:1px solid #edf2f7; }
        .sidebar-header h2 { font-size:1.5rem; font-weight:700; color:#1e293b; margin-bottom:5px; }
        .sidebar-header h2 i { color:#4ecdc4; margin-right:8px; }
        .sidebar-header p { color:#4ecdc4; font-size:0.85rem; font-weight:500; }
        .sidebar-menu { padding:20px 15px; }
        .menu-item { 
            display:flex; 
            align-items:center; 
            padding:12px 20px; 
            margin:5px 0; 
            border-radius:12px; 
            color:#64748b; 
            text-decoration:none; 
            transition:0.3s; 
            font-weight:500; 
            cursor:pointer; 
        }
        .menu-item i { width:24px; font-size:1.1rem; margin-right:15px; color:#4ecdc4; }
        .menu-item:hover { background:#f0f9ff; color:#1e293b; }
        .menu-item.active { background:#4ecdc4; color:white; }
        .menu-item.active i { color:white; }
        
        /* Language Toggle */
        .lang-toggle { display:flex; gap:8px; padding:15px 25px; border-top:1px solid #edf2f7; margin-top:10px; flex-wrap:wrap; }
        .lang-btn { padding:6px 18px; border-radius:15px; cursor:pointer; font-weight:600; font-size:0.8rem; transition:0.3s; border:none; }
        .lang-btn-en { background:#4ecdc4; color:white; }
        .lang-btn-ta { background:#ff6b6b; color:white; }
        
        /* Mobile Menu Toggle */
        .mobile-menu-toggle {
            display:none;
            position:fixed;
            top:15px;
            left:15px;
            z-index:1100;
            background:#4ecdc4;
            border:none;
            border-radius:50%;
            width:45px;
            height:45px;
            color:white;
            font-size:1.2rem;
            cursor:pointer;
            box-shadow:0 2px 10px rgba(0,0,0,0.2);
            align-items:center;
            justify-content:center;
        }
        
        /* Overlay for mobile */
        .sidebar-overlay {
            display:none;
            position:fixed;
            top:0;
            left:0;
            width:100%;
            height:100%;
            background:rgba(0,0,0,0.5);
            z-index:999;
        }
        
        /* MAIN CONTENT */
        .main-content { 
            flex:1; 
            margin-left:280px; 
            padding:30px; 
            transition:margin 0.3s ease;
        }
        
        /* Welcome Header */
        .welcome-header { 
            background:white; 
            border-radius:20px; 
            padding:25px 30px; 
            margin-bottom:25px; 
            box-shadow:0 2px 8px rgba(0,0,0,0.02); 
            border:1px solid #edf2f7; 
            display:flex; 
            justify-content:space-between; 
            align-items:center; 
            flex-wrap:wrap; 
            gap:15px; 
        }
        .welcome-text h1 { font-size:1.5rem; font-weight:700; color:#1e293b; margin-bottom:5px; }
        .welcome-text h1 i { color:#4ecdc4; margin-right:10px; }
        .welcome-text p { color:#64748b; font-size:0.9rem; }
        .bike-detail { color:#4ecdc4; font-weight:500; }
        
        /* Content Cards */
        .content-card { background:white; border-radius:20px; padding:25px; box-shadow:0 2px 8px rgba(0,0,0,0.02); border:1px solid #edf2f7; margin-bottom:25px; }
        .card-title { display:flex; align-items:center; gap:10px; margin-bottom:20px; padding-bottom:10px; border-bottom:2px solid #4ecdc4; flex-wrap:wrap; }
        .card-title i { color:#4ecdc4; font-size:1.1rem; }
        .card-title h3 { font-size:1rem; font-weight:600; color:#1e293b; margin:0; }
        
        /* Dashboard Stats Grid */
        .stats-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:16px; margin-bottom:20px; }
        .stats-grid-2 { display:grid; grid-template-columns:2fr 1fr; gap:16px; margin-bottom:20px; }
        .stat-box { border-radius:16px; padding:20px; color:white; position:relative; overflow:hidden; }
        .stat-box .stat-value { font-size:1.8rem; font-weight:700; line-height:1; }
        .stat-box .stat-label { font-size:0.7rem; font-weight:600; opacity:0.85; text-transform:uppercase; margin-bottom:8px; }
        .stat-box .stat-sub { font-size:0.7rem; opacity:0.75; margin-top:6px; }
        
        /* Status Badges */
        .status-paid { background:#d1fae5; color:#065f46; padding:3px 10px; border-radius:50px; font-size:0.7rem; font-weight:600; }
        .status-pending { background:#fee2e2; color:#991b1b; padding:3px 10px; border-radius:50px; font-size:0.7rem; font-weight:600; }
        
        /* Buttons */
        .btn-view-invoice { 
            background:linear-gradient(45deg,#ff6b6b,#4ecdc4); 
            color:white; 
            border:none; 
            padding:5px 14px; 
            border-radius:50px; 
            font-size:0.7rem; 
            font-weight:600; 
            cursor:pointer; 
            text-decoration:none; 
            display:inline-flex; 
            align-items:center; 
            gap:4px; 
        }
        .btn-view-invoice:hover { opacity:0.85; color:white; }
        
        /* Table Responsive */
        .table-responsive { overflow-x:auto; -webkit-overflow-scrolling:touch; }
        .bills-table { min-width:650px; width:100%; }
        .bills-table th, .bills-table td { white-space:nowrap; vertical-align:middle; padding:12px; }
        
        /* Filter Bar */
        .filter-bar { display:flex; gap:10px; margin-bottom:15px; flex-wrap:wrap; }
        .filter-input { flex:1; min-width:200px; position:relative; }
        .filter-input input { width:100%; padding:10px 12px 10px 35px; border:1.5px solid #e0e0e0; border-radius:10px; font-size:0.8rem; outline:none; }
        .filter-input i { position:absolute; left:12px; top:50%; transform:translateY(-50%); color:#aaa; }
        .filter-select { padding:10px 14px; border:1.5px solid #e0e0e0; border-radius:10px; font-size:0.8rem; background:white; cursor:pointer; }
        .date-range { display:flex; align-items:center; gap:8px; background:#f8fafc; border:1.5px solid #e0e0e0; border-radius:10px; padding:8px 12px; flex-wrap:wrap; }
        .date-range input { border:none; background:transparent; font-size:0.8rem; outline:none; }
        .quick-date-btn { padding:8px 15px; border:1.5px solid #e0e0e0; border-radius:50px; font-size:0.7rem; font-weight:600; background:white; cursor:pointer; transition:0.2s; }
        .quick-date-btn:hover { background:#4ecdc4; color:white; border-color:#4ecdc4; }
        
        /* History Cards */
        .history-card { background:white; border:1px solid #edf2f7; border-radius:14px; margin-bottom:12px; overflow:hidden; }
        .history-card-header { display:flex; justify-content:space-between; align-items:center; padding:14px 16px; background:#f8fafc; cursor:pointer; flex-wrap:wrap; gap:10px; }
        .history-card-body { padding:14px 16px; display:none; border-top:1px solid #f0f2f5; }
        .history-card-body.open { display:block; }
        
        /* Payment Cards */
        .pay-card { background:white; border-radius:16px; padding:16px 20px; margin-bottom:12px; box-shadow:0 2px 8px rgba(0,0,0,0.04); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px; }
        .pay-status-tab { padding:8px 18px; border:1.5px solid #e0e0e0; border-radius:50px; font-size:0.75rem; font-weight:600; background:white; cursor:pointer; transition:0.2s; }
        .pay-status-tab.active-tab { background:#4ecdc4; color:white; border-color:#4ecdc4; }
        
        /* Live Tracking */
        .live-tracking-card { background:white; border-radius:20px; padding:25px; margin-top:25px; border:1px solid #edf2f7; }
        .stage-dots { display:flex; align-items:center; justify-content:center; gap:6px; flex-wrap:wrap; margin:15px 0; }
        .stage-dot { text-align:center; min-width:65px; }
        .stage-dot-circle { width:40px; height:40px; border-radius:50%; display:flex; align-items:center; justify-content:center; font-size:1.1rem; margin:0 auto 4px; border:2px solid #e0e0e0; background:#f8f9fa; }
        .stage-dot-circle.active { background:#e6f7f5; border-color:#4ecdc4; animation:pulseLive 1.5s infinite; }
        .stage-dot-circle.done { background:#e6f7f5; border-color:#4ecdc4; }
        .stage-label { font-size:0.55rem; font-weight:600; color:#aaa; }
        .stage-label.active-label { color:#4ecdc4; }
        .stage-arrow { color:#ccc; font-size:0.8rem; margin-bottom:20px; }
        
        @keyframes pulseLive { 0%,100% { box-shadow:0 0 0 0 rgba(78,205,196,0.4); } 50% { box-shadow:0 0 0 6px rgba(78,205,196,0); } }
        @keyframes blink { 0%,100% { opacity:1; } 50% { opacity:0.3; } }
        
        /* Reminder Overlay */
        .reminder-overlay { position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(0,0,0,0.6); z-index:9999; display:flex; align-items:center; justify-content:center; backdrop-filter:blur(4px); }
        .reminder-card { width:90%; max-width:480px; background:white; border-radius:20px; overflow:hidden; animation:popIn 0.3s ease; }
        @keyframes popIn { from{transform:scale(0.9);opacity:0;} to{transform:scale(1);opacity:1;} }
        
        .dashboard-footer { text-align:center; margin-top:30px; color:#94a3b8; font-size:0.75rem; }
        
        /* ========== RESPONSIVE BREAKPOINTS ========== */
        @media (max-width: 992px) {
            .stats-grid { grid-template-columns:repeat(3,1fr); gap:12px; }
            .stats-grid-2 { grid-template-columns:1fr 1fr; }
        }
        @media (max-width: 768px) {
            .mobile-menu-toggle { display:flex; }
            .sidebar { transform:translateX(-100%); }
            .sidebar.open { transform:translateX(0); }
            .main-content { margin-left:0; padding:70px 15px 20px; }
            .sidebar-overlay { display:block; }
            .sidebar-overlay.active { display:block; }
            .welcome-header { padding:18px 20px; }
            .welcome-text h1 { font-size:1.2rem; }
            .stats-grid { grid-template-columns:repeat(2,1fr); gap:10px; }
            .stats-grid-2 { grid-template-columns:1fr; gap:10px; }
            .stat-box { padding:15px; }
            .stat-box .stat-value { font-size:1.4rem; }
            .filter-bar { flex-direction:column; }
            .filter-input { width:100%; }
            .filter-select { width:100%; }
            .date-range { width:100%; justify-content:space-between; }
            .quick-date-btn { padding:6px 12px; font-size:0.65rem; }
            .history-card-header { flex-direction:column; align-items:flex-start; }
            .pay-card { flex-direction:column; align-items:flex-start; }
            .stage-dots { gap:4px; }
            .stage-dot { min-width:50px; }
            .stage-dot-circle { width:32px; height:32px; font-size:0.9rem; }
            .stage-label { font-size:0.45rem; }
        }
        @media (max-width: 576px) {
            .stats-grid { grid-template-columns:1fr; }
            .welcome-header .btn-primary { width:100%; text-align:center; }
            .card-title { flex-direction:column; align-items:flex-start; }
            .bills-table th, .bills-table td { padding:8px; font-size:0.7rem; }
            .pay-status-tab { padding:6px 12px; font-size:0.65rem; }
            .reminder-card { width:95%; margin:10px; }
        }
    </style>
</head>
<body>

<!-- Mobile Menu Toggle -->
<button class="mobile-menu-toggle" onclick="toggleSidebar()">
    <i class="fas fa-bars"></i>
</button>
<div class="sidebar-overlay" id="sidebarOverlay" onclick="closeSidebar()"></div>

<div class="dashboard-wrapper">

    <!-- Sidebar -->
    <div class="sidebar" id="sidebar">
        <div class="sidebar-header">
            <h2><i class="fas fa-motorcycle"></i> BikeCare</h2>
            <p><i class="fas fa-user-circle"></i> <%= msg.getProperty("cust.welcome") %>, <%= customerName %>!</p>
        </div>
        <div class="sidebar-menu">
            <a href="index.jsp" class="menu-item" style="text-decoration:none;margin-bottom:10px;">
                <i class="fas fa-arrow-left"></i> <span><%= msg.getProperty("nav.home") %></span>
            </a>
            <div style="height:1px;background:#edf2f7;margin:5px 0;"></div>
            <div class="menu-item active" onclick="showSection('dashboard',event)"><i class="fas fa-home"></i><span><%= msg.getProperty("cust.dashboard") %></span></div>
            <div class="menu-item" onclick="showSection('bills',event)"><i class="fas fa-file-invoice"></i><span><%= msg.getProperty("cust.viewBill") %></span></div>
            <div class="menu-item" onclick="showSection('history',event)"><i class="fas fa-history"></i><span><%= msg.getProperty("cust.serviceHistory") %></span></div>
            <div class="menu-item" onclick="showSection('next-service',event)"><i class="fas fa-calendar-alt"></i><span><%= msg.getProperty("cust.nextServiceDate") %></span></div>
            <div class="menu-item" onclick="showSection('payment',event)"><i class="fas fa-credit-card"></i><span><%= msg.getProperty("cust.paymentStatus") %></span></div>
            <div class="menu-item" onclick="showSection('reminders',event)"><i class="fas fa-bell"></i><span><%= msg.getProperty("cust.reminders") %></span></div>
        </div>

        <!-- Language Toggle -->
        <div class="lang-toggle">
            <form action="setLanguage" method="post" style="display:inline;margin:0;">
                <input type="hidden" name="lang" value="en">
                <input type="hidden" name="redirect" value="customerDashboard">
                <button type="submit" class="lang-btn lang-btn-en">🇬🇧 ENGLISH</button>
            </form>
            <form action="setLanguage" method="post" style="display:inline;margin:0;">
                <input type="hidden" name="lang" value="ta">
                <input type="hidden" name="redirect" value="customerDashboard">
                <button type="submit" class="lang-btn lang-btn-ta">🇮🇳 தமிழ்</button>
            </form>
        </div>

        <div style="padding:15px;margin-top:10px;border-top:1px solid #edf2f7;">
            <a href="LogoutServlet" class="menu-item" style="text-decoration:none;color:#ff6b6b;background:#fff5f5;">
                <i class="fas fa-sign-out-alt" style="color:#ff6b6b;"></i>
                <span><%= msg.getProperty("nav.logout") %></span>
            </a>
        </div>
    </div>

    <div class="main-content" id="mainContent">

        <!-- Welcome Header -->
        <div class="welcome-header">
            <div class="welcome-text">
                <h1><i class="fas fa-hand-wave"></i> <%= msg.getProperty("cust.welcome") %>, <%= customerName %>!</h1>
                <p class="bike-detail"><i class="fas fa-motorcycle me-2"></i><%= bikeModel %> - <%= bikeNumber %></p>
            </div>
            <button class="btn btn-primary" onclick="showSection('bills',event)" style="background:linear-gradient(45deg,#ff6b6b,#4ecdc4);border:none;padding:10px 20px;border-radius:50px;"><i class="fas fa-file-invoice"></i> <%= msg.getProperty("cust.viewBill") %></button>
        </div>

        <%
            String trackStage=null,trackBike=null,trackService=null,trackNotes=null;
            int trackPct=0; String trackBillNo=null; boolean hasActiveService=false;
            try {
                java.sql.Connection tCon=com.bike.util.DBConnection.getConnection();
                java.sql.PreparedStatement tPs=tCon.prepareStatement(
                    "SELECT * FROM bike_service_tracking WHERE customer_id=? AND is_active=1 AND is_completed=0 ORDER BY last_updated DESC LIMIT 1");
                tPs.setInt(1,customerId);
                java.sql.ResultSet tRs=tPs.executeQuery();
                if(tRs.next()){
                    hasActiveService=true;
                    trackStage=tRs.getString("current_stage"); trackBike=tRs.getString("bike_number");
                    trackService=tRs.getString("service_type"); trackNotes=tRs.getString("mechanic_notes");
                    trackBillNo="BMS-"+tRs.getInt("id");
                    String svcL=trackService!=null?trackService.toLowerCase():"";
                    String stg=trackStage!=null?trackStage:"";
                    if(svcL.contains("repair")&&svcL.contains("wash")){
                        if(stg.equals("JOB_CARD"))trackPct=5;else if(stg.equals("REPAIR"))trackPct=40;
                        else if(stg.equals("WASH"))trackPct=70;else if(stg.equals("DRYING"))trackPct=85;
                        else if(stg.equals("READY"))trackPct=100;else trackPct=5;
                    }else if(svcL.contains("general")){
                        if(stg.equals("JOB_CARD"))trackPct=5;else if(stg.equals("SERVICING"))trackPct=50;
                        else if(stg.equals("WASH"))trackPct=75;else if(stg.equals("DRYING"))trackPct=85;
                        else if(stg.equals("READY"))trackPct=100;else trackPct=5;
                    }else if(svcL.contains("repair")){
                        if(stg.equals("JOB_CARD"))trackPct=10;else if(stg.equals("INSPECTION"))trackPct=30;
                        else if(stg.equals("REPAIR"))trackPct=70;else if(stg.equals("READY"))trackPct=100;else trackPct=10;
                    }else{
                        if(stg.equals("JOB_CARD"))trackPct=10;else if(stg.equals("WATER_WASH"))trackPct=50;
                        else if(stg.equals("DRYING"))trackPct=80;else if(stg.equals("READY"))trackPct=100;else trackPct=10;
                    }
                }
                tCon.close();
            }catch(Exception te){te.printStackTrace();}
        %>

        <!-- DASHBOARD SECTION -->
        <div id="dashboard-section" class="dashboard-section active-section">
            <div class="content-card">
                <div class="card-title"><i class="fas fa-home"></i><h3><%= msg.getProperty("cust.dashboardOverview") %></h3></div>
                <div class="stats-grid">
                    <div class="stat-box" style="background:linear-gradient(135deg,#667eea,#764ba2);">
                        <div class="stat-label"><%= msg.getProperty("cust.totalBills") %></div>
                        <div class="stat-value"><%= totalBills %></div>
                        <div class="stat-sub"><i class="fas fa-file-invoice me-1"></i><%= msg.getProperty("cust.allTimeRecords") %></div>
                    </div>
                    <div class="stat-box" style="background:linear-gradient(135deg,#f093fb,#f5576c);">
                        <div class="stat-label"><%= msg.getProperty("cust.pending") %></div>
                        <div class="stat-value"><%= pendingBills %></div>
                        <div class="stat-sub"><i class="fas fa-clock me-1"></i><%= msg.getProperty("cust.awaitingPayment") %></div>
                    </div>
                    <div class="stat-box" style="background:linear-gradient(135deg,#4ecdc4,#44a3a0);">
                        <div class="stat-label"><%= msg.getProperty("cust.completed") %></div>
                        <div class="stat-value"><%= paidBills %></div>
                        <div class="stat-sub"><i class="fas fa-check-circle me-1"></i><%= msg.getProperty("cust.paidBills") %></div>
                    </div>
                </div>
                <div class="stats-grid-2">
                    <div class="stat-box" style="background:linear-gradient(135deg,#f7971e,#ffd200);color:#333;">
                        <div class="stat-label"><%= msg.getProperty("cust.totalSpent") %></div>
                        <div class="stat-value">₹<%= totalSpent %></div>
                        <div class="stat-sub"><%= msg.getProperty("cust.acrossAllServices") %></div>
                    </div>
                    <div class="stat-box" style="background:white;border:2px solid #edf2f7;color:#333;text-align:center;">
                        <div style="width:45px;height:45px;background:#e6f7f5;border-radius:12px;display:flex;align-items:center;justify-content:center;margin:0 auto 10px;">
                            <i class="fas fa-store" style="color:#4ecdc4;font-size:1.2rem;"></i>
                        </div>
                        <div class="stat-label" style="color:#aaa;"><%= msg.getProperty("cust.totalShops") %></div>
                        <div class="stat-value" style="font-size:1.5rem;"><%= totalShops %></div>
                    </div>
                </div>
                <div style="display:flex;gap:10px;margin-top:15px;flex-wrap:wrap;">
                    <button onclick="showSection('bills',event)" class="btn-view-invoice" style="padding:10px 20px;"><i class="fas fa-file-invoice"></i> <%= msg.getProperty("cust.viewBill") %></button>
                    <button onclick="showSection('history',event)" class="btn-view-invoice" style="background:#667eea;padding:10px 20px;"><i class="fas fa-history"></i> <%= msg.getProperty("cust.serviceHistory") %></button>
                    <button onclick="showSection('payment',event)" class="btn-view-invoice" style="background:#f5576c;padding:10px 20px;"><i class="fas fa-credit-card"></i> <%= msg.getProperty("cust.paymentStatus") %></button>
                </div>
            </div>

            <!-- LIVE TRACKING -->
            <% if(hasActiveService){ %>
            <div class="live-tracking-card">
                <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:15px;flex-wrap:wrap;gap:10px;">
                    <div style="display:flex;align-items:center;gap:10px;">
                        <div style="width:10px;height:10px;background:#4ecdc4;border-radius:50%;animation:blink 1.5s infinite;"></div>
                        <h5 style="margin:0;font-weight:700;color:#1e293b;"><%= msg.getProperty("cust.liveTracking") %></h5>
                    </div>
                    <span style="background:#e6f7f5;color:#4ecdc4;padding:4px 12px;border-radius:50px;font-size:0.7rem;font-weight:600;">🔴 LIVE</span>
                </div>
                <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:12px;margin-bottom:20px;">
                    <div style="background:#f8fafc;border-radius:10px;padding:10px;">
                        <div style="font-size:0.6rem;font-weight:600;color:#aaa;"><%= msg.getProperty("cust.bike") %></div>
                        <div style="font-size:0.85rem;font-weight:700;"><%= trackBike %></div>
                    </div>
                    <div style="background:#f8fafc;border-radius:10px;padding:10px;">
                        <div style="font-size:0.6rem;font-weight:600;color:#aaa;"><%= msg.getProperty("cust.service") %></div>
                        <div style="font-size:0.85rem;font-weight:700;"><%= trackService %></div>
                    </div>
                    <div style="background:#f8fafc;border-radius:10px;padding:10px;">
                        <div style="font-size:0.6rem;font-weight:600;color:#aaa;"><%= msg.getProperty("cust.billNo") %></div>
                        <div style="font-size:0.85rem;font-weight:700;color:#4ecdc4;"><%= trackBillNo %></div>
                    </div>
                </div>
                <div style="background:#f0f2f5;border-radius:50px;height:8px;margin:15px 0;overflow:hidden;">
                    <div style="height:100%;width:<%= trackPct %>%;background:linear-gradient(45deg,#ff6b6b,#4ecdc4);border-radius:50px;"></div>
                </div>
                <div style="text-align:center;margin-top:10px;"><span style="font-size:0.7rem;color:#64748b;"><%= trackPct %>% <%= msg.getProperty("cust.complete") %></span></div>
            </div>
            <% } %>
        </div>

        <!-- BILLS SECTION -->
        <div id="bills-section" class="dashboard-section" style="display:none;">
            <div class="content-card">
                <div class="card-title"><i class="fas fa-file-invoice"></i><h3><%= msg.getProperty("cust.myBills") %></h3></div>
                
                <div class="filter-bar">
                    <div class="filter-input">
                        <i class="fas fa-search"></i>
                        <input type="text" id="billSearchInput" placeholder="<%= msg.getProperty("cust.searchPlaceholder") %>" oninput="filterBills()">
                    </div>
                    <select id="billStatusFilter" class="filter-select" onchange="filterBills()">
                        <option value=""><%= msg.getProperty("cust.allStatus") %></option>
                        <option value="paid"><%= msg.getProperty("cust.paid") %></option>
                        <option value="pending"><%= msg.getProperty("cust.pendingStatus") %></option>
                    </select>
                </div>
                
                <div class="table-responsive">
                    <table class="table table-hover bills-table">
                        <thead class="table-light">
                            <tr>
                                <th><%= msg.getProperty("cust.billNo") %></th>
                                <th><%= msg.getProperty("cust.date") %></th>
                                <th><%= msg.getProperty("cust.shopName") %></th>
                                <th><%= msg.getProperty("cust.serviceType") %></th>
                                <th><%= msg.getProperty("cust.amount") %></th>
                                <th><%= msg.getProperty("cust.status") %></th>
                                <th><%= msg.getProperty("cust.action") %></th>
                            </tr>
                        </thead>
                        <tbody id="billsTableBody">
                            <% if(bills!=null&&!bills.isEmpty()){ for(Bill bill:bills){
                                String sc="PAID".equalsIgnoreCase(bill.getStatus())?"status-paid":"status-pending";
                                String statusVal="PAID".equalsIgnoreCase(bill.getStatus())?"paid":"pending";
                            %>
                            <tr class="bill-row" data-billno="<%= bill.getBillNo()!=null?bill.getBillNo().toLowerCase():"" %>" data-status="<%= statusVal %>">
                                <td><strong><%= bill.getBillNo() %></strong></td>
                                <td><%= bill.getServiceDate() %></td>
                                <td><%= bill.getShopName() %></td>
                                <td><%= bill.getServiceType() %></td>
                                <td class="fw-bold">₹<%= bill.getAmount() %></td>
                                <td><span class="<%= sc %>"><%= bill.getStatus() %></span></td>
                                <td><a href="ViewInvoiceServlet?id=<%= bill.getId() %>" class="btn-view-invoice"><i class="fas fa-eye"></i> <%= msg.getProperty("cust.view") %></a></td>
                            </tr>
                            <%}}else{%>
                            <tr><td colspan="7" class="text-center p-4"><%= msg.getProperty("cust.noBills") %></td></tr>
                            <%}%>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- SERVICE HISTORY SECTION -->
        <div id="history-section" class="dashboard-section" style="display:none;">
            <div class="content-card">
                <div class="card-title"><i class="fas fa-history"></i><h3><%= msg.getProperty("cust.serviceHistory") %></h3></div>
                <% if(historyList.isEmpty()){ %>
                <div class="text-center p-5"><i class="fas fa-history fa-3x text-muted mb-3"></i><p><%= msg.getProperty("cust.noHistory") %></p></div>
                <% } else { for(Map<String,String> h:historyList){ boolean isPaid="PAID".equalsIgnoreCase(h.get("status")); %>
                <div class="history-card">
                    <div class="history-card-header" onclick="toggleHist('hb-<%= h.get("id") %>')">
                        <div><strong><%= h.get("serviceType") %></strong><br><small><%= h.get("billNo") %> | <%= h.get("date") %></small></div>
                        <div>₹<%= h.get("amount") %> <span class="<%= isPaid?"status-paid":"status-pending" %>"><%= isPaid?msg.getProperty("cust.paid"):msg.getProperty("cust.pendingStatus") %></span> <i class="fas fa-chevron-down"></i></div>
                    </div>
                    <div class="history-card-body" id="hb-<%= h.get("id") %>">
                        <p><strong><%= msg.getProperty("cust.shop") %>:</strong> <%= h.get("shopName") %></p>
                        <p><strong><%= msg.getProperty("cust.notes") %>:</strong> <%= h.get("notes")!=null?h.get("notes"):"-" %></p>
                        <a href="ViewInvoiceServlet?id=<%= h.get("id") %>" class="btn-view-invoice"><i class="fas fa-eye"></i> <%= msg.getProperty("cust.viewInvoice") %></a>
                    </div>
                </div>
                <% } } %>
            </div>
        </div>

        <!-- NEXT SERVICE SECTION -->
        <div id="next-service-section" class="dashboard-section" style="display:none;">
            <div class="content-card">
                <div class="card-title"><i class="fas fa-calendar-alt"></i><h3><%= msg.getProperty("cust.nextServiceDate") %></h3></div>
                <div class="text-center p-5"><i class="fas fa-calendar-alt fa-3x text-muted mb-3"></i><p><%= msg.getProperty("cust.noServiceData") %></p></div>
            </div>
        </div>

        <!-- PAYMENT STATUS SECTION -->
        <div id="payment-section" class="dashboard-section" style="display:none;">
            <div class="content-card">
                <div class="card-title"><i class="fas fa-credit-card"></i><h3><%= msg.getProperty("cust.paymentStatus") %></h3></div>
                <div style="display:flex;gap:10px;margin-bottom:20px;flex-wrap:wrap;">
                    <button onclick="filterPayStatus('all',this)" class="pay-status-tab active-tab">📋 <%= msg.getProperty("cust.all") %> (<%= totalBills %>)</button>
                    <button onclick="filterPayStatus('pending',this)" class="pay-status-tab">⏳ <%= msg.getProperty("cust.pending") %> (<%= pendingBills %>)</button>
                    <button onclick="filterPayStatus('paid',this)" class="pay-status-tab">✅ <%= msg.getProperty("cust.paid") %> (<%= paidBills %>)</button>
                </div>
                <div id="payCardsContainer">
                    <% if(bills!=null&&!bills.isEmpty()){ for(Bill pb:bills){ boolean isPaid="PAID".equalsIgnoreCase(pb.getStatus()); %>
                    <div class="pay-card" data-pstatus="<%= isPaid?"paid":"pending" %>">
                        <div><strong><%= pb.getBillNo() %></strong><br><small><%= pb.getShopName() %> | <%= pb.getServiceDate() %></small></div>
                        <div>₹<%= pb.getAmount() %> <span class="<%= isPaid?"status-paid":"status-pending" %>"><%= isPaid?msg.getProperty("cust.paid"):msg.getProperty("cust.pendingStatus") %></span> <a href="ViewInvoiceServlet?id=<%= pb.getId() %>" class="btn-view-invoice"><i class="fas fa-eye"></i> <%= msg.getProperty("cust.view") %></a></div>
                    </div>
                    <%}}else{ %>
                    <div class="text-center p-5"><%= msg.getProperty("cust.noPayments") %></div>
                    <%}%>
                </div>
            </div>
        </div>

        <!-- REMINDERS SECTION -->
        <div id="reminders-section" class="dashboard-section" style="display:none;">
            <div class="content-card">
                <div class="card-title"><i class="fas fa-bell"></i><h3><%= msg.getProperty("cust.reminders") %></h3></div>
                <div class="text-center p-5"><i class="fas fa-bell-slash fa-3x text-muted mb-3"></i><p><%= msg.getProperty("cust.noReminders") %></p></div>
            </div>
        </div>

        <div class="dashboard-footer"><p><i class="fas fa-lock me-1"></i> <%= msg.getProperty("cust.privateMsg") %></p></div>
    </div>
</div>

<% if(showReminder){ %>
<div class="reminder-overlay" id="reminderOverlay">
    <div class="reminder-card">
        <div class="reminder-header" style="background:linear-gradient(45deg,#ff6b6b,#4ecdc4);color:white;padding:20px;">
            <h4><i class="fas fa-bell"></i> <%= msg.getProperty("cust.paymentReminder") %></h4>
        </div>
        <div style="padding:20px;">
            <p><%= msg.getProperty("cust.pendingBillMsg") %></p>
            <a href="ViewInvoiceServlet?id=<%= reminderPaymentId %>" class="btn-view-invoice" style="display:block;text-align:center;margin-top:15px;"><%= msg.getProperty("cust.viewFullInvoice") %></a>
            <button onclick="document.getElementById('reminderOverlay').style.display='none'" style="width:100%;margin-top:10px;padding:10px;border-radius:50px;border:1px solid #e0e0e0;background:white;cursor:pointer;"><%= msg.getProperty("cust.closeViewBills") %></button>
        </div>
    </div>
</div>
<% } %>

<script>
// Sidebar Toggle
function toggleSidebar() {
    document.getElementById('sidebar').classList.toggle('open');
    document.getElementById('sidebarOverlay').classList.toggle('active');
}
function closeSidebar() {
    document.getElementById('sidebar').classList.remove('open');
    document.getElementById('sidebarOverlay').classList.remove('active');
}

// Section Switching
function showSection(sectionId, event) {
    document.querySelectorAll('.dashboard-section').forEach(s => s.style.display = 'none');
    document.getElementById(sectionId + '-section').style.display = 'block';
    document.querySelectorAll('.menu-item').forEach(m => m.classList.remove('active'));
    if(event && event.target) {
        let menuItem = event.target.closest('.menu-item');
        if(menuItem) menuItem.classList.add('active');
    }
    if(window.innerWidth <= 768) closeSidebar();
}

// Filter Bills
function filterBills() {
    let search = document.getElementById('billSearchInput').value.toLowerCase();
    let status = document.getElementById('billStatusFilter').value;
    let rows = document.querySelectorAll('.bill-row');
    rows.forEach(row => {
        let billno = row.getAttribute('data-billno') || '';
        let rowStatus = row.getAttribute('data-status') || '';
        let matchSearch = !search || billno.includes(search);
        let matchStatus = !status || rowStatus === status;
        row.style.display = (matchSearch && matchStatus) ? '' : 'none';
    });
}

// Filter Payment Status
function filterPayStatus(status, btn) {
    let cards = document.querySelectorAll('.pay-card');
    cards.forEach(card => {
        let cardStatus = card.getAttribute('data-pstatus');
        card.style.display = (status === 'all' || cardStatus === status) ? '' : 'none';
    });
    document.querySelectorAll('.pay-status-tab').forEach(t => t.classList.remove('active-tab'));
    if(btn) btn.classList.add('active-tab');
}

// Toggle History
function toggleHist(id) {
    let el = document.getElementById(id);
    if(el) el.classList.toggle('open');
}

// Close reminder on click outside
document.addEventListener('click', function(e) {
    let overlay = document.getElementById('reminderOverlay');
    if(overlay && e.target === overlay) overlay.style.display = 'none';
});

// Initial active section
document.querySelectorAll('.dashboard-section').forEach(s => s.style.display = 'none');
document.getElementById('dashboard-section').style.display = 'block';
</script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>