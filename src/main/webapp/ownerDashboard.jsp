 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.bike.util.DBConnection, com.bike.util.LanguageHelper" %>
<%
    java.util.Properties msg = LanguageHelper.getMessages(session);
    Integer ownerId = (Integer) session.getAttribute("userID");
    if(ownerId == null) ownerId = (Integer) session.getAttribute("owner_id");
    if(ownerId == null) { response.sendRedirect("login.jsp"); return; }

    String profilePhoto = null, profileName = null, profileEmail = null, shopName = null;
    boolean profileExists = false;
    try (Connection con = DBConnection.getConnection()) {
        PreparedStatement ps = con.prepareStatement("SELECT owner_name, email, user_photo, shop_name FROM shop_profiles WHERE owner_id = ? LIMIT 1");
        ps.setInt(1, ownerId); ResultSet rs = ps.executeQuery();
        if(rs.next()) { profileExists=true; profileName=rs.getString("owner_name"); profileEmail=rs.getString("email"); profilePhoto=rs.getString("user_photo"); shopName=rs.getString("shop_name"); }
    } catch(Exception e) { e.printStackTrace(); }
    if(!profileExists) { response.sendRedirect("profile.jsp?setup=true"); return; }

    java.util.List<java.util.Map<String,String>> ownerAlerts = new java.util.ArrayList<>();
    try (Connection con = DBConnection.getConnection()) {
        PreparedStatement aPs = con.prepareStatement(
            "SELECT rm.id, rm.payment_id, rm.message, rm.sent_at, rm.is_read, " +
            "p.name, p.phone, p.bike_no, p.amount " +
            "FROM reminder_messages rm LEFT JOIN payments p ON p.id = rm.payment_id " +
            "WHERE rm.owner_id = ? AND rm.reminder_day = 7 ORDER BY rm.sent_at DESC LIMIT 10");
        aPs.setInt(1, ownerId); ResultSet aRs = aPs.executeQuery();
        while(aRs.next()) {
            java.util.Map<String,String> a = new java.util.LinkedHashMap<>();
            a.put("id",        String.valueOf(aRs.getInt("id")));
            a.put("paymentId", String.valueOf(aRs.getInt("payment_id")));
            a.put("message",   aRs.getString("message") != null ? aRs.getString("message").replace("OWNER ALERT: ","") : "");
            a.put("sentAt",    aRs.getString("sent_at") != null ? aRs.getString("sent_at").substring(0,10) : "-");
            a.put("isRead",    String.valueOf(aRs.getInt("is_read")));
            a.put("name",      aRs.getString("name")   != null ? aRs.getString("name")   : "");
            a.put("bikeNo",    aRs.getString("bike_no")!= null ? aRs.getString("bike_no"): "");
            a.put("amount",    String.valueOf(aRs.getDouble("amount")));
            ownerAlerts.add(a);
        }
        PreparedStatement mPs = con.prepareStatement("UPDATE reminder_messages SET is_read=1 WHERE owner_id=? AND reminder_day=7");
        mPs.setInt(1, ownerId); mPs.executeUpdate();
    } catch(Exception e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>BikeCare | Owner Dashboard</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }
        body { background:#f0f2f5; color:#333; min-height:100vh; }

        /* ── Navbar ── */
        .navbar { background:rgba(255,255,255,0.98); padding:0.8rem 4%; position:fixed; width:100%; top:0; z-index:1000; display:flex; justify-content:space-between; align-items:center; border-bottom:1px solid #e0e0e0; backdrop-filter:blur(10px); }
        .navbar-brand { display:flex; align-items:center; gap:8px; font-size:1.5rem; font-weight:700; background:linear-gradient(45deg,#ff6b6b,#4ecdc4); -webkit-background-clip:text; -webkit-text-fill-color:transparent; text-decoration:none; }
        .user-info { display:flex; align-items:center; gap:12px; }
        .user-info span { color:#4ecdc4; font-weight:600; font-size:0.85rem; }
        .logout-btn { padding:6px 14px; border:1px solid #ff6b6b; color:#ff6b6b; border-radius:5px; text-decoration:none; font-size:0.82rem; transition:0.3s; }
        .logout-btn:hover { background:#ff6b6b; color:white; }
        .lang-btn { padding:4px 10px; border-radius:15px; cursor:pointer; font-family:'Poppins',sans-serif; font-weight:600; font-size:0.75rem; transition:0.3s; }
        .lang-btn-en { border:1px solid #4ecdc4; color:#4ecdc4; background:white; }
        .lang-btn-ta { border:1px solid #ff6b6b; color:#ff6b6b; background:white; }

        /* ── Sidebar (Desktop) ── */
        .sidebar { width:75px; background:#ffffff; height:calc(100vh - 60px); position:fixed; left:0; top:60px; transition:0.3s; overflow:hidden; z-index:100; display:flex; flex-direction:column; border-right:1px solid #e0e0e0; box-shadow:2px 0 8px rgba(0,0,0,0.05); }
        .sidebar:hover { width:240px; }
        .sidebar-profile { display:flex; flex-direction:column; align-items:center; text-align:center; padding:16px 12px 14px; border-bottom:1px solid #edf2f7; margin-bottom:20px; margin-top:20px; min-height:120px; overflow:hidden; white-space:nowrap; }
        .sidebar-avatar { width:48px; height:48px; border-radius:50%; object-fit:cover; border:2px solid #4ecdc4; flex-shrink:0; }
        .sidebar-avatar-placeholder { width:48px; height:48px; border-radius:50%; background:linear-gradient(45deg,#ff6b6b,#4ecdc4); display:flex; align-items:center; justify-content:center; font-size:1rem; font-weight:700; color:white; flex-shrink:0; }
        .sidebar-profile-info { margin-top:10px; }
        .sidebar-profile-name { font-size:0.85rem; font-weight:600; color:#1e293b; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:160px; }
        .sidebar-profile-email { font-size:0.65rem; color:#888; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:140px; }
        .sidebar a { text-decoration:none; color:#555 !important; padding:12px 22px; display:flex; align-items:center; width:100%; white-space:nowrap; transition:0.3s; }
        .sidebar a i { color:#4ecdc4; min-width:30px; font-size:17px; }
        .sidebar a span { opacity:0; margin-left:12px; font-weight:500; font-size:0.85rem; transition:0.3s; }
        .sidebar:hover a span { opacity:1; }
        .sidebar a:hover { background:rgba(78,205,196,0.1); }
        .sidebar a:hover i { color:#ff6b6b; }

        /* ── Main Content ── */
        .main-content { margin-left:75px; padding:80px 30px 40px; min-height:100vh; }

        /* ── Stats ── */
        .stats-grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(160px,1fr)); gap:16px; margin-top:20px; }
        .stat-card { background:#ffffff; padding:20px 16px; border-radius:14px; border:1px solid #e8ecf0; transition:0.3s; position:relative; overflow:hidden; }
        .stat-card::after { content:""; position:absolute; top:0; left:0; width:100%; height:4px; background:linear-gradient(45deg,#ff6b6b,#4ecdc4); }
        .stat-card:hover { transform:translateY(-5px); box-shadow:0 8px 20px rgba(0,0,0,0.08); }
        .stat-icon { font-size:1.3rem; color:#4ecdc4; margin-bottom:12px; background:rgba(78,205,196,0.1); width:44px; height:44px; display:flex; align-items:center; justify-content:center; border-radius:10px; }
        .stat-value { font-size:1.6rem; font-weight:700; color:#1e293b; margin-bottom:4px; }
        .stat-label { font-size:0.68rem; font-weight:600; color:#64748b; text-transform:uppercase; letter-spacing:0.8px; }
        .text-gradient { background:linear-gradient(45deg,#ff6b6b,#4ecdc4); -webkit-background-clip:text; -webkit-text-fill-color:transparent; font-weight:700; }
        .card-revenue::after { background:linear-gradient(45deg,#4ecdc4,#ff6b6b); }
        .card-revenue .stat-icon { color:#ff6b6b; background:rgba(255,107,107,0.1); }
        .card-pending::after { background:linear-gradient(45deg,#ff6b6b,#ff8c8c); }
        .card-pending .stat-icon { color:#ff6b6b; background:rgba(255,107,107,0.1); }

        /* ── Alerts ── */
        .alert-section { margin-top:24px; }
        .alert-header { display:flex; align-items:center; gap:10px; margin-bottom:12px; flex-wrap:wrap; }
        @keyframes blink7{0%,100%{opacity:1;}50%{opacity:0;}}
        .blink-dot { width:10px; height:10px; background:#ff6b6b; border-radius:50%; animation:blink7 1s infinite; flex-shrink:0; }
        .alert-item { border-radius:12px; padding:14px; margin-bottom:8px; cursor:pointer; transition:0.2s; border-left:4px solid #ff6b6b; background:#ffffff; border:1px solid #e0e0e0; box-shadow:0 2px 8px rgba(0,0,0,0.04); }
        .alert-item:hover { background:rgba(255,107,107,0.06) !important; }

        /* ── Stages ── */
        .stages-section { margin-top:30px; }
        .stages-section h4 { color:#1e293b; font-weight:600; margin-bottom:4px; font-size:1rem; }
        .stages-section p { color:#aaa; font-size:0.82rem; margin-bottom:16px; }
        .service-type-grid { display:grid; grid-template-columns:repeat(4,1fr); gap:12px; margin-bottom:16px; }
        .stype-card { background:#ffffff; border:1px solid #e8ecf0; border-radius:12px; padding:16px 10px; text-align:center; cursor:pointer; transition:0.3s; }
        .stype-card:hover,.stype-card.active { border-color:#4ecdc4; background:rgba(78,205,196,0.07); }
        .stype-icon { width:48px; height:48px; border-radius:50%; display:flex; align-items:center; justify-content:center; margin:0 auto 10px; font-size:1.2rem; }
        .icon-blue{background:rgba(59,130,246,0.15);color:#60a5fa;} .icon-red{background:rgba(239,68,68,0.15);color:#f87171;} .icon-orange{background:rgba(245,158,11,0.15);color:#fbbf24;} .icon-green{background:rgba(16,185,129,0.15);color:#34d399;}
        .stype-name { font-size:0.82rem; font-weight:600; color:#1e293b; margin-bottom:3px; }
        .stype-desc { font-size:0.68rem; color:#94a3b8; }
        .stage-flow-box { background:#ffffff; border:1px solid #e8ecf0; border-radius:14px; padding:20px; margin-bottom:14px; }
        .stage-flow-box h6 { color:#64748b; font-size:0.8rem; margin-bottom:16px; display:flex; align-items:center; gap:6px; }
        .stage-flow-box h6 i { color:#4ecdc4; }
        .stage-flow-row { display:flex; align-items:center; justify-content:center; gap:6px; margin-bottom:16px; flex-wrap:wrap; }
        .stage-bubble { display:flex; flex-direction:column; align-items:center; gap:6px; min-width:60px; }
        .bubble-icon { width:52px; height:52px; border-radius:50%; display:flex; align-items:center; justify-content:center; font-size:1.3rem; border:2px solid #e0e0e0; background:#f8fafc; transition:0.3s; }
        .bubble-icon.completed{border-color:#4ecdc4;background:rgba(78,205,196,0.1);}
        .bubble-icon.active-stage{border-color:#667eea;background:rgba(102,126,234,0.15);animation:pulseBubble 2s infinite;}
        .bubble-icon.pending-stage{border-color:#ddd;background:#f0f2f5;opacity:0.6;}
        @keyframes pulseBubble{0%,100%{box-shadow:0 0 0 0 rgba(102,126,234,0.4);}50%{box-shadow:0 0 0 8px rgba(102,126,234,0);}}
        .bubble-name{font-size:0.7rem;font-weight:600;color:#64748b;text-align:center;}
        .bubble-name.active-name{color:#667eea;} .bubble-name.completed-name{color:#4ecdc4;}
        .bubble-pct{font-size:0.7rem;font-weight:700;color:#4ecdc4;}
        .stage-arrow-dark{color:#ccc;font-size:0.85rem;}
        .stage-footer{display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;}
        .current-badge{background:linear-gradient(45deg,#667eea,#764ba2);color:white;padding:5px 14px;border-radius:50px;font-size:0.75rem;font-weight:600;}
        .progress-wrap{display:flex;align-items:center;gap:8px;font-size:0.75rem;color:#aaa;}
        .progress-bar-dark{width:120px;height:5px;background:#e0e0e0;border-radius:50px;overflow:hidden;}
        .progress-fill-dark{height:100%;background:linear-gradient(45deg,#ff6b6b,#4ecdc4);border-radius:50px;transition:width 0.5s;}
        .info-row{display:grid;grid-template-columns:1fr 1fr;gap:14px;}
        .info-box{background:#ffffff;border:1px solid #e8ecf0;border-radius:12px;padding:16px;}
        .info-box h6{color:#64748b;font-size:0.8rem;margin-bottom:10px;display:flex;align-items:center;gap:6px;}
        .info-box h6 i{color:#4ecdc4;}
        .badge-completed{background:#4ecdc4;color:#000;padding:2px 8px;border-radius:4px;font-size:0.68rem;font-weight:600;}
        .badge-active{background:#667eea;color:white;padding:2px 8px;border-radius:4px;font-size:0.68rem;font-weight:600;}
        .badge-pending-sm{background:#444;color:#aaa;padding:2px 8px;border-radius:4px;font-size:0.68rem;font-weight:600;}
        .info-row-item{display:flex;align-items:center;gap:6px;margin-bottom:6px;font-size:0.78rem;color:#555;}
        .time-highlight{color:#1e293b;font-weight:600;}
        h3 { letter-spacing:-0.5px; color:#1e293b; font-size:1.3rem; }
        h3 span { background:linear-gradient(45deg,#ff6b6b,#4ecdc4); -webkit-background-clip:text; -webkit-text-fill-color:transparent; }
        .live-badge { background:rgba(78,205,196,0.1); color:#4ecdc4; border:1px solid #4ecdc4; font-size:0.75rem; }

        /* ── Bottom Nav (Mobile) ── */
        .bottom-nav { display:none; position:fixed; bottom:0; left:0; right:0; background:white; border-top:1px solid #e0e0e0; z-index:1000; padding:6px 0; box-shadow:0 -2px 10px rgba(0,0,0,0.08); }
        .bottom-nav-items { display:flex; justify-content:space-around; align-items:center; }
        .bottom-nav-item { display:flex; flex-direction:column; align-items:center; gap:3px; text-decoration:none; color:#999; padding:6px 10px; border-radius:10px; transition:0.2s; min-width:50px; }
        .bottom-nav-item i { font-size:1.1rem; }
        .bottom-nav-item span { font-size:0.58rem; font-weight:600; }
        .bottom-nav-item.active, .bottom-nav-item:hover { color:#4ecdc4; }

        /* ── RESPONSIVE ── */
        @media (max-width: 768px) {
            /* Hide desktop sidebar */
            .sidebar { display:none; }

            /* Show bottom nav */
            .bottom-nav { display:block; }

            /* Main content full width */
            .main-content { margin-left:0; padding:70px 16px 80px; }

            /* Navbar */
            .navbar { padding:0.7rem 4%; }
            .navbar-brand { font-size:1.3rem; }
            .user-info span { display:none; }
            .nav-home-link { display:none; }

            /* Stats 2 columns */
            .stats-grid { grid-template-columns:repeat(2,1fr); gap:12px; }
            .stat-value { font-size:1.3rem; }
            .stat-label { font-size:0.62rem; }
            .stat-card { padding:14px 12px; }

            /* Service type grid 2 columns */
            .service-type-grid { grid-template-columns:repeat(2,1fr); gap:10px; }
            .stype-card { padding:12px 8px; }
            .stype-name { font-size:0.75rem; }
            .stype-desc { display:none; }
            .stype-icon { width:40px; height:40px; font-size:1rem; }

            /* Stage flow wrap */
            .stage-flow-row { gap:4px; }
            .bubble-icon { width:40px; height:40px; font-size:1rem; }
            .bubble-name { font-size:0.6rem; }
            .bubble-pct { font-size:0.6rem; }
            .stage-bubble { min-width:45px; }

            /* Info row single col */
            .info-row { grid-template-columns:1fr; }

            /* Alert text wrap */
            .alert-item { padding:10px 12px; }

            /* Progress bar smaller */
            .progress-bar-dark { width:90px; }

            /* Page title */
            h3 { font-size:1.1rem; }
        }

        @media (max-width: 400px) {
            .stats-grid { grid-template-columns:repeat(2,1fr); gap:8px; }
            .service-type-grid { grid-template-columns:repeat(2,1fr); }
            .main-content { padding:70px 12px 80px; }
        }
    </style>
</head>
<body>

<!-- Navbar -->
<nav class="navbar">
    <a class="navbar-brand" href="index.jsp"><i class="fas fa-motorcycle me-1"></i>BikeCare</a>
    <div style="display:flex;align-items:center;gap:10px;">
        <a href="index.jsp" class="nav-home-link" style="color:#333;text-decoration:none;padding:6px 12px;font-weight:500;font-size:0.85rem;"><%= msg.getProperty("nav.home") %></a>
        <div style="display:flex;gap:4px;">
            <form action="setLanguage" method="post" style="display:inline;margin:0;">
                <input type="hidden" name="lang" value="en">
                <input type="hidden" name="redirect" value="ownerDashboard">
                <button type="submit" class="lang-btn lang-btn-en">EN</button>
            </form>
            <form action="setLanguage" method="post" style="display:inline;margin:0;">
                <input type="hidden" name="lang" value="ta">
                <input type="hidden" name="redirect" value="ownerDashboard">
                <button type="submit" class="lang-btn lang-btn-ta">த</button>
            </form>
        </div>
        <div class="user-info">
            <span><i class="fas fa-user-circle me-1"></i>${sessionScope.username} (<%= msg.getProperty("owner.role") %>)</span>
            <a href="LogoutServlet" class="logout-btn"><i class="fas fa-sign-out-alt me-1"></i><%= msg.getProperty("nav.logout") %></a>
        </div>
    </div>
</nav>

<!-- Desktop Sidebar -->
<div class="sidebar">
    <div class="sidebar-profile">
        <% if(profilePhoto != null && !profilePhoto.isEmpty()) { %>
            <img src="<%= profilePhoto %>" alt="Profile" class="sidebar-avatar">
        <% } else { String initial=(profileName!=null&&!profileName.isEmpty())?String.valueOf(profileName.charAt(0)).toUpperCase():"O"; %>
            <div class="sidebar-avatar-placeholder"><%= initial %></div>
        <% } %>
        <div class="sidebar-profile-info">
            <div class="sidebar-profile-name"><%= profileName != null ? profileName : "Owner" %></div>
            <div class="sidebar-profile-email"><%= profileEmail != null ? profileEmail : "" %></div>
        </div>
    </div>
    <a href="ownerDashboard"><i class="fas fa-th-large"></i><span><%= msg.getProperty("sidebar.dashboard") %></span></a>
    <a href="profile.jsp"><i class="fas fa-user-cog"></i><span><%= msg.getProperty("sidebar.shopProfile") %></span></a>
    <a href="addcustomer.jsp"><i class="fas fa-user-plus"></i><span><%= msg.getProperty("sidebar.addCustomer") %></span></a>
    <a href="bikeStatus"><i class="fas fa-tools"></i><span><%= msg.getProperty("sidebar.serviceStatus") %></span></a>
    <a href="serviceEntry.jsp"><i class="fas fa-plus-circle"></i><span><%= msg.getProperty("sidebar.serviceEntry") %></span></a>
    <a href="viewPayments"><i class="fas fa-wallet"></i><span><%= msg.getProperty("sidebar.payments") %></span></a>
    <a href="settings"><i class="fas fa-cog"></i><span><%= msg.getProperty("sidebar.settings") %></span></a>
</div>

<!-- Main Content -->
<div class="main-content">
    <div class="container-fluid">
        <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
            <h3 class="fw-bold"><%= msg.getProperty("owner.workshopOverview") %> <span><%= msg.getProperty("owner.overview") %></span></h3>
            <span class="badge rounded-pill live-badge px-3 py-2"><%= msg.getProperty("owner.liveData") %></span>
        </div>

        <!-- STATS -->
        <div class="stats-grid">
            <div class="stat-card"><div class="stat-icon"><i class="fas fa-users"></i></div><div class="stat-label"><%= msg.getProperty("owner.totalCustomers") %></div><div class="stat-value">${totalCustomers}</div></div>
            <div class="stat-card"><div class="stat-icon"><i class="fas fa-motorcycle"></i></div><div class="stat-label"><%= msg.getProperty("owner.totalBikes") %></div><div class="stat-value">${totalBikes}</div></div>
            <div class="stat-card"><div class="stat-icon"><i class="fas fa-calendar-check"></i></div><div class="stat-label"><%= msg.getProperty("owner.servicesMonth") %></div><div class="stat-value">${servicesThisMonth}</div></div>
            <div class="stat-card"><div class="stat-icon"><i class="fas fa-clock"></i></div><div class="stat-label"><%= msg.getProperty("owner.pendingServices") %></div><div class="stat-value">${pendingServicesCount}</div></div>
            <div class="stat-card card-revenue"><div class="stat-icon"><i class="fas fa-money-bill-wave"></i></div><div class="stat-label"><%= msg.getProperty("owner.totalRevenue") %></div><div class="stat-value"><span class="text-gradient">₹ ${monthlyRevenue}</span></div></div>
            <div class="stat-card card-pending"><div class="stat-icon"><i class="fas fa-exclamation-circle"></i></div><div class="stat-label"><%= msg.getProperty("owner.pendingRevenue") %></div><div class="stat-value" style="color:#ff6b6b;">₹ ${pendingRevenue}</div></div>
        </div>

        <!-- PAYMENT ALERTS -->
        <% if(!ownerAlerts.isEmpty()) { %>
        <div class="alert-section">
            <div class="alert-header">
                <div class="blink-dot"></div>
                <h5 style="margin:0;color:#1e293b;font-weight:700;font-size:0.95rem;">
                    🚨 <%= msg.getProperty("owner.paymentAlerts") %>
                    <span style="background:#ff6b6b;color:white;padding:2px 10px;border-radius:50px;font-size:0.7rem;margin-left:6px;"><%= ownerAlerts.size() %> <%= msg.getProperty("owner.pending") %></span>
                </h5>
            </div>
            <% for(java.util.Map<String,String> al : ownerAlerts) { boolean alRead = "1".equals(al.get("isRead")); %>
            <div class="alert-item" onclick="toggleAlert('al-<%= al.get("id") %>','arr-<%= al.get("id") %>')">
                <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:6px;">
                    <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">
                        <% if(!alRead) { %><div style="width:7px;height:7px;background:#ff6b6b;border-radius:50%;flex-shrink:0;"></div><% } %>
                        <span style="background:#ff6b6b;color:white;padding:2px 8px;border-radius:50px;font-size:0.68rem;font-weight:700;">🚨 <%= msg.getProperty("owner.day7Alert") %></span>
                        <span style="font-size:0.82rem;font-weight:600;color:#1e293b;"><%= al.get("name") %> | BMS-<%= al.get("paymentId") %> | Rs.<%= al.get("amount") %></span>
                    </div>
                    <div style="display:flex;align-items:center;gap:6px;">
                        <span style="font-size:0.7rem;color:#64748b;"><%= al.get("sentAt") %></span>
                        <i class="fas fa-chevron-down" id="arr-<%= al.get("id") %>" style="color:#aaa;font-size:0.72rem;transition:0.2s;"></i>
                    </div>
                </div>
                <div id="al-<%= al.get("id") %>" style="display:none;margin-top:10px;">
                    <div style="background:#f8fafc;border-radius:8px;padding:12px;font-size:0.8rem;color:#1e293b;white-space:pre-line;line-height:1.6;border:1px solid #e0e0e0;"><%= al.get("message") %></div>
                    <div style="margin-top:8px;display:flex;gap:6px;flex-wrap:wrap;">
                        <a href="ViewInvoiceServlet?id=<%= al.get("paymentId") %>" style="background:linear-gradient(45deg,#ff6b6b,#4ecdc4);color:white;padding:6px 16px;border-radius:50px;font-size:0.75rem;font-weight:600;text-decoration:none;">📄 <%= msg.getProperty("owner.viewInvoice") %></a>
                        <a href="viewPayments" style="background:white;color:#4ecdc4;border:1px solid #4ecdc4;padding:6px 16px;border-radius:50px;font-size:0.75rem;font-weight:600;text-decoration:none;">💰 <%= msg.getProperty("owner.viewPayments") %></a>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
        <% } %>

        <!-- SERVICE STAGES -->
        <div class="stages-section">
            <h4><i class="fas fa-chart-line me-2" style="color:#4ecdc4"></i><%= msg.getProperty("owner.serviceStages") %></h4>
            <p><%= msg.getProperty("owner.selectServiceType") %></p>
            <div class="service-type-grid">
                <div class="stype-card active" onclick="selectType('wash',this)">
                    <div class="stype-icon icon-blue"><i class="fas fa-tint"></i></div>
                    <div class="stype-name"><%= msg.getProperty("owner.waterWash") %></div>
                    <div class="stype-desc"><%= msg.getProperty("owner.waterWashDesc") %></div>
                </div>
                <div class="stype-card" onclick="selectType('repair',this)">
                    <div class="stype-icon icon-red"><i class="fas fa-wrench"></i></div>
                    <div class="stype-name"><%= msg.getProperty("owner.onlyRepair") %></div>
                    <div class="stype-desc"><%= msg.getProperty("owner.onlyRepairDesc") %></div>
                </div>
                <div class="stype-card" onclick="selectType('both',this)">
                    <div class="stype-icon icon-orange"><i class="fas fa-tools"></i></div>
                    <div class="stype-name"><%= msg.getProperty("owner.repairWash") %></div>
                    <div class="stype-desc"><%= msg.getProperty("owner.repairWashDesc") %></div>
                </div>
                <div class="stype-card" onclick="selectType('general',this)">
                    <div class="stype-icon icon-green"><i class="fas fa-cog"></i></div>
                    <div class="stype-name"><%= msg.getProperty("owner.generalService") %></div>
                    <div class="stype-desc"><%= msg.getProperty("owner.generalServiceDesc") %></div>
                </div>
            </div>

            <div class="stage-flow-box">
                <h6><i class="fas fa-chart-line"></i> <%= msg.getProperty("owner.currentServiceFlow") %></h6>
                <div class="stage-flow-row" id="stageFlowRow"></div>
                <div class="stage-footer">
                    <div class="current-badge" id="currentBadge"><i class="fas fa-arrow-right me-1"></i> <%= msg.getProperty("owner.current") %>: Water Wash</div>
                    <div class="progress-wrap"><%= msg.getProperty("owner.overallProgress") %><div class="progress-bar-dark"><div class="progress-fill-dark" id="overallProgress" style="width:50%"></div></div><span id="progressPct">50%</span></div>
                </div>
            </div>

            <div class="info-row">
                <div class="info-box">
                    <h6><i class="fas fa-info-circle"></i> <%= msg.getProperty("owner.stageInfo") %></h6>
                    <div class="info-row-item"><span class="badge-completed"><%= msg.getProperty("owner.completed") %></span><span style="margin-left:6px"><%= msg.getProperty("owner.completedDesc") %></span></div>
                    <div class="info-row-item"><span class="badge-active"><%= msg.getProperty("owner.active") %></span><span style="margin-left:6px"><%= msg.getProperty("owner.activeDesc") %></span></div>
                    <div class="info-row-item"><span class="badge-pending-sm"><%= msg.getProperty("owner.pending") %></span><span style="margin-left:6px"><%= msg.getProperty("owner.pendingDesc") %></span></div>
                </div>
                <div class="info-box">
                    <h6><i class="fas fa-clock"></i> <%= msg.getProperty("owner.estimatedTime") %></h6>
                    <div class="info-row-item"><%= msg.getProperty("owner.currentStage") %>: <span class="time-highlight" id="currentTime" style="margin-left:4px">30-45 mins</span></div>
                    <div class="info-row-item"><%= msg.getProperty("owner.totalEstimated") %>: <span class="time-highlight" id="totalTime" style="margin-left:4px">2-3 hours</span></div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- ✅ Mobile Bottom Navigation -->
<nav class="bottom-nav">
    <div class="bottom-nav-items">
        <a href="ownerDashboard" class="bottom-nav-item active">
            <i class="fas fa-home"></i><span>Home</span>
        </a>
        <a href="bikeStatus" class="bottom-nav-item">
            <i class="fas fa-tools"></i><span>Status</span>
        </a>
        <a href="serviceEntry.jsp" class="bottom-nav-item">
            <i class="fas fa-plus-circle"></i><span>Entry</span>
        </a>
        <a href="viewPayments" class="bottom-nav-item">
            <i class="fas fa-wallet"></i><span>Payments</span>
        </a>
        <a href="settings" class="bottom-nav-item">
            <i class="fas fa-cog"></i><span>Settings</span>
        </a>
    </div>
</nav>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function toggleAlert(id, arrowId) {
        var body=document.getElementById(id), arrow=document.getElementById(arrowId);
        if(body.style.display==='none'||!body.style.display){
            body.style.display='block'; if(arrow)arrow.style.transform='rotate(180deg)';
        }else{ body.style.display='none'; if(arrow)arrow.style.transform='rotate(0deg)'; }
    }

    var currentLabel = '<%= msg.getProperty("owner.current") %>';

    var stageTemplates = {
        wash:   {stages:[{icon:"📋",name:"<%= msg.getProperty("stage.jobCard") %>",pct:10,status:"completed"},{icon:"💧",name:"<%= msg.getProperty("stage.waterWash") %>",pct:50,status:"active"},{icon:"🧽",name:"<%= msg.getProperty("stage.drying") %>",pct:80,status:"pending"},{icon:"✅",name:"<%= msg.getProperty("stage.ready") %>",pct:100,status:"pending"}],current:"<%= msg.getProperty("stage.waterWash") %>",progress:50,currentTime:"30-45 mins",totalTime:"2-3 hours"},
        repair: {stages:[{icon:"📋",name:"<%= msg.getProperty("stage.jobCard") %>",pct:10,status:"completed"},{icon:"🔍",name:"<%= msg.getProperty("stage.inspection") %>",pct:30,status:"active"},{icon:"⚙️",name:"<%= msg.getProperty("stage.repair") %>",pct:70,status:"pending"},{icon:"✅",name:"<%= msg.getProperty("stage.ready") %>",pct:100,status:"pending"}],current:"<%= msg.getProperty("stage.inspection") %>",progress:30,currentTime:"45-60 mins",totalTime:"3-5 hours"},
        both:   {stages:[{icon:"📋",name:"<%= msg.getProperty("stage.jobCard") %>",pct:5,status:"completed"},{icon:"⚙️",name:"<%= msg.getProperty("stage.repair") %>",pct:40,status:"active"},{icon:"🧼",name:"<%= msg.getProperty("stage.wash") %>",pct:70,status:"pending"},{icon:"🧽",name:"<%= msg.getProperty("stage.drying") %>",pct:85,status:"pending"},{icon:"✅",name:"<%= msg.getProperty("stage.ready") %>",pct:100,status:"pending"}],current:"<%= msg.getProperty("stage.repair") %>",progress:40,currentTime:"1-2 hours",totalTime:"4-6 hours"},
        general:{stages:[{icon:"📋",name:"<%= msg.getProperty("stage.jobCard") %>",pct:5,status:"completed"},{icon:"⚙️",name:"<%= msg.getProperty("stage.servicing") %>",pct:50,status:"active"},{icon:"🧼",name:"<%= msg.getProperty("stage.wash") %>",pct:75,status:"pending"},{icon:"🧽",name:"<%= msg.getProperty("stage.drying") %>",pct:85,status:"pending"},{icon:"✅",name:"<%= msg.getProperty("stage.ready") %>",pct:100,status:"pending"}],current:"<%= msg.getProperty("stage.servicing") %>",progress:50,currentTime:"1-1.5 hours",totalTime:"3-4 hours"}
    };

    function selectType(type,el){
        document.querySelectorAll('.stype-card').forEach(function(c){c.classList.remove('active');});
        el.classList.add('active'); renderFlow(type);
    }

    function renderFlow(type){
        var d=stageTemplates[type],html='';
        for(var i=0;i<d.stages.length;i++){
            var s=d.stages[i];
            var bc=s.status==='completed'?'completed':s.status==='active'?'active-stage':'pending-stage';
            var nc=s.status==='completed'?'completed-name':s.status==='active'?'active-name':'';
            html+='<div class="stage-bubble"><div class="bubble-icon '+bc+'">'+s.icon+'</div><div class="bubble-name '+nc+'">'+s.name+'</div><div class="bubble-pct">'+s.pct+'%</div></div>';
            if(i<d.stages.length-1)html+='<i class="fas fa-arrow-right stage-arrow-dark"></i>';
        }
        document.getElementById('stageFlowRow').innerHTML=html;
        document.getElementById('currentBadge').innerHTML='<i class="fas fa-arrow-right me-1"></i> '+currentLabel+': '+d.current;
        document.getElementById('overallProgress').style.width=d.progress+'%';
        document.getElementById('progressPct').textContent=d.progress+'%';
        document.getElementById('currentTime').textContent=d.currentTime;
        document.getElementById('totalTime').textContent=d.totalTime;
    }
    renderFlow('wash');
</script>
</body>
</html>
 