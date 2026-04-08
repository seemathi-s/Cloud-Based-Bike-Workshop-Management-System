 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String theme            = (String)  request.getAttribute("theme");
    Integer whatsappReminder= (Integer) request.getAttribute("whatsappReminder");
    Integer reminderDay1    = (Integer) request.getAttribute("reminderDay1");
    Integer reminderDay3    = (Integer) request.getAttribute("reminderDay3");
    Integer reminderDay5    = (Integer) request.getAttribute("reminderDay5");
    Integer reminderDay7    = (Integer) request.getAttribute("reminderDay7");
    String reminderTemplate = (String)  request.getAttribute("reminderTemplate");
    String settingsMsg      = (String)  request.getAttribute("settingsMsg");

    if(theme == null) theme = "light";
    boolean isDark = "dark".equals(theme);
    if(whatsappReminder == null) whatsappReminder = 1;
    if(reminderDay1 == null) reminderDay1 = 1;
    if(reminderDay3 == null) reminderDay3 = 1;
    if(reminderDay5 == null) reminderDay5 = 1;
    if(reminderDay7 == null) reminderDay7 = 0;
    if(reminderTemplate == null) reminderTemplate = "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Settings | BikeCare</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg:       <%= isDark ? "#0f1117" : "#f0f2f5" %>;
            --card-bg:  <%= isDark ? "#1a1d27" : "#ffffff" %>;
            --text:     <%= isDark ? "#e2e8f0" : "#333333" %>;
            --subtext:  <%= isDark ? "#94a3b8" : "#666666" %>;
            --border:   <%= isDark ? "#2d3748" : "#e0e0e0" %>;
            --input-bg: <%= isDark ? "#252836" : "#f8f9fa" %>;
        }
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }
        body { background:var(--bg); color:var(--text); min-height:100vh; transition:0.3s; }

        /* Navbar */
        .navbar { background:var(--card-bg); padding:1rem 5%; position:fixed; width:100%; top:0; z-index:1000; display:flex; justify-content:space-between; align-items:center; border-bottom:1px solid var(--border); box-shadow:0 2px 10px rgba(0,0,0,0.05); }
        .logo { display:flex; align-items:center; gap:10px; font-size:1.8rem; font-weight:700; background:linear-gradient(45deg,#ff6b6b,#4ecdc4); -webkit-background-clip:text; -webkit-text-fill-color:transparent; text-decoration:none; }
        .nav-links { display:flex; align-items:center; gap:20px; }
        .nav-links a { color:var(--subtext); text-decoration:none; padding:8px 15px; font-weight:500; transition:0.3s; }
        .nav-links a:hover { color:#4ecdc4; }
        .user-info { display:flex; align-items:center; gap:15px; padding:5px 15px; background:var(--input-bg); border-radius:50px; border:1px solid var(--border); }
        .user-info span { color:#4ecdc4; font-weight:600; }
        .logout-btn { color:#ff6b6b; padding:5px 15px; border-left:1px solid var(--border); text-decoration:none; font-weight:500; }

        .main-container { padding:90px 5% 50px; }
        .page-header { display:flex; justify-content:space-between; align-items:center; margin-bottom:24px; }
        .page-title { font-size:1.4rem; font-weight:700; color:var(--text); display:flex; align-items:center; gap:10px; }
        .page-title i { color:#4ecdc4; }
        .btn-back { background:transparent; border:2px solid #4ecdc4; color:#4ecdc4; padding:8px 22px; border-radius:50px; font-weight:600; font-size:0.875rem; text-decoration:none; transition:0.3s; }
        .btn-back:hover { background:#4ecdc4; color:white; }

        /* Settings Cards */
        .settings-grid { display:grid; grid-template-columns:1fr 1fr; gap:24px; }
        .settings-card { background:var(--card-bg); border-radius:20px; padding:28px; box-shadow:0 4px 20px rgba(0,0,0,0.05); border:1px solid var(--border); }
        .settings-card-header { display:flex; align-items:center; gap:12px; margin-bottom:24px; padding-bottom:14px; border-bottom:2px solid #4ecdc4; }
        .settings-card-icon { width:44px; height:44px; border-radius:12px; display:flex; align-items:center; justify-content:center; font-size:1.2rem; }
        .settings-card-title { font-size:1.05rem; font-weight:700; color:var(--text); margin:0; }
        .settings-card-sub { font-size:0.78rem; color:var(--subtext); }

        /* Theme Toggle */
        .theme-options { display:grid; grid-template-columns:1fr 1fr; gap:14px; margin-bottom:20px; }
        .theme-option { border:2px solid var(--border); border-radius:14px; padding:18px; cursor:pointer; transition:0.2s; text-align:center; position:relative; }
        .theme-option:hover { border-color:#4ecdc4; }
        .theme-option.selected { border-color:#4ecdc4; background:linear-gradient(135deg,rgba(78,205,196,0.1),rgba(255,107,107,0.05)); }
        .theme-option.selected::after { content:'✓'; position:absolute; top:8px; right:10px; color:#4ecdc4; font-weight:700; font-size:0.9rem; }
        .theme-preview { height:70px; border-radius:10px; margin-bottom:10px; display:flex; align-items:center; justify-content:center; gap:6px; }
        .theme-preview-light { background:linear-gradient(135deg,#f0f2f5,#ffffff); border:1px solid #e0e0e0; }
        .theme-preview-dark  { background:linear-gradient(135deg,#0f1117,#1a1d27); }
        .theme-label { font-size:0.85rem; font-weight:600; color:var(--text); }

        /* Toggle Switch */
        .toggle-row { display:flex; justify-content:space-between; align-items:center; padding:14px 0; border-bottom:1px solid var(--border); }
        .toggle-row:last-child { border-bottom:none; }
        .toggle-label { font-size:0.9rem; font-weight:500; color:var(--text); }
        .toggle-sub { font-size:0.75rem; color:var(--subtext); margin-top:2px; }
        .toggle-switch { position:relative; width:52px; height:28px; }
        .toggle-switch input { opacity:0; width:0; height:0; }
        .toggle-slider { position:absolute; cursor:pointer; top:0; left:0; right:0; bottom:0; background:#e0e0e0; border-radius:50px; transition:0.3s; }
        .toggle-slider:before { content:""; position:absolute; width:22px; height:22px; left:3px; bottom:3px; background:white; border-radius:50%; transition:0.3s; box-shadow:0 2px 4px rgba(0,0,0,0.2); }
        input:checked + .toggle-slider { background:linear-gradient(45deg,#ff6b6b,#4ecdc4); }
        input:checked + .toggle-slider:before { transform:translateX(24px); }

        /* Reminder Days */
        .day-pills { display:flex; gap:10px; flex-wrap:wrap; margin:16px 0; }
        .day-pill-label { position:relative; cursor:pointer; }
        .day-pill-label input { position:absolute; opacity:0; }
        .day-pill-label span {
            display:inline-block; padding:8px 18px; border-radius:50px;
            border:2px solid var(--border); font-size:0.82rem; font-weight:600;
            color:var(--subtext); transition:0.2s; background:var(--input-bg);
        }
        .day-pill-label input:checked + span { background:linear-gradient(45deg,#ff6b6b,#4ecdc4); color:white; border-color:transparent; }
        .day-pill-label:hover span { border-color:#4ecdc4; color:#4ecdc4; }

        /* Template */
        .template-textarea { width:100%; background:var(--input-bg); border:1.5px solid var(--border); border-radius:12px; padding:14px; font-family:'Poppins',sans-serif; font-size:0.82rem; color:var(--text); resize:vertical; min-height:140px; outline:none; transition:0.2s; line-height:1.6; }
        .template-textarea:focus { border-color:#4ecdc4; box-shadow:0 0 0 3px rgba(78,205,196,0.1); }
        .template-vars { display:flex; gap:8px; flex-wrap:wrap; margin-top:10px; }
        .var-tag { background:var(--input-bg); border:1px solid var(--border); color:#4ecdc4; padding:3px 10px; border-radius:50px; font-size:0.72rem; font-weight:600; cursor:pointer; transition:0.2s; }
        .var-tag:hover { background:#4ecdc4; color:white; border-color:#4ecdc4; }

        /* Save Button */
        .btn-save-settings { background:linear-gradient(45deg,#ff6b6b,#4ecdc4); border:none; color:white; padding:12px 32px; border-radius:50px; font-weight:600; font-size:0.9rem; cursor:pointer; transition:0.3s; width:100%; margin-top:20px; }
        .btn-save-settings:hover { transform:translateY(-2px); box-shadow:0 6px 20px rgba(255,107,107,0.3); }

        /* Alert */
        .alert-success { background:#e6f7f5; border:1px solid #4ecdc4; color:#2a9d8f; padding:12px 18px; border-radius:12px; margin-bottom:20px; font-size:0.875rem; display:flex; align-items:center; gap:8px; }
        .alert-error { background:#fff0f0; border:1px solid #ff6b6b; color:#c0392b; padding:12px 18px; border-radius:12px; margin-bottom:20px; font-size:0.875rem; }

        @media(max-width:768px) { .settings-grid{grid-template-columns:1fr;} .navbar{padding:1rem 3%;} .main-container{padding:90px 3% 40px;} }
    </style>
</head>
<body>

<!-- Navbar -->
<nav class="navbar">
    <a href="index.jsp" class="logo"><i class="fas fa-motorcycle"></i><span>BikeCare</span></a>
    <div class="nav-links">
        <a href="ownerDashboard">Dashboard</a>
        <a href="addcustomer.jsp">Add Customer</a>
        <a href="bikeStatus">Service Status</a>
        <div class="user-info">
            <span><i class="fas fa-user-circle"></i> ${sessionScope.userName} (OWNER)</span>
            <a href="LogoutServlet" class="logout-btn">Logout</a>
        </div>
    </div>
</nav>

<div class="main-container container">

    <!-- Header -->
    <div class="page-header">
        <div class="page-title"><i class="fas fa-cog"></i> Settings</div>
        <a href="ownerDashboard" class="btn-back"><i class="fas fa-arrow-left me-1"></i> Back</a>
    </div>

    <!-- Alert -->
    <% if(settingsMsg != null) { %>
    <div class="<%= settingsMsg.startsWith("✅") ? "alert-success" : "alert-error" %>">
        <%= settingsMsg %>
    </div>
    <% } %>

    <div class="settings-grid">

        <!-- ── THEME SETTINGS ── -->
        <div class="settings-card">
            <div class="settings-card-header">
                <div class="settings-card-icon" style="background:linear-gradient(45deg,rgba(255,107,107,0.15),rgba(78,205,196,0.15));">🎨</div>
                <div>
                    <div class="settings-card-title">Theme Settings</div>
                    <div class="settings-card-sub">Choose your preferred look</div>
                </div>
            </div>

            <form action="settings" method="post">
                <input type="hidden" name="action" value="saveTheme">
                <input type="hidden" name="theme" id="selectedTheme" value="<%= theme %>">

                <div class="theme-options">
                    <!-- Light Mode -->
                    <div class="theme-option <%= !isDark ? "selected" : "" %>" onclick="selectTheme('light')" id="lightOption">
                        <div class="theme-preview theme-preview-light">
                            <div style="width:30px;height:8px;background:#e0e0e0;border-radius:4px;"></div>
                            <div style="width:20px;height:8px;background:#4ecdc4;border-radius:4px;"></div>
                        </div>
                        <div class="theme-label">☀️ Light Mode</div>
                    </div>
                    <!-- Dark Mode -->
                    <div class="theme-option <%= isDark ? "selected" : "" %>" onclick="selectTheme('dark')" id="darkOption">
                        <div class="theme-preview theme-preview-dark">
                            <div style="width:30px;height:8px;background:#2d3748;border-radius:4px;"></div>
                            <div style="width:20px;height:8px;background:#4ecdc4;border-radius:4px;"></div>
                        </div>
                        <div class="theme-label" style="color:<%= isDark ? "#e2e8f0" : "#333" %>">🌙 Dark Mode</div>
                    </div>
                </div>

                <!-- Live Preview Info -->
                <div style="background:var(--input-bg);border-radius:10px;padding:12px 14px;margin-bottom:16px;font-size:0.8rem;color:var(--subtext);">
                    <i class="fas fa-info-circle" style="color:#4ecdc4;margin-right:6px;"></i>
                    Theme will apply across all owner pages after save.
                </div>

                <button type="submit" class="btn-save-settings">
                    <i class="fas fa-palette me-2"></i> Save Theme
                </button>
            </form>
        </div>

        <!-- ── NOTIFICATION SETTINGS ── -->
        <div class="settings-card">
            <div class="settings-card-header">
                <div class="settings-card-icon" style="background:linear-gradient(45deg,rgba(78,205,196,0.15),rgba(102,126,234,0.15));">🔔</div>
                <div>
                    <div class="settings-card-title">Notification Settings</div>
                    <div class="settings-card-sub">Configure payment reminders</div>
                </div>
            </div>

            <form action="settings" method="post">
                <input type="hidden" name="action" value="saveNotifications">

                <!-- WhatsApp Toggle -->
                <div class="toggle-row">
                    <div>
                        <div class="toggle-label"><i class="fab fa-whatsapp" style="color:#25D366;margin-right:6px;"></i>WhatsApp Reminders</div>
                        <div class="toggle-sub">Send payment reminders via WhatsApp</div>
                    </div>
                    <label class="toggle-switch">
                        <input type="checkbox" name="whatsapp_reminder" <%= whatsappReminder == 1 ? "checked" : "" %>>
                        <span class="toggle-slider"></span>
                    </label>
                </div>

                <!-- Reminder Days -->
                <div style="margin-top:16px;">
                    <div style="font-size:0.85rem;font-weight:600;color:var(--text);margin-bottom:4px;">
                        <i class="fas fa-calendar-alt" style="color:#4ecdc4;margin-right:6px;"></i>Send Reminders On
                    </div>
                    <div style="font-size:0.75rem;color:var(--subtext);margin-bottom:10px;">Select which days after billing to send reminders</div>
                    <div class="day-pills">
                        <label class="day-pill-label">
                            <input type="checkbox" name="reminder_day1" <%= reminderDay1 == 1 ? "checked" : "" %>>
                            <span>Day 1</span>
                        </label>
                        <label class="day-pill-label">
                            <input type="checkbox" name="reminder_day3" <%= reminderDay3 == 1 ? "checked" : "" %>>
                            <span>Day 3</span>
                        </label>
                        <label class="day-pill-label">
                            <input type="checkbox" name="reminder_day5" <%= reminderDay5 == 1 ? "checked" : "" %>>
                            <span>Day 5</span>
                        </label>
                        <label class="day-pill-label">
                            <input type="checkbox" name="reminder_day7" <%= reminderDay7 == 1 ? "checked" : "" %>>
                            <span>Day 7</span>
                        </label>
                    </div>
                </div>

                <!-- Message Template -->
                <div style="margin-top:18px;">
                    <div style="font-size:0.85rem;font-weight:600;color:var(--text);margin-bottom:4px;">
                        <i class="fas fa-comment-alt" style="color:#4ecdc4;margin-right:6px;"></i>Reminder Message Template
                    </div>
                    <div style="font-size:0.75rem;color:var(--subtext);margin-bottom:8px;">Click variable tags below to insert into template</div>
                    <textarea name="reminder_template" id="templateArea" class="template-textarea"><%= reminderTemplate != null ? reminderTemplate : "" %></textarea>
                    <div class="template-vars">
                        <span class="var-tag" onclick="insertVar('{name}')">{name}</span>
                        <span class="var-tag" onclick="insertVar('{amount}')">{amount}</span>
                        <span class="var-tag" onclick="insertVar('{service}')">{service}</span>
                        <span class="var-tag" onclick="insertVar('{date}')">{date}</span>
                        <span class="var-tag" onclick="insertVar('{billno}')">{billno}</span>
                        <span class="var-tag" onclick="insertVar('{shopname}')">{shopname}</span>
                    </div>
                </div>

                <button type="submit" class="btn-save-settings">
                    <i class="fas fa-bell me-2"></i> Save Notification Settings
                </button>
            </form>
        </div>

    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function selectTheme(t) {
        document.getElementById('selectedTheme').value = t;
        document.getElementById('lightOption').classList.toggle('selected', t === 'light');
        document.getElementById('darkOption').classList.toggle('selected', t === 'dark');
    }

    function insertVar(v) {
        var ta = document.getElementById('templateArea');
        var start = ta.selectionStart;
        var end   = ta.selectionEnd;
        ta.value  = ta.value.substring(0, start) + v + ta.value.substring(end);
        ta.selectionStart = ta.selectionEnd = start + v.length;
        ta.focus();
    }

    // Auto-hide alert after 3s
    setTimeout(function() {
        var alert = document.querySelector('.alert-success, .alert-error');
        if(alert) alert.style.opacity = '0';
    }, 3000);
</script>
</body>
</html>
 