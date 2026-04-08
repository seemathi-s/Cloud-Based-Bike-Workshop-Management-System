 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.Map, java.util.*" %>
<%
    String role = (String) session.getAttribute("userRole");
    if (role == null || !"ADMIN".equals(role)) {
        response.sendRedirect("login.jsp?error=Access Denied");
        return;
    }
    String adminName = (String) session.getAttribute("userName");
    if(adminName == null) adminName = "Admin";

    int totalUsers     = request.getAttribute("totalUsers")     != null ? (Integer) request.getAttribute("totalUsers")     : 0;
    int totalOwners    = request.getAttribute("totalOwners")    != null ? (Integer) request.getAttribute("totalOwners")    : 0;
    int totalCustomers = request.getAttribute("totalCustomers") != null ? (Integer) request.getAttribute("totalCustomers") : 0;
    int totalBills     = request.getAttribute("totalBills")     != null ? (Integer) request.getAttribute("totalBills")     : 0;
    int unreadMessages = request.getAttribute("unreadMessages") != null ? (Integer) request.getAttribute("unreadMessages") : 0;
    double totalRevenue = request.getAttribute("totalRevenue")  != null ? (Double)  request.getAttribute("totalRevenue")  : 0.0;

    List<Map<String,String>> userList    = (List<Map<String,String>>) request.getAttribute("userList");
    List<Map<String,String>> billList    = (List<Map<String,String>>) request.getAttribute("billList");
    List<Map<String,String>> messageList = (List<Map<String,String>>) request.getAttribute("messageList");
    if (userList    == null) userList    = new ArrayList<>();
    if (billList    == null) billList    = new ArrayList<>();
    if (messageList == null) messageList = new ArrayList<>();

    int paidCount = 0, pendingCount = 0;
    for(Map<String,String> b : billList) {
        boolean ip = "Paid".equalsIgnoreCase(b.get("status"))||"PAID".equalsIgnoreCase(b.get("status"));
        if(ip) paidCount++; else pendingCount++;
    }
    int paidPct = totalBills > 0 ? (int)((double)paidCount/totalBills*100) : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=yes">
