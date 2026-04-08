 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.bike.util.DBConnection, com.bike.util.LanguageHelper, java.util.*" %>
<%
    java.util.Properties msg = LanguageHelper.getMessages(session);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cloud-Based Bike Workshop Management System | BikeCare</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Poppins', sans-serif; scroll-behavior: smooth; }
        body { background: #0a0a0a; color: #fff; line-height: 1.6; }

        /* NAVBAR */
        .navbar { background: rgba(0,0,0,0.95); padding: 1rem 5%; position: fixed; width: 100%; top: 0; z-index: 1000; display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #333; backdrop-filter: blur(10px); }
        .logo { display: flex; align-items: center; gap: 10px; font-size: 1.8rem; font-weight: 700; background: linear-gradient(45deg, #ff6b6b, #4ecdc4); -webkit-background-clip: text; -webkit-text-fill-color: transparent; text-decoration: none; }
        .nav-links { display: flex; align-items: center; gap: 15px; }
        .nav-links a { color: #fff; text-decoration: none; padding: 8px 15px; transition: 0.3s; font-weight: 500; }
        .nav-links a:hover, .nav-links a.active { color: #4ecdc4; background: rgba(78,205,196,0.1); border-radius: 5px; }
        .dropdown { position: relative; display: inline-block; }
        .dropdown-content { display: none; position: absolute; background: #1a1a1a; min-width: 200px; box-shadow: 0 8px 16px rgba(0,0,0,0.2); border-radius: 10px; z-index: 1; top: 100%; left: 0; border: 1px solid #333; }
        .dropdown-content a { color: #fff; padding: 12px 16px; text-decoration: none; display: block; border-bottom: 1px solid #333; }
        .dropdown-content a:last-child { border-bottom: none; }
        .dropdown-content a:hover { background: #4ecdc4; color: #000; }
        .dropdown:hover .dropdown-content { display: block; }
        .user-info { display: flex; align-items: center; gap: 15px; padding: 5px 15px; background: rgba(78,205,196,0.1); border-radius: 50px; border: 1px solid #4ecdc4; }
        .user-info span { scolor: #4ecdc4; font-weight: 600; }
        .logout-btn { color: #ff6b6b; padding: 5px 15px; border-left: 1px solid #333; text-decoration: none; }
        .btn-primary { padding: 12px 30px; background: linear-gradient(45deg, #ff6b6b, #4ecdc4); color: white; border-radius: 50px; font-weight: 600; text-decoration: none; display: inline-block; border: none; transition: 0.3s; cursor: pointer; }
        .btn-primary:hover { transform: translateY(-2px); box-shadow: 0 5px 15px rgba(255,107,107,0.3); }
        .btn-secondary { padding: 12px 30px; border: 2px solid #4ecdc4; color: white; border-radius: 50px; font-weight: 600; text-decoration: none; display: inline-block; background: transparent; transition: 0.3s; }
        .btn-secondary:hover { background: #4ecdc4; color: #000; transform: translateY(-2px); }
        .lang-btn { padding: 6px 14px; background: #1a1a1a; border-radius: 20px; cursor: pointer; font-family: 'Poppins', sans-serif; font-weight: 600; font-size: 0.85rem; transition: 0.3s; }
        .lang-btn:hover { opacity: 0.8; }
        .lang-btn-en { border: 1px solid #4ecdc4; color: #4ecdc4; }
        .lang-btn-ta { border: 1px solid #ff6b6b; color: #ff6b6b; }

        /* HAMBURGER */
        .navbar-toggle { display: none; background: rgba(78,205,196,0.1); border: 1px solid #4ecdc4; color: #4ecdc4; padding: 8px 16px; border-radius: 8px; cursor: pointer; font-size: 1rem; font-weight: 600; }

        /* HERO */
        #home { min-height: 100vh; display: flex; align-items: center; padding: 0 10%; background: linear-gradient(rgba(0,0,0,0.8), rgba(0,0,0,0.8)), url('https://images.unsplash.com/photo-1558981806-ec527fa84c39?auto=format&fit=crop&w=1350&q=80'); background-size: cover; background-position: center; background-attachment: fixed; }
        .hero-content h1 { font-size: 4rem; margin-bottom: 20px; }
        .hero-content h1 span { color: #4ecdc4; }
        .hero-content p { color: #aaa; font-size: 1.2rem; max-width: 600px; margin-bottom: 35px; }
        .hero-btns { display: flex; gap: 20px; flex-wrap: wrap; }
        .hero-stats { display: flex; gap: 50px; margin-top: 50px; flex-wrap: wrap; }
        .stat-item { text-align: center; }
        .stat-number { font-size: 2rem; font-weight: 700; color: #4ecdc4; }
        .stat-label { color: #aaa; font-size: 1rem; }

        /* SECTIONS */
        #features { padding: 100px 10%; background: #0a0a0a; }
        .section-title { text-align: center; margin-bottom: 60px; }
        .section-title h2 { font-size: 3rem; background: linear-gradient(45deg, #ff6b6b, #4ecdc4); -webkit-background-clip: text; -webkit-text-fill-color: transparent; margin-bottom: 20px; }
        .section-title p { color: #aaa; font-size: 1.1rem; max-width: 700px; margin: 0 auto; }
        .features-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 30px; }
        .feature-card { background: #1a1a1a; padding: 40px 30px; border-radius: 20px; text-align: center; border: 1px solid #333; transition: 0.3s; }
        .feature-card:hover { transform: translateY(-10px); border-color: #4ecdc4; box-shadow: 0 10px 30px rgba(78,205,196,0.2); }
        .feature-icon { width: 80px; height: 80px; background: linear-gradient(45deg, #ff6b6b, #4ecdc4); border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 20px; }
        .feature-icon i { font-size: 2rem; color: #fff; }
        .feature-card h3 { font-size: 1.5rem; margin-bottom: 15px; }
        .feature-card p { color: #aaa; }

        #mechanics { padding: 100px 10%; background: #111; }
        .mechanics-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(350px, 1fr)); gap: 30px; margin-top: 50px; }
        .mechanic-card { background: #1a1a1a; padding: 40px; border-radius: 20px; border: 1px solid #333; transition: 0.3s; }
        .mechanic-card:hover { border-color: #4ecdc4; }
        .mechanic-card h3 { color: #4ecdc4; margin-bottom: 20px; display: flex; align-items: center; gap: 10px; }
        .mechanic-card ul { list-style: none; }
        .mechanic-card ul li { padding: 12px 0; border-bottom: 1px solid #333; display: flex; align-items: center; gap: 10px; }
        .mechanic-card ul li i { color: #ff6b6b; }

        #customers { padding: 100px 10%; background: #0a0a0a; }
        .customers-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(350px, 1fr)); gap: 30px; margin-top: 50px; }
        .customer-card { background: #1a1a1a; padding: 40px; border-radius: 20px; border: 1px solid #333; }
        .customer-card h3 { color: #ff6b6b; margin-bottom: 20px; display: flex; align-items: center; gap: 10px; }
        .customer-card ul { list-style: none; }
        .customer-card ul li { padding: 12px 0; border-bottom: 1px solid #333; color: #aaa; }
        .customer-card ul li i { color: #4ecdc4; margin-right: 10px; }

        #reminder { padding: 100px 10%; background: #111; text-align: center; }
        .reminder-box { max-width: 800px; margin: 50px auto 0; background: #1a1a1a; padding: 50px; border-radius: 20px; border: 1px solid #333; }
        .reminder-steps { display: grid; grid-template-columns: repeat(4, 1fr); gap: 15px; margin: 40px 0; }
        .step { background: #0a0a0a; padding: 20px; border-radius: 10px; border: 1px solid #333; }
        .step:hover { border-color: #4ecdc4; }

        .testimonials-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(350px, 1fr)); gap: 30px; margin-top: 50px; }
        .testimonial-card { background: #1a1a1a; padding: 30px; border-radius: 20px; border: 1px solid #333; }
        .testimonial-rating { color: #ffc107; margin-bottom: 15px; }
        .testimonial-text { color: #aaa; font-style: italic; margin-bottom: 20px; }
        .testimonial-author { display: flex; align-items: center; gap: 15px; }
        .author-avatar { width: 50px; height: 50px; background: linear-gradient(45deg, #ff6b6b, #4ecdc4); border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 600; flex-shrink: 0; }
        .author-info h4 { color: #fff; margin-bottom: 5px; }
        .author-info p { color: #aaa; font-size: 0.9rem; }

        #about { padding: 100px 10%; background: #111; }
        .about-content { display: grid; grid-template-columns: 1fr 1fr; gap: 50px; align-items: center; }
        .about-text h3 { font-size: 2.5rem; margin-bottom: 20px; }
        .about-text h3 span { color: #4ecdc4; }
        .about-text p { color: #aaa; margin-bottom: 20px; }
        .about-stats { display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; margin-top: 30px; }
        .about-stats div { text-align: center; }
        .about-stats .number { font-size: 2rem; font-weight: 700; color: #4ecdc4; }
        .about-stats .label { color: #aaa; font-size: 0.9rem; }
        .about-image img { width: 100%; border-radius: 20px; border: 2px solid #333; }

        #contact { padding: 100px 10%; background: #0a0a0a; }
        .contact-container { display: grid; grid-template-columns: 1fr 1fr; gap: 50px; }
        .contact-info h3 { font-size: 2rem; margin-bottom: 20px; }
        .contact-item { display: flex; align-items: center; gap: 15px; margin-bottom: 20px; }
        .contact-item i { width: 40px; height: 40px; background: rgba(78,205,196,0.1); border-radius: 50%; display: flex; align-items: center; justify-content: center; color: #4ecdc4; flex-shrink: 0; }
        .contact-form input, .contact-form textarea { width: 100%; padding: 15px; margin-bottom: 20px; background: #1a1a1a; border: 1px solid #333; border-radius: 10px; color: #fff; font-family: 'Poppins', sans-serif; }
        .contact-form input:focus, .contact-form textarea:focus { outline: none; border-color: #4ecdc4; }

        .footer { background: #000; padding: 60px 5% 20px; border-top: 1px solid #333; }
        .footer-content { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 40px; margin-bottom: 40px; }
        .footer-section h3 { color: #4ecdc4; margin-bottom: 20px; }
        .footer-section p, .footer-section a { color: #aaa; text-decoration: none; display: block; margin-bottom: 10px; }
        .footer-section a:hover { color: #4ecdc4; }
        .social-links { display: flex; gap: 15px; margin-top: 20px; }
        .social-links a { width: 40px; height: 40px; background: #1a1a1a; border-radius: 50%; display: flex; align-items: center; justify-content: center; color: #fff; text-decoration: none; }
        .social-links a:hover { background: #4ecdc4; color: #000; }
        .footer-bottom { text-align: center; padding-top: 20px; border-top: 1px solid #333; color: #666; }

        /* ===== RESPONSIVE ===== */

        /* Tablet (768px - 991px) */
        @media (max-width: 991px) {
            .navbar { flex-wrap: wrap; padding: 1rem 3%; }
            .nav-links { flex-wrap: wrap; justify-content: center; gap: 8px; margin-top: 8px; }
            .nav-links a { padding: 6px 10px; font-size: 0.85rem; }
            .hero-content h1 { font-size: 2.5rem; }
            .hero-stats { gap: 25px; }
            #home { padding: 80px 5%; }
            #features, #mechanics, #customers, #about, #contact, #reminder, #feedback { padding: 70px 5%; }
            .features-grid { grid-template-columns: repeat(2, 1fr); }
            .mechanics-grid, .customers-grid { grid-template-columns: repeat(2, 1fr); }
            .about-content { grid-template-columns: 1fr; }
            .about-image { display: none; }
            .contact-container { grid-template-columns: 1fr; }
            .reminder-steps { grid-template-columns: repeat(2, 1fr); }
            .section-title h2 { font-size: 2.2rem; }
        }

        /* Phone (max 767px) */
        @media (max-width: 767px) {
            /* Navbar hamburger */
            .navbar { flex-direction: row; flex-wrap: wrap; padding: 1rem; gap: 0; justify-content: space-between; }
            .navbar-toggle { display: flex !important; }
            .nav-links {
                flex-direction: column; align-items: flex-start;
                width: 100%; gap: 4px;
                max-height: 0; overflow: hidden;
                transition: max-height 0.4s ease; margin-top: 0;
            }
            .nav-links.open { max-height: 700px; margin-top: 10px; }
            .nav-links a { width: 100%; padding: 10px 12px; font-size: 0.88rem; border-bottom: 1px solid #222; }
            .dropdown { width: 100%; }
            .dropdown-content { position: static; box-shadow: none; margin-top: 0; border-radius: 0; }
            .user-info { flex-direction: row; flex-wrap: wrap; border-radius: 10px; padding: 8px 12px; width: 100%; justify-content: space-between; }
            .logout-btn { border-left: 1px solid #333; }

            /* Lang buttons */
            div[style*="display:flex;gap:5px"] { width: 100%; justify-content: flex-start; padding: 8px 0; }

            /* Hero */
            #home { padding: 100px 5% 60px; min-height: 90vh; background-attachment: scroll; }
            .hero-content h1 { font-size: 1.8rem; line-height: 1.3; }
            .hero-content p { font-size: 0.9rem; margin-bottom: 20px; }
            .hero-btns { flex-direction: column; gap: 12px; }
            .hero-btns .btn-primary, .hero-btns .btn-secondary { width: 100%; text-align: center; padding: 13px 20px; }
            .hero-stats { flex-direction: column; gap: 15px; margin-top: 25px; }
            .stat-number { font-size: 1.6rem; }

            /* Sections */
            #features, #mechanics, #customers, #about, #contact, #reminder, #feedback { padding: 55px 4%; }
            #how-it-works { padding: 55px 4% !important; }
            .section-title { margin-bottom: 35px; }
            .section-title h2 { font-size: 1.7rem; }
            .section-title p { font-size: 0.88rem; }

            /* Cards */
            .features-grid { grid-template-columns: 1fr; gap: 18px; }
            .mechanics-grid, .customers-grid { grid-template-columns: 1fr; gap: 18px; }
            .testimonials-grid { grid-template-columns: 1fr; gap: 18px; }
            .mechanic-card, .customer-card { padding: 22px 18px; }
            .feature-card { padding: 28px 18px; }
            .feature-icon { width: 65px; height: 65px; }
            .feature-icon i { font-size: 1.6rem; }

            /* How it works */
            #how-it-works > div:last-child { grid-template-columns: 1fr !important; gap: 18px; }

            /* Reminder */
            .reminder-box { padding: 22px 16px; margin: 25px auto 0; }
            .reminder-steps { grid-template-columns: 1fr 1fr; gap: 10px; }
            .step { padding: 14px; font-size: 0.85rem; }

            /* About */
            .about-content { grid-template-columns: 1fr; gap: 25px; }
            .about-image { display: none; }
            .about-text h3 { font-size: 1.7rem; }
            .about-stats { grid-template-columns: repeat(3, 1fr); gap: 12px; }
            .about-stats .number { font-size: 1.5rem; }

            /* Contact */
            .contact-container { grid-template-columns: 1fr; gap: 25px; }
            .contact-form input, .contact-form textarea { padding: 12px; font-size: 0.9rem; }

            /* Footer */
            .footer { padding: 35px 4% 20px; }
            .footer-content { grid-template-columns: 1fr 1fr; gap: 20px; }
            .footer-section h3 { font-size: 1rem; margin-bottom: 12px; }
        }

        /* Small phone (max 480px) */
        @media (max-width: 480px) {
            .logo { font-size: 1.4rem; }
            .hero-content h1 { font-size: 1.5rem; }
            .section-title h2 { font-size: 1.4rem; }
            .about-stats { grid-template-columns: 1fr; gap: 12px; }
            .reminder-steps { grid-template-columns: 1fr; }
            .footer-content { grid-template-columns: 1fr; }
            .hero-stats { align-items: flex-start; }
        }
    </style>
</head>
<body>

<%
    String feedbackStatus = request.getParameter("feedback");
    if("success".equals(feedbackStatus)) {
%>
    <script>alert('Thank You! Your feedback has been submitted successfully.');</script>
<% } %>

<%
    List<Map<String, Object>> feedbackList = new ArrayList<>();
    try (Connection con = DBConnection.getConnection()) {
        String sql = "SELECT * FROM feedback ORDER BY created_at DESC LIMIT 6";
        Statement st = con.createStatement();
        ResultSet rs = st.executeQuery(sql);
        while(rs.next()) {
            Map<String, Object> feedback = new java.util.HashMap<>();
            feedback.put("name", rs.getString("name"));
            feedback.put("role", rs.getString("role"));
            feedback.put("rating", rs.getInt("rating"));
            feedback.put("message", rs.getString("message"));
            feedbackList.add(feedback);
        }
    } catch(Exception e) { e.printStackTrace(); }

    String userRole = (String) session.getAttribute("userRole");
    String userName = (String) session.getAttribute("userName");
    String displayRole = "";
    boolean isOwner = false, isCustomer = false, isAdmin = false;
    if (userRole != null) {
        userRole = userRole.trim().toUpperCase();
        if (userRole.equals("ADMIN")) { isAdmin = true; displayRole = "🛡️ Admin"; }
        else if (userRole.contains("OWNER")) { isOwner = true; displayRole = "👑 Owner"; }
        else if (userRole.contains("CUSTOMER") || userRole.equals("USER")) { isCustomer = true; displayRole = "👤 Customer"; }
    }
%>

<nav class="navbar">
    <a href="#home" class="logo"><i class="fas fa-motorcycle"></i><span>BikeCare</span></a>
    <!-- ✅ Hamburger button -->
    <button class="navbar-toggle" onclick="toggleNav()">☰ Menu</button>
    <div class="nav-links" id="navLinks">
        <a href="#home" class="active"><%= msg.getProperty("nav.home") %></a>
        <a href="#features"><%= msg.getProperty("nav.features") %></a>
        <a href="#mechanics"><%= msg.getProperty("nav.mechanics") %></a>
        <a href="#customers"><%= msg.getProperty("nav.customers") %></a>
        <a href="#how-it-works"><%= msg.getProperty("nav.howItWorks") %></a>
        <a href="#about"><%= msg.getProperty("nav.about") %></a>
        <a href="#feedback"><%= msg.getProperty("nav.feedback") %></a>
        <a href="#contact"><%= msg.getProperty("nav.contact") %></a>

        <% if (userName != null && !userName.trim().isEmpty()) { %>
        <div class="dropdown">
            <a href="#"><%= msg.getProperty("nav.dashboard") %> <i class="fas fa-chevron-down"></i></a>
            <div class="dropdown-content">
                <% if (isAdmin) { %>
                    <a href="adminDashboard">🛡️ Admin Dashboard</a>
                    <a href="adminDashboard?section=users">👥 All Users</a>
                    <a href="adminDashboard?section=bills">🧾 All Bills</a>
                <% } else if (isOwner) { %>
                    <a href="ownerDashboard">📊 Owner Dashboard</a>
                    <a href="serviceEntry">🔧 Service Entry</a>
                    <a href="paymentrecord.jsp">💰 Payment Records</a>
                    <a href="addcustomer.jsp">👥 Add Customer</a>
                <% } else if (isCustomer) { %>
                    <a href="customerDashboard">🏠 My Dashboard</a>
                    <a href="customerDashboard?section=bills">📄 My Bills</a>
                    <a href="customerDashboard?section=history">📋 Service History</a>
                    <a href="customerDashboard?section=reminders">🔔 Reminders</a>
                <% } %>
            </div>
        </div>
        <% } %>

        <div style="margin-left:20px;">
            <% if (userName == null) { %>
                <a href="login.jsp" class="btn-secondary" style="padding:8px 20px;"><%= msg.getProperty("nav.login") %></a>
                <a href="signup.jsp" class="btn-primary" style="padding:8px 20px;"><%= msg.getProperty("nav.signup") %></a>
            <% } else { %>
                <div class="user-info">
                    <span><i class="fas fa-user-circle"></i> <%= userName %> <%= displayRole %></span>
                    <a href="LogoutServlet" class="logout-btn"><%= msg.getProperty("nav.logout") %></a>
                </div>
            <% } %>
        </div>

        <div style="display:flex;gap:5px;margin-left:10px;">
            <form action="setLanguage" method="post" style="display:inline;margin:0;">
                <input type="hidden" name="lang" value="en">
                <input type="hidden" name="redirect" value="index.jsp">
                <button type="submit" class="lang-btn lang-btn-en">EN</button>
            </form>
            <form action="setLanguage" method="post" style="display:inline;margin:0;">
                <input type="hidden" name="lang" value="ta">
                <input type="hidden" name="redirect" value="index.jsp">
                <button type="submit" class="lang-btn lang-btn-ta">த</button>
            </form>
        </div>
    </div>
</nav>

<!-- Hero -->
<section id="home">
    <div class="hero-content">
        <h1><%= msg.getProperty("hero.title") %><br><span><%= msg.getProperty("hero.subtitle") %></span></h1>
        <p><%= msg.getProperty("hero.desc") %></p>
        <div class="hero-btns">
            <% if (userRole == null) { %>
                <a href="signup.jsp" class="btn-primary">🚀 <%= msg.getProperty("hero.getStarted") %> →</a>
            <% } else if (isAdmin) { %>
                <a href="adminDashboard" class="btn-primary">🛡️ View Admin Dashboard →</a>
            <% } else if (isOwner) { %>
                <a href="ownerDashboard" class="btn-primary">👑 View Owner Dashboard →</a>
            <% } else if (isCustomer) { %>
                <a href="customerDashboard?custId=<%= session.getAttribute("userID") %>" class="btn-primary">👤 View Customer Dashboard →</a>
            <% } else { %>
                <a href="index.jsp" class="btn-primary">📊 Go to Dashboard →</a>
            <% } %>
            <a href="#features" class="btn-secondary">📖 <%= msg.getProperty("hero.learnMore") %></a>
        </div>
        <div class="hero-stats">
            <div class="stat-item"><div class="stat-number">5000+</div><div class="stat-label"><%= msg.getProperty("hero.stat1") %></div></div>
            <div class="stat-item"><div class="stat-number">100+</div><div class="stat-label"><%= msg.getProperty("hero.stat2") %></div></div>
            <div class="stat-item"><div class="stat-number">50K+</div><div class="stat-label"><%= msg.getProperty("hero.stat3") %></div></div>
        </div>
    </div>
</section>

<!-- Features -->
<section id="features">
    <div class="section-title"><h2><%= msg.getProperty("features.title") %></h2><p><%= msg.getProperty("features.desc") %></p></div>
    <div class="features-grid">
        <div class="feature-card"><div class="feature-icon"><i class="fas fa-chart-line"></i></div><h3><%= msg.getProperty("features.f1.title") %></h3><p><%= msg.getProperty("features.f1.desc") %></p></div>
        <div class="feature-card"><div class="feature-icon"><i class="fab fa-whatsapp"></i></div><h3><%= msg.getProperty("features.f2.title") %></h3><p><%= msg.getProperty("features.f2.desc") %></p></div>
        <div class="feature-card"><div class="feature-icon"><i class="fas fa-history"></i></div><h3><%= msg.getProperty("features.f3.title") %></h3><p><%= msg.getProperty("features.f3.desc") %></p></div>
        <div class="feature-card"><div class="feature-icon"><i class="fas fa-bell"></i></div><h3><%= msg.getProperty("features.f4.title") %></h3><p><%= msg.getProperty("features.f4.desc") %></p></div>
        <div class="feature-card"><div class="feature-icon"><i class="fas fa-credit-card"></i></div><h3><%= msg.getProperty("features.f5.title") %></h3><p><%= msg.getProperty("features.f5.desc") %></p></div>
        <div class="feature-card"><div class="feature-icon"><i class="fas fa-calendar"></i></div><h3><%= msg.getProperty("features.f6.title") %></h3><p><%= msg.getProperty("features.f6.desc") %></p></div>
    </div>
</section>

<!-- Mechanics -->
<section id="mechanics">
    <div class="section-title"><h2><%= msg.getProperty("mechanics.title") %></h2><p><%= msg.getProperty("mechanics.desc") %></p></div>
    <div class="mechanics-grid">
        <div class="mechanic-card"><h3><i class="fas fa-tachometer-alt"></i> <%= msg.getProperty("mechanics.card1.title") %></h3><ul><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card1.li1") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card1.li2") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card1.li3") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card1.li4") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card1.li5") %></li></ul></div>
        <div class="mechanic-card"><h3><i class="fab fa-whatsapp"></i> <%= msg.getProperty("mechanics.card2.title") %></h3><ul><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card2.li1") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card2.li2") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card2.li3") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card2.li4") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card2.li5") %></li></ul></div>
        <div class="mechanic-card"><h3><i class="fas fa-bell"></i> <%= msg.getProperty("mechanics.card3.title") %></h3><ul><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card3.li1") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card3.li2") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card3.li3") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card3.li4") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card3.li5") %></li></ul></div>
        <div class="mechanic-card"><h3><i class="fas fa-credit-card"></i> <%= msg.getProperty("mechanics.card4.title") %></h3><ul><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card4.li1") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card4.li2") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card4.li3") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card4.li4") %></li><li><i class="fas fa-check"></i> <%= msg.getProperty("mechanics.card4.li5") %></li></ul></div>
    </div>
</section>

<!-- Customers -->
<section id="customers">
    <div class="section-title"><h2><%= msg.getProperty("customers.title") %></h2><p><%= msg.getProperty("customers.desc") %></p></div>
    <div class="customers-grid">
        <div class="customer-card"><h3><i class="fas fa-chart-line"></i> <%= msg.getProperty("customers.card1.title") %></h3><ul><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card1.li1") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card1.li2") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card1.li3") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card1.li4") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card1.li5") %></li></ul></div>
        <div class="customer-card"><h3><i class="fas fa-file-invoice"></i> <%= msg.getProperty("customers.card2.title") %></h3><ul><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card2.li1") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card2.li2") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card2.li3") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card2.li4") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card2.li5") %></li></ul></div>
        <div class="customer-card"><h3><i class="fas fa-history"></i> <%= msg.getProperty("customers.card3.title") %></h3><ul><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card3.li1") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card3.li2") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card3.li3") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card3.li4") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card3.li5") %></li></ul></div>
        <div class="customer-card"><h3><i class="fas fa-calendar"></i> <%= msg.getProperty("customers.card4.title") %></h3><ul><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card4.li1") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card4.li2") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card4.li3") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card4.li4") %></li><li><i class="fas fa-check-circle"></i> <%= msg.getProperty("customers.card4.li5") %></li></ul></div>
    </div>
</section>

<!-- How It Works -->
<section id="how-it-works" style="padding:100px 10%;background:linear-gradient(45deg,#ff6b6b,#4ecdc4);">
    <div class="section-title">
        <h2 style="color:white;font-size:3rem;margin-bottom:20px;">📋 <%= msg.getProperty("howItWorks.title") %></h2>
        <p style="color:rgba(255,255,255,0.95);font-size:1.2rem;max-width:700px;margin:0 auto;"><%= msg.getProperty("howItWorks.desc") %></p>
    </div>
    <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(250px,1fr));gap:25px;margin-top:50px;">
        <div style="background:rgba(255,255,255,0.95);padding:35px 25px;border-radius:20px;text-align:center;box-shadow:0 10px 30px rgba(0,0,0,0.2);">
            <div style="width:70px;height:70px;background:linear-gradient(45deg,#ff6b6b,#4ecdc4);border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 15px;"><i class="fas fa-motorcycle" style="font-size:1.8rem;color:white;"></i></div>
            <div style="width:36px;height:36px;background:#ff6b6b;color:white;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:1.1rem;font-weight:700;margin:0 auto 12px;">1</div>
            <h3 style="color:#333;font-size:1.3rem;margin-bottom:12px;"><%= msg.getProperty("howItWorks.step1.title") %></h3>
            <p style="color:#555;line-height:1.6;font-size:0.9rem;"><%= msg.getProperty("howItWorks.step1.desc") %></p>
        </div>
        <div style="background:rgba(255,255,255,0.95);padding:35px 25px;border-radius:20px;text-align:center;box-shadow:0 10px 30px rgba(0,0,0,0.2);">
            <div style="width:70px;height:70px;background:linear-gradient(45deg,#ff6b6b,#4ecdc4);border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 15px;"><i class="fas fa-chart-line" style="font-size:1.8rem;color:white;"></i></div>
            <div style="width:36px;height:36px;background:#ff6b6b;color:white;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:1.1rem;font-weight:700;margin:0 auto 12px;">2</div>
            <h3 style="color:#333;font-size:1.3rem;margin-bottom:12px;"><%= msg.getProperty("howItWorks.step2.title") %></h3>
            <p style="color:#555;line-height:1.6;font-size:0.9rem;"><%= msg.getProperty("howItWorks.step2.desc") %></p>
        </div>
        <div style="background:rgba(255,255,255,0.95);padding:35px 25px;border-radius:20px;text-align:center;box-shadow:0 10px 30px rgba(0,0,0,0.2);">
            <div style="width:70px;height:70px;background:linear-gradient(45deg,#ff6b6b,#4ecdc4);border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 15px;"><i class="fab fa-whatsapp" style="font-size:1.8rem;color:white;"></i></div>
            <div style="width:36px;height:36px;background:#ff6b6b;color:white;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:1.1rem;font-weight:700;margin:0 auto 12px;">3</div>
            <h3 style="color:#333;font-size:1.3rem;margin-bottom:12px;"><%= msg.getProperty("howItWorks.step3.title") %></h3>
            <p style="color:#555;line-height:1.6;font-size:0.9rem;"><%= msg.getProperty("howItWorks.step3.desc") %></p>
        </div>
        <div style="background:rgba(255,255,255,0.95);padding:35px 25px;border-radius:20px;text-align:center;box-shadow:0 10px 30px rgba(0,0,0,0.2);">
            <div style="width:70px;height:70px;background:linear-gradient(45deg,#ff6b6b,#4ecdc4);border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 15px;"><i class="fas fa-credit-card" style="font-size:1.8rem;color:white;"></i></div>
            <div style="width:36px;height:36px;background:#ff6b6b;color:white;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:1.1rem;font-weight:700;margin:0 auto 12px;">4</div>
            <h3 style="color:#333;font-size:1.3rem;margin-bottom:12px;"><%= msg.getProperty("howItWorks.step4.title") %></h3>
            <p style="color:#555;line-height:1.6;font-size:0.9rem;"><%= msg.getProperty("howItWorks.step4.desc") %></p>
        </div>
    </div>
</section>

<!-- Reminder -->
<section id="reminder">
    <h2 style="font-size:2.5rem;margin-bottom:20px;"><i class="fas fa-bell"></i> <%= msg.getProperty("reminder.title") %></h2>
    <p style="font-size:1.2rem;max-width:800px;margin:0 auto;color:#aaa;"><%= msg.getProperty("reminder.desc") %></p>
    <div class="reminder-box">
        <i class="fas fa-clock" style="font-size:3rem;color:#4ecdc4;margin-bottom:20px;"></i>
        <h3>How Auto-Reminder Works</h3>
        <div class="reminder-steps">
            <div class="step"><%= msg.getProperty("reminder.day1") %></div>
            <div class="step"><%= msg.getProperty("reminder.day3") %></div>
            <div class="step"><%= msg.getProperty("reminder.day5") %></div>
            <div class="step"><%= msg.getProperty("reminder.day7") %></div>
        </div>
        <p style="margin-top:20px;font-size:1.2rem;color:#4ecdc4;">✅ <%= msg.getProperty("reminder.auto") %></p>
        <p style="color:#aaa;margin-top:10px;font-size:0.9rem;"><%= msg.getProperty("reminder.note") %></p>
    </div>
</section>

<!-- Feedback -->
<section id="feedback" style="padding:100px 10%;background:#0a0a0a;">
    <div class="section-title"><h2><%= msg.getProperty("feedback.title") %></h2><p><%= msg.getProperty("feedback.desc") %></p></div>
    <div class="testimonials-grid">
        <% if(feedbackList != null && !feedbackList.isEmpty()) {
            for(Map<String, Object> fb : feedbackList) {
                int rating = (Integer) fb.get("rating"); %>
        <div class="testimonial-card">
            <div class="testimonial-rating"><% for(int i=1;i<=5;i++){%><i class="<%= i<=rating?"fas":"far" %> fa-star"></i><%}%></div>
            <p class="testimonial-text">"<%= fb.get("message") %>"</p>
            <div class="testimonial-author">
                <div class="author-avatar"><%= ((String)fb.get("name")).substring(0,1).toUpperCase() %></div>
                <div class="author-info"><h4><%= fb.get("name") %></h4><p><%= fb.get("role") %></p></div>
            </div>
        </div>
        <% } } else { %>
        <div class="testimonial-card">
            <div class="testimonial-rating"><i class="fas fa-star"></i><i class="fas fa-star"></i><i class="fas fa-star"></i><i class="fas fa-star"></i><i class="fas fa-star"></i></div>
            <p class="testimonial-text">"Live tracking feature is amazing! I can see exactly when my bike will be ready."</p>
            <div class="testimonial-author"><div class="author-avatar">PK</div><div class="author-info"><h4>Prakash Kumar</h4><p>Regular Customer</p></div></div>
        </div>
        <div class="testimonial-card">
            <div class="testimonial-rating"><i class="fas fa-star"></i><i class="fas fa-star"></i><i class="fas fa-star"></i><i class="fas fa-star"></i><i class="fas fa-star"></i></div>
            <p class="testimonial-text">"System auto-reminds customers. Tracking helps us manage multiple bikes easily."</p>
            <div class="testimonial-author"><div class="author-avatar">RK</div><div class="author-info"><h4>Raj Kumar</h4><p>Shop Owner</p></div></div>
        </div>
        <% } %>
        <div style="text-align:center;margin-top:40px;grid-column:1/-1;">
            <a href="feedback.jsp" class="btn-primary"><i class="fas fa-pen" style="margin-right:8px;"></i><%= msg.getProperty("feedback.writeReview") %></a>
        </div>
    </div>
</section>

<!-- About -->
<section id="about">
    <div class="about-content">
        <div class="about-text">
            <h3><%= msg.getProperty("about.title") %> <span>BikeCare</span></h3>
            <p><%= msg.getProperty("about.p1") %></p>
            <p><%= msg.getProperty("about.p2") %></p>
            <div class="about-stats">
                <div><div class="number">5000+</div><div class="label"><%= msg.getProperty("about.stat1") %></div></div>
                <div><div class="number">50K+</div><div class="label"><%= msg.getProperty("about.stat2") %></div></div>
                <div><div class="number">100%</div><div class="label"><%= msg.getProperty("about.stat3") %></div></div>
            </div>
        </div>
        <div class="about-image"><img src="https://images.unsplash.com/photo-1558981806-ec527fa84c39?auto=format&fit=crop&w=800&q=80" alt="About BikeCare"></div>
    </div>
</section>

<!-- Contact -->
<section id="contact">
    <div class="section-title"><h2><%= msg.getProperty("contact.title") %></h2><p><%= msg.getProperty("contact.desc") %></p></div>
    <div class="contact-container">
        <div class="contact-info">
            <h3><%= msg.getProperty("contact.getInTouch") %></h3>
            <div class="contact-item"><i class="fas fa-phone"></i><div><h4><%= msg.getProperty("contact.phone") %></h4><p>+91 98765 43210</p></div></div>
            <div class="contact-item"><i class="fas fa-envelope"></i><div><h4><%= msg.getProperty("contact.email") %></h4><p>support@bikecare.com</p></div></div>
            <div class="contact-item"><i class="fas fa-map-marker-alt"></i><div><h4><%= msg.getProperty("contact.address") %></h4><p>Chennai, Tamil Nadu - 600001</p></div></div>
        </div>
        <div class="contact-form">
            <form action="contactServlet" method="post">
                <input type="text" name="name" placeholder="<%= msg.getProperty("contact.namePlaceholder") %>" required>
                <input type="email" name="email" placeholder="<%= msg.getProperty("contact.emailPlaceholder") %>" required>
                <input type="text" name="subject" placeholder="<%= msg.getProperty("contact.subjectPlaceholder") %>" required>
                <textarea name="message" rows="5" placeholder="<%= msg.getProperty("contact.messagePlaceholder") %>" required></textarea>
                <button type="submit" class="btn-primary" style="width:100%;"><%= msg.getProperty("contact.send") %></button>
            </form>
        </div>
    </div>
</section>

<!-- Footer -->
<footer class="footer">
    <div class="footer-content">
        <div class="footer-section">
            <h3>BikeCare</h3>
            <p><%= msg.getProperty("footer.tagline") %></p>
            <p><%= msg.getProperty("footer.madeWith") %></p>
            <div class="social-links">
                <a href="#"><i class="fab fa-facebook"></i></a>
                <a href="#"><i class="fab fa-twitter"></i></a>
                <a href="#"><i class="fab fa-instagram"></i></a>
            </div>
        </div>
        <div class="footer-section">
            <h3><%= msg.getProperty("footer.quickLinks") %></h3>
            <a href="#home"><%= msg.getProperty("nav.home") %></a>
            <a href="#features"><%= msg.getProperty("nav.features") %></a>
            <a href="#mechanics"><%= msg.getProperty("nav.mechanics") %></a>
            <a href="#customers"><%= msg.getProperty("nav.customers") %></a>
            <a href="#contact"><%= msg.getProperty("nav.contact") %></a>
        </div>
        <div class="footer-section">
            <h3><%= msg.getProperty("footer.forMechanics") %></h3>
            <a href="#mechanics"><%= msg.getProperty("mechanics.card1.title") %></a>
            <a href="#mechanics"><%= msg.getProperty("mechanics.card2.title") %></a>
            <a href="#mechanics"><%= msg.getProperty("mechanics.card3.title") %></a>
        </div>
        <div class="footer-section">
            <h3><%= msg.getProperty("footer.forCustomers") %></h3>
            <a href="#customers"><%= msg.getProperty("customers.card1.title") %></a>
            <a href="#customers"><%= msg.getProperty("customers.card2.title") %></a>
            <a href="#customers"><%= msg.getProperty("customers.card3.title") %></a>
        </div>
    </div>
    <div class="footer-bottom"><p>&copy; <%= msg.getProperty("footer.rights") %></p></div>
</footer>

<script>
    // ✅ Hamburger menu toggle
    function toggleNav() {
        var nl = document.getElementById('navLinks');
        nl.classList.toggle('open');
    }

    // Close nav when link clicked (mobile)
    document.querySelectorAll('.nav-links a').forEach(function(link) {
        link.addEventListener('click', function() {
            if(window.innerWidth <= 767) {
                document.getElementById('navLinks').classList.remove('open');
            }
        });
    });

    // Smooth scroll
    document.querySelectorAll('a[href^="#"]').forEach(function(anchor) {
        anchor.addEventListener('click', function(e) {
            var target = document.querySelector(this.getAttribute('href'));
            if(target) {
                e.preventDefault();
                target.scrollIntoView({ behavior: 'smooth' });
            }
        });
    });
</script>
</body>
</html>
 