<title>Admin Dashboard - BikeCare</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
<style>
*{margin:0;padding:0;box-sizing:border-box;font-family:'Inter',sans-serif;}
body{background:#f0f4f8;overflow-x:hidden;}

/* ========== RESPONSIVE LAYOUT ========== */
.app-container{display:flex;min-height:100vh;}

/* SIDEBAR - Fixed */
.sidebar{
    width:260px;
    background:linear-gradient(180deg,#1e293b,#0f172a);
    position:fixed;
    top:0;
    left:0;
    height:100vh;
    z-index:1000;
    transition:transform 0.3s ease;
    overflow-y:auto;
    box-shadow:2px 0 10px rgba(0,0,0,0.1);
}
.sidebar-header{padding:20px;border-bottom:1px solid rgba(255,255,255,0.1);}
.sidebar-logo{display:flex;align-items:center;gap:10px;}
.sidebar-logo i{font-size:28px;color:#4ecdc4;}
.sidebar-logo span{font-size:20px;font-weight:700;color:white;}
.sidebar-logo span span{color:#4ecdc4;}
.sidebar-badge{margin-top:10px;display:inline-block;background:rgba(78,205,196,0.15);padding:4px 12px;border-radius:20px;font-size:11px;color:#4ecdc4;}
.sidebar-nav{padding:15px 0;}
.nav-item{
    width:100%;padding:12px 20px;display:flex;align-items:center;gap:12px;
    background:none;border:none;color:rgba(255,255,255,0.6);font-size:14px;
    font-weight:500;cursor:pointer;transition:all 0.2s;text-align:left;
}
.nav-item i{width:22px;font-size:16px;}
.nav-item:hover{background:rgba(255,255,255,0.05);color:white;}
.nav-item.active{background:rgba(78,205,196,0.15);color:#4ecdc4;border-left:3px solid #4ecdc4;}
.nav-footer{margin-top:auto;padding:20px;border-top:1px solid rgba(255,255,255,0.1);}
.logout-btn{color:#f87171;}
.logout-btn:hover{background:rgba(248,113,113,0.1);color:#f87171;}

/* MAIN CONTENT */
.main-content{
    margin-left:260px;
    width:calc(100% - 260px);
    min-height:100vh;
    background:#f0f4f8;
}
.topbar{
    background:white;padding:15px 25px;
    display:flex;justify-content:space-between;align-items:center;
    border-bottom:1px solid #e2e8f0;flex-wrap:wrap;gap:10px;
}
.topbar-left h1{font-size:1.2rem;font-weight:700;color:#1e293b;}
.topbar-left p{font-size:0.75rem;color:#64748b;margin-top:2px;}
.topbar-right{display:flex;align-items:center;gap:12px;flex-wrap:wrap;}
.admin-badge{background:#e6f7f5;color:#0d9488;padding:6px 14px;border-radius:20px;font-size:0.75rem;font-weight:600;}
.logout-top{background:#fff1f2;color:#be123c;padding:6px 14px;border-radius:20px;font-size:0.75rem;font-weight:600;text-decoration:none;}
.content{padding:20px 25px;}

/* STAT CARDS - Responsive Grid */
.stats-grid{
    display:grid;
    grid-template-columns:repeat(auto-fit, minmax(180px, 1fr));
    gap:15px;
    margin-bottom:25px;
}
.stat-card{
    background:white;border-radius:16px;padding:18px;
    box-shadow:0 2px 8px rgba(0,0,0,0.04);cursor:pointer;
    transition:transform 0.2s, box-shadow 0.2s;
}
.stat-card:hover{transform:translateY(-3px);box-shadow:0 8px 20px rgba(0,0,0,0.1);}
.stat-icon{width:42px;height:42px;border-radius:12px;display:flex;align-items:center;justify-content:center;margin-bottom:12px;}
.stat-label{font-size:0.7rem;font-weight:700;color:#64748b;text-transform:uppercase;letter-spacing:0.5px;}
.stat-value{font-size:1.8rem;font-weight:800;color:#1e293b;line-height:1.2;}
.stat-sub{font-size:0.7rem;color:#94a3b8;margin-top:5px;}

/* Dashboard Grids */
.dashboard-grid-2{
    display:grid;
    grid-template-columns:repeat(auto-fit, minmax(400px, 1fr));
    gap:20px;
    margin-bottom:20px;
}
.dashboard-grid-3{
    display:grid;
    grid-template-columns:repeat(auto-fit, minmax(300px, 1fr));
    gap:20px;
    margin-bottom:20px;
}
.card{
    background:white;border-radius:20px;padding:20px;
    border:1px solid #e2e8f0;box-shadow:0 2px 8px rgba(0,0,0,0.04);
}
.card-header{
    display:flex;justify-content:space-between;align-items:center;
    margin-bottom:15px;padding-bottom:12px;border-bottom:1px solid #f1f5f9;
    flex-wrap:wrap;gap:10px;
}
.card-title{font-size:0.9rem;font-weight:700;color:#1e293b;display:flex;align-items:center;gap:8px;}
.card-title i{color:#4ecdc4;}
.card-badge{background:#f0fdf4;color:#15803d;padding:3px 10px;border-radius:20px;font-size:0.65rem;font-weight:600;}

/* Tables - Responsive */
.table-wrapper{overflow-x:auto;}
.data-table{width:100%;border-collapse:collapse;min-width:500px;}
.data-table th{
    font-size:0.7rem;font-weight:700;color:#475569;
    text-transform:uppercase;padding:12px;border-bottom:2px solid #e2e8f0;
    text-align:left;background:#f8fafc;
}
.data-table td{padding:10px 12px;font-size:0.8rem;color:#334155;border-bottom:1px solid #f1f5f9;}
.pill{padding:3px 10px;border-radius:20px;font-size:0.7rem;font-weight:600;display:inline-block;}
.pill-paid{background:#f0fdf4;color:#15803d;border:1px solid #bbf7d0;}
.pill-pending{background:#fff1f2;color:#be123c;border:1px solid #fecdd3;}
.pill-owner{background:#eff6ff;color:#1d4ed8;border:1px solid #bfdbfe;}
.pill-customer{background:#faf5ff;color:#7c3aed;border:1px solid #e9d5ff;}

/* Timeline */
.timeline-item{display:flex;gap:12px;margin-bottom:15px;}
.timeline-dot{width:32px;height:32px;border-radius:10px;display:flex;align-items:center;justify-content:center;flex-shrink:0;}
.timeline-title{font-size:0.8rem;font-weight:600;color:#1e293b;}
.timeline-sub{font-size:0.7rem;color:#64748b;margin-top:2px;}
.timeline-date{font-size:0.65rem;color:#94a3b8;margin-top:3px;}

/* Progress */
.progress-item{margin-bottom:12px;}
.progress-row{display:flex;justify-content:space-between;margin-bottom:4px;}
.progress-row span:first-child{font-size:0.75rem;font-weight:600;color:#475569;}
.progress-row span:last-child{font-size:0.7rem;font-weight:700;color:#1e293b;}
.progress-bar-bg{height:6px;background:#f1f5f9;border-radius:4px;overflow:hidden;}
.progress-bar-fill{height:6px;border-radius:4px;}

/* Search Bar */
.search-bar{
    display:flex;gap:10px;margin-bottom:20px;flex-wrap:wrap;
    padding:15px;background:linear-gradient(135deg,#f0fdfa,#eff6ff);
    border-radius:16px;border:1px solid rgba(78,205,196,0.2);
}
.search-input{flex:1;min-width:180px;position:relative;}
.search-input i{position:absolute;left:12px;top:50%;transform:translateY(-50%);color:#4ecdc4;}
.search-input input{
    width:100%;padding:10px 12px 10px 35px;border:1px solid #e2e8f0;
    border-radius:10px;font-size:0.8rem;outline:none;
}
.search-input input:focus{border-color:#4ecdc4;}
.filter-select{padding:10px 12px;border:1px solid #e2e8f0;border-radius:10px;font-size:0.75rem;background:white;}
.clear-btn{padding:10px 15px;background:white;border:1px solid #e2e8f0;border-radius:10px;font-size:0.75rem;cursor:pointer;}
.result-count{background:linear-gradient(135deg,#4ecdc4,#6366f1);color:white;padding:5px 12px;border-radius:20px;font-size:0.7rem;display:none;}

/* Pagination */
.pagination-bar{display:flex;justify-content:space-between;align-items:center;margin-top:15px;padding-top:12px;border-top:1px solid #f1f5f9;flex-wrap:wrap;gap:10px;}
.pagination-controls{display:flex;gap:5px;flex-wrap:wrap;}
.page-btn{padding:6px 12px;border:1px solid #e2e8f0;background:white;border-radius:8px;font-size:0.7rem;cursor:pointer;}
.page-btn.active{background:linear-gradient(135deg,#4ecdc4,#6366f1);color:white;border-color:transparent;}
.page-btn:disabled{opacity:0.4;cursor:not-allowed;}

/* Message Cards */
.message-card{
    border-radius:16px;padding:16px;margin-bottom:12px;
    border-left:4px solid #4ecdc4;background:white;box-shadow:0 2px 8px rgba(0,0,0,0.04);
}
.message-card.unread{border-left-color:#f43f5e;background:#fffbfb;}
.reply-btn{background:linear-gradient(135deg,#ff6b6b,#4ecdc4);color:white;padding:6px 14px;border-radius:20px;font-size:0.7rem;text-decoration:none;display:inline-flex;align-items:center;gap:5px;}
.whatsapp-btn{background:#f0fdf4;color:#15803d;border:1px solid #bbf7d0;padding:6px 14px;border-radius:20px;font-size:0.7rem;text-decoration:none;display:inline-flex;align-items:center;gap:5px;}

/* Mobile Menu Toggle */
.menu-toggle{
    display:none;position:fixed;top:15px;left:15px;z-index:1100;
    background:#4ecdc4;border:none;border-radius:50%;width:45px;height:45px;
    color:white;font-size:1.2rem;cursor:pointer;box-shadow:0 2px 10px rgba(0,0,0,0.2);
}

/* Responsive Breakpoints */
@media (max-width: 992px){
    .stats-grid{grid-template-columns:repeat(auto-fit, minmax(200px, 1fr));}
    .dashboard-grid-2{grid-template-columns:1fr;}
    .dashboard-grid-3{grid-template-columns:repeat(auto-fit, minmax(280px, 1fr));}
}
@media (max-width: 768px){
    .menu-toggle{display:flex;align-items:center;justify-content:center;}
    .sidebar{transform:translateX(-100%);}
    .sidebar.open{transform:translateX(0);}
    .main-content{margin-left:0;width:100%;}
    .topbar{padding:12px 15px;}
    .content{padding:15px;}
    .stats-grid{grid-template-columns:repeat(2,1fr);gap:10px;}
    .stat-card{padding:12px;}
    .stat-value{font-size:1.3rem;}
    .dashboard-grid-2,.dashboard-grid-3{grid-template-columns:1fr;}
}
@media (max-width: 576px){
    .stats-grid{grid-template-columns:1fr;}
    .topbar-left h1{font-size:1rem;}
    .topbar-right .admin-badge,.logout-top{font-size:0.65rem;padding:4px 10px;}
    .card{padding:15px;}
    .search-bar{flex-direction:column;}
    .search-input{width:100%;}
    .filter-select{width:100%;}
    .clear-btn{width:100%;justify-content:center;}
}
</style>
</head>
<body>

<!-- Mobile Menu Toggle -->
<button class="menu-toggle" onclick="toggleSidebar()">
    <i class="fas fa-bars"></i>
</button>

<div class="app-container">
    <!-- SIDEBAR -->
    <div class="sidebar" id="sidebar">
        <div class="sidebar-header">
            <div class="sidebar-logo">
                <i class="fas fa-motorcycle"></i>
                <span>Bike<span>Care</span></span>
            </div>
            <div class="sidebar-badge"><i class="fas fa-shield-alt"></i> ADMIN PANEL</div>
        </div>
        <div class="sidebar-nav">
            <button class="nav-item active" onclick="showSection('dashboard',this)">
                <i class="fas fa-tachometer-alt"></i> Dashboard
            </button>
            <button class="nav-item" onclick="showSection('users',this)">
                <i class="fas fa-users"></i> All Users
            </button>
            <button class="nav-item" onclick="showSection('owners',this)">
                <i class="fas fa-store"></i> Shop Owners
            </button>
            <button class="nav-item" onclick="showSection('customers',this)">
                <i class="fas fa-user-circle"></i> Customers
            </button>
            <button class="nav-item" onclick="showSection('bills',this)">
                <i class="fas fa-file-invoice-dollar"></i> All Bills
            </button>
            <button class="nav-item" onclick="showSection('messages',this)">
                <i class="fas fa-envelope"></i> Messages
                <% if(unreadMessages>0){ %><span style="margin-left:auto;background:#f43f5e;color:white;padding:2px 8px;border-radius:10px;font-size:10px;"><%= unreadMessages %></span><% } %>
            </button>
        </div>
        <div class="nav-footer">
            <a href="LogoutServlet" class="nav-item logout-btn" style="text-decoration:none;">
                <i class="fas fa-sign-out-alt"></i> Logout
            </a>
        </div>
    </div>

    <!-- MAIN CONTENT -->
    <div class="main-content" id="mainContent">
        <div class="topbar">
            <div class="topbar-left">
                <h1>Good day, <%= adminName %>! 👋</h1>
                <p><i class="fas fa-calendar-day"></i> <%= new java.text.SimpleDateFormat("EEEE, MMMM dd yyyy").format(new java.util.Date()) %></p>
            </div>
            <div class="topbar-right">
                <span class="admin-badge"><i class="fas fa-shield-alt"></i> ADMIN</span>
                <a href="LogoutServlet" class="logout-top"><i class="fas fa-sign-out-alt"></i> Logout</a>
            </div>
        </div>

        <div class="content">
            <!-- ========== DASHBOARD SECTION ========== -->
            <div id="dashboard-section" class="section active">
                <!-- Stats Cards -->
                <div class="stats-grid">
                    <div class="stat-card" onclick="showSection('users',document.querySelectorAll('.nav-item')[1])">
                        <div class="stat-icon" style="background:#e0f2fe;"><i class="fas fa-users" style="color:#0284c7;"></i></div>
                        <div class="stat-label">Total Users</div>
                        <div class="stat-value"><%= totalUsers %></div>
                        <div class="stat-sub">All registered</div>
                    </div>
                    <div class="stat-card" onclick="showSection('owners',document.querySelectorAll('.nav-item')[2])">
                        <div class="stat-icon" style="background:#d1fae5;"><i class="fas fa-store" style="color:#059669;"></i></div>
                        <div class="stat-label">Shop Owners</div>
                        <div class="stat-value"><%= totalOwners %></div>
                        <div class="stat-sub">Active workshops</div>
                    </div>
                    <div class="stat-card" onclick="showSection('customers',document.querySelectorAll('.nav-item')[3])">
                        <div class="stat-icon" style="background:#fae8ff;"><i class="fas fa-user-circle" style="color:#9333ea;"></i></div>
                        <div class="stat-label">Customers</div>
                        <div class="stat-value"><%= totalCustomers %></div>
                        <div class="stat-sub">Registered users</div>
                    </div>
                    <div class="stat-card" onclick="showSection('bills',document.querySelectorAll('.nav-item')[4])">
                        <div class="stat-icon" style="background:#fed7aa;"><i class="fas fa-file-invoice" style="color:#ea580c;"></i></div>
                        <div class="stat-label">Total Bills</div>
                        <div class="stat-value"><%= totalBills %></div>
                        <div class="stat-sub"><%= paidCount %> paid · <%= pendingCount %> pending</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon" style="background:#dcfce7;"><i class="fas fa-rupee-sign" style="color:#16a34a;"></i></div>
                        <div class="stat-label">Revenue</div>
                        <div class="stat-value" style="font-size:1.2rem;">₹<%= String.format("%,.0f",totalRevenue) %></div>
                        <div class="stat-sub">Collected</div>
                    </div>
                    <div class="stat-card" onclick="showSection('messages',document.querySelectorAll('.nav-item')[5])">
                        <div class="stat-icon" style="background:#ffe4e6;"><i class="fas fa-envelope" style="color:#e11d48;"></i></div>
                        <div class="stat-label">Unread Msgs</div>
                        <div class="stat-value"><%= unreadMessages %></div>
                        <div class="stat-sub">Need response</div>
                    </div>
                </div>

                <!-- Chart + Recent Activity -->
                <div class="dashboard-grid-2">
                    <div class="card">
                        <div class="card-header">
                            <div class="card-title"><i class="fas fa-chart-line"></i> Revenue & Bills Overview</div>
                            <span class="card-badge">Live Data</span>
                        </div>
                        <canvas id="revenueChart" style="width:100%;height:200px;"></canvas>
                    </div>
                    <div class="card">
                        <div class="card-header">
                            <div class="card-title"><i class="fas fa-clock"></i> Recent Activity</div>
                            <span style="font-size:0.65rem;color:#94a3b8;">Latest</span>
                        </div>
                        <div>
                            <% int actCount=0; for(Map<String,String> u : userList){ if(actCount>=3) break; actCount++; %>
                            <div class="timeline-item">
                                <div class="timeline-dot" style="background:#e0f2fe;"><i class="fas fa-user-plus" style="color:#0284c7;font-size:12px;"></i></div>
                                <div>
                                    <div class="timeline-title"><%= u.get("username") %> joined</div>
                                    <div class="timeline-sub"><span class="pill pill-owner" style="font-size:0.6rem;"><%= u.get("role") %></span></div>
                                    <div class="timeline-date"><%= u.get("createdAt") %></div>
                                </div>
                            </div>
                            <% } %>
                            <% int billCount=0; for(Map<String,String> b : billList){ if(billCount>=2) break; billCount++; boolean isPaid="Paid".equalsIgnoreCase(b.get("status")); %>
                            <div class="timeline-item">
                                <div class="timeline-dot" style="background:<%=isPaid?"#dcfce7":"#ffe4e6"%>;"><i class="fas fa-file-invoice" style="color:<%=isPaid?"#16a34a":"#e11d48"%>;font-size:12px;"></i></div>
                                <div>
                                    <div class="timeline-title">BMS-<%= b.get("id") %> — ₹<%= b.get("amount") %></div>
                                    <div class="timeline-sub"><span class="pill <%=isPaid?"pill-paid":"pill-pending"%>"><%= b.get("status") %></span></div>
                                    <div class="timeline-date"><%= b.get("date") %></div>
                                </div>
                            </div>
                            <% } %>
                        </div>
                    </div>
                </div>

                <!-- User Breakdown + Payment Status + Messages -->
                <div class="dashboard-grid-3">
                    <div class="card">
                        <div class="card-header"><div class="card-title"><i class="fas fa-chart-pie"></i> User Breakdown</div></div>
                        <div class="progress-item">
                            <div class="progress-row"><span>Shop Owners</span><span><%= totalOwners %> (<%= totalUsers>0?(int)((double)totalOwners/totalUsers*100):0 %>%)</span></div>
                            <div class="progress-bar-bg"><div class="progress-bar-fill" style="width:<%= totalUsers>0?(int)((double)totalOwners/totalUsers*100):0 %>%;background:#0d9488;"></div></div>
                        </div>
                        <div class="progress-item">
                            <div class="progress-row"><span>Customers</span><span><%= totalCustomers %> (<%= totalUsers>0?(int)((double)totalCustomers/totalUsers*100):0 %>%)</span></div>
                            <div class="progress-bar-bg"><div class="progress-bar-fill" style="width:<%= totalUsers>0?(int)((double)totalCustomers/totalUsers*100):0 %>%;background:#7c3aed;"></div></div>
                        </div>
                        <div style="margin-top:15px;">
                            <div class="progress-item">
                                <div class="progress-row"><span>Bills Paid</span><span><%= paidCount %> (<%= paidPct %>%)</span></div>
                                <div class="progress-bar-bg"><div class="progress-bar-fill" style="width:<%= paidPct %>%;background:#22c55e;"></div></div>
                            </div>
                            <div class="progress-item">
                                <div class="progress-row"><span>Bills Pending</span><span><%= pendingCount %></span></div>
                                <div class="progress-bar-bg"><div class="progress-bar-fill" style="width:<%= totalBills>0?(int)((double)pendingCount/totalBills*100):0 %>%;background:#f43f5e;"></div></div>
                            </div>
                        </div>
                    </div>
                    <div class="card">
                        <div class="card-header"><div class="card-title"><i class="fas fa-chart-donut"></i> Payment Status</div></div>
                        <canvas id="donutChart" style="width:100%;height:140px;"></canvas>
                        <div style="display:flex;justify-content:center;gap:20px;margin-top:10px;">
                            <div style="display:flex;align-items:center;gap:6px;"><span style="width:10px;height:10px;border-radius:50%;background:#22c55e;"></span><span style="font-size:0.7rem;">Paid (<%= paidCount %>)</span></div>
                            <div style="display:flex;align-items:center;gap:6px;"><span style="width:10px;height:10px;border-radius:50%;background:#f43f5e;"></span><span style="font-size:0.7rem;">Pending (<%= pendingCount %>)</span></div>
                        </div>
                    </div>
                    <div class="card">
                        <div class="card-header">
                            <div class="card-title"><i class="fas fa-envelope"></i> Latest Messages</div>
                            <% if(unreadMessages>0){ %><span style="background:#f43f5e;color:white;padding:2px 8px;border-radius:20px;font-size:0.6rem;"><%= unreadMessages %> new</span><% } %>
                        </div>
                        <% if(messageList.isEmpty()){ %>
                        <div style="text-align:center;padding:20px;color:#94a3b8;">No messages yet</div>
                        <% } else { int msgCount=0; for(Map<String,String> m : messageList){ if(msgCount>=3) break; msgCount++; boolean isUnread="0".equals(m.get("isRead")); %>
                        <div style="display:flex;gap:12px;padding:10px 0;border-bottom:1px solid #f8fafc;">
                            <div style="width:35px;height:35px;border-radius:10px;background:<%=isUnread?"#f43f5e":"#4ecdc4"%>;display:flex;align-items:center;justify-content:center;color:white;font-weight:700;"><%= m.get("name").substring(0,1).toUpperCase() %></div>
                            <div style="flex:1;">
                                <div style="font-size:0.75rem;font-weight:700;"><%= m.get("name") %> <% if(isUnread){ %><span style="background:#f43f5e;color:white;padding:2px 6px;border-radius:10px;font-size:0.55rem;">NEW</span><% } %></div>
                                <div style="font-size:0.7rem;color:#64748b;"><%= m.get("subject").length()>25?m.get("subject").substring(0,25)+"...":m.get("subject") %></div>
                                <div style="font-size:0.6rem;color:#94a3b8;"><%= m.get("createdAt") %></div>
                            </div>
                        </div>
                        <% } } %>
                        <button onclick="showSection('messages',document.querySelectorAll('.nav-item')[5])" style="margin-top:12px;width:100%;background:linear-gradient(135deg,#4ecdc4,#6366f1);color:white;border:none;padding:8px;border-radius:12px;font-size:0.7rem;font-weight:600;cursor:pointer;">View All Messages →</button>
                    </div>
                </div>

                <!-- Recent Bills Table -->
                <div class="card">
                    <div class="card-header">
                        <div class="card-title"><i class="fas fa-file-invoice-dollar"></i> Recent Bills</div>
                        <button onclick="showSection('bills',document.querySelectorAll('.nav-item')[4])" style="background:#f8fafc;border:1px solid #e2e8f0;padding:5px 12px;border-radius:10px;font-size:0.7rem;">View All →</button>
                    </div>
                    <div class="table-wrapper">
                        <table class="data-table">
                            <thead><tr><th>Bill No</th><th>Customer</th><th>Shop</th><th>Amount</th><th>Status</th><th>Date</th></tr></thead>
                            <tbody>
                            <% for(Map<String,String> b : billList.subList(0, Math.min(6, billList.size()))){ boolean isPaid="Paid".equalsIgnoreCase(b.get("status")); %>
                            <tr>
                                <td><strong style="color:#4ecdc4;">BMS-<%= b.get("id") %></strong></td>
                                <td><%= b.get("customer") %></td>
                                <td><%= b.get("shop") %></td>
                                <td>₹<%= b.get("amount") %></td>
                                <td><span class="pill <%=isPaid?"pill-paid":"pill-pending"%>"><%= b.get("status") %></span></td>
                                <td style="font-size:0.7rem;"><%= b.get("date") %></td>
                            </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- ========== USERS SECTION ========== -->
            <div id="users-section" class="section" style="display:none;">
                <div class="card">
                    <div class="card-header"><div class="card-title"><i class="fas fa-users"></i> All Users (<%= userList.size() %>)</div></div>
                    <div class="table-wrapper">
                        <table class="data-table">
                            <thead><tr><th>ID</th><th>Username</th><th>Email</th><th>Phone</th><th>Role</th><th>Shop</th><th>Status</th><th>Joined</th></tr></thead>
                            <tbody>
                            <% for(Map<String,String> u : userList){ boolean isOwner="SHOP OWNER".equalsIgnoreCase(u.get("role")); %>
                            <tr>
                                <td><%= u.get("id") %></td>
                                <td><strong><%= u.get("username") %></strong></td>
                                <td><%= u.get("email") %></td>
                                <td><%= u.get("phone") %></td>
                                <td><span class="pill <%=isOwner?"pill-owner":"pill-customer"%>"><%= u.get("role") %></span></td>
                                <td><%= u.get("shopName") %></td>
                                <td><span class="pill pill-paid">Active</span></td>
                                <td style="font-size:0.7rem;"><%= u.get("createdAt") %></td>
                            </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- ========== OWNERS SECTION ========== -->
            <div id="owners-section" class="section" style="display:none;">
                <div class="card">
                    <div class="card-header"><div class="card-title"><i class="fas fa-store"></i> Shop Owners (<%= totalOwners %>)</div></div>
                    <div class="table-wrapper">
                        <table class="data-table">
                            <thead><tr><th>ID</th><th>Username</th><th>Email</th><th>Phone</th><th>Shop Name</th><th>Joined</th></tr></thead>
                            <tbody>
                            <% for(Map<String,String> u : userList){ if(!"SHOP OWNER".equalsIgnoreCase(u.get("role"))) continue; %>
                            <tr>
                                <td><%= u.get("id") %></td>
                                <td><strong><%= u.get("username") %></strong></td>
                                <td><%= u.get("email") %></td>
                                <td><%= u.get("phone") %></td>
                                <td><%= u.get("shopName") %></td>
                                <td style="font-size:0.7rem;"><%= u.get("createdAt") %></td>
                            </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- ========== CUSTOMERS SECTION ========== -->
            <div id="customers-section" class="section" style="display:none;">
                <div class="card">
                    <div class="card-header"><div class="card-title"><i class="fas fa-user-circle"></i> Customers (<%= totalCustomers %>)</div></div>
                    <div class="table-wrapper">
                        <table class="data-table">
                            <thead><tr><th>ID</th><th>Username</th><th>Phone</th><th>Status</th><th>Joined</th></tr></thead>
                            <tbody>
                            <% for(Map<String,String> u : userList){ if(!"CUSTOMER".equalsIgnoreCase(u.get("role"))) continue; %>
                            <tr>
                                <td><%= u.get("id") %></td>
                                <td><strong><%= u.get("username") %></strong></td>
                                <td><%= u.get("phone") %></td>
                                <td><span class="pill pill-paid">Active</span></td>
                                <td style="font-size:0.7rem;"><%= u.get("createdAt") %></td>
                            </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- ========== BILLS SECTION ========== -->
            <div id="bills-section" class="section" style="display:none;">
                <div class="card">
                    <div class="card-header"><div class="card-title"><i class="fas fa-file-invoice-dollar"></i> All Bills (<%= billList.size() %>)</div></div>
                    <div class="table-wrapper">
                        <table class="data-table">
                            <thead><tr><th>Bill No</th><th>Customer</th><th>Shop</th><th>Amount</th><th>Status</th><th>Date</th></tr></thead>
                            <tbody>
                            <% for(Map<String,String> b : billList){ boolean isPaid="Paid".equalsIgnoreCase(b.get("status")); %>
                            <tr>
                                <td><strong style="color:#4ecdc4;">BMS-<%= b.get("id") %></strong></td>
                                <td><%= b.get("customer") %></td>
                                <td><%= b.get("shop") %></td>
                                <td>₹<%= b.get("amount") %></td>
                                <td><span class="pill <%=isPaid?"pill-paid":"pill-pending"%>"><%= b.get("status") %></span></td>
                                <td style="font-size:0.7rem;"><%= b.get("date") %></td>
                            </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- ========== MESSAGES SECTION ========== -->
            <div id="messages-section" class="section" style="display:none;">
                <div class="card">
                    <div class="card-header"><div class="card-title"><i class="fas fa-envelope"></i> Messages (<%= messageList.size() %>)</div></div>
                    <% if(messageList.isEmpty()){ %>
                    <div style="text-align:center;padding:40px;color:#94a3b8;"><i class="fas fa-envelope-open" style="font-size:2rem;margin-bottom:10px;"></i><p>No messages yet</p></div>
                    <% } else { for(Map<String,String> m : messageList){ boolean isUnread="0".equals(m.get("isRead")); %>
                    <div class="message-card <%= isUnread?"unread":"" %>">
                        <div style="display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:8px;margin-bottom:10px;">
                            <div><strong><%= m.get("name") %></strong> <% if(isUnread){ %><span style="background:#f43f5e;color:white;padding:2px 6px;border-radius:10px;font-size:0.6rem;">NEW</span><% } %></div>
                            <div style="font-size:0.65rem;color:#94a3b8;"><%= m.get("createdAt") %></div>
                        </div>
                        <div style="font-size:0.7rem;font-weight:600;color:#4ecdc4;margin-bottom:8px;">📌 <%= m.get("subject") %></div>
                        <div style="font-size:0.75rem;color:#475569;margin-bottom:12px;"><%= m.get("message") %></div>
                        <div style="display:flex;gap:8px;flex-wrap:wrap;">
                            <a href="mailto:<%= m.get("email") %>?subject=Re: <%= m.get("subject") %>" class="reply-btn"><i class="fas fa-reply"></i> Reply</a>
                            <a href="https://wa.me/?text=Hi%20<%= m.get("name").replace(" ","%20") %>" target="_blank" class="whatsapp-btn"><i class="fab fa-whatsapp"></i> WhatsApp</a>
                        </div>
                    </div>
                    <% } } %>
                </div>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
// Sidebar Toggle
function toggleSidebar(){
    document.getElementById('sidebar').classList.toggle('open');
}

// Close sidebar on outside click (mobile)
document.addEventListener('click', function(event){
    var sidebar = document.getElementById('sidebar');
    var toggle = document.querySelector('.menu-toggle');
    if(window.innerWidth <= 768 && sidebar.classList.contains('open')){
        if(!sidebar.contains(event.target) && !toggle.contains(event.target)){
            sidebar.classList.remove('open');
        }
    }
});

// Section Switching
function showSection(sectionId, activeBtn){
    document.querySelectorAll('.section').forEach(s => s.style.display = 'none');
    document.getElementById(sectionId + '-section').style.display = 'block';
    document.querySelectorAll('.nav-item').forEach(btn => btn.classList.remove('active'));
    if(activeBtn) activeBtn.classList.add('active');
    window.scrollTo(0,0);
    if(window.innerWidth <= 768) document.getElementById('sidebar').classList.remove('open');
    if(sectionId === 'dashboard') initCharts();
}

// Charts
let chartsInited = false;
function initCharts(){
    if(chartsInited) return;
    chartsInited = true;
    
    var ctx1 = document.getElementById('revenueChart').getContext('2d');
    new Chart(ctx1, {
        type: 'line',
        data: {
            labels: ['Oct', 'Nov', 'Dec', 'Jan', 'Feb', 'Mar'],
            datasets: [{
                label: 'Revenue (Rs.)',
                data: [1200, 2100, 1800, 3200, 2600, <%= (int)totalRevenue %>],
                borderColor: '#4ecdc4',
                backgroundColor: 'rgba(78,205,196,0.05)',
                borderWidth: 2,
                fill: true,
                tension: 0.4,
                pointBackgroundColor: '#4ecdc4'
            },{
                label: 'Bills',
                data: [3, 6, 5, 9, 7, <%= totalBills %>],
                borderColor: '#6366f1',
                backgroundColor: 'rgba(99,102,241,0.05)',
                borderWidth: 2,
                fill: true,
                tension: 0.4,
                pointBackgroundColor: '#6366f1'
            }]
        },
        options: { responsive: true, maintainAspectRatio: true }
    });
    
    var ctx2 = document.getElementById('donutChart').getContext('2d');
    new Chart(ctx2, {
        type: 'doughnut',
        data: { labels: ['Paid', 'Pending'], datasets: [{ data: [<%= paidCount %>, <%= pendingCount %>], backgroundColor: ['#22c55e', '#f43f5e'], borderWidth: 0 }] },
        options: { responsive: true, maintainAspectRatio: true, cutout: '65%', plugins: { legend: { display: false } } }
    });
}

window.addEventListener('load', function(){ initCharts(); });
</script>
</body>
</html>