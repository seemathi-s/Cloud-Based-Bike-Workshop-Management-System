 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%
    List<Map<String, Object>> jobsList = (List<Map<String, Object>>) request.getAttribute("jobsList");
    List<Map<String, Object>> customersList = (List<Map<String, Object>>) request.getAttribute("customersList");
    String shopType = (String) request.getAttribute("shopType");
    if(jobsList == null) jobsList = new ArrayList<>();
    if(customersList == null) customersList = new ArrayList<>();
    if(shopType == null) shopType = "wash";
    String message = (String) session.getAttribute("message");
    session.removeAttribute("message");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=yes">
    <title>BikeCare - Service Status</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }
        body { background:#f0f2f5; color:#333; min-height:100vh; }
        
        /* ========== NAVBAR - FIXED ========== */
        .navbar { 
            background:#ffffff; 
            padding:0.8rem 5%; 
            position:fixed; 
            width:100%; 
            top:0; 
            left:0;
            z-index:1000; 
            display:flex; 
            justify-content:space-between; 
            align-items:center; 
            border-bottom:1px solid #e0e0e0; 
            box-shadow:0 2px 10px rgba(0,0,0,0.05);
            flex-wrap:wrap;
        }
        .logo { 
            display:flex; 
            align-items:center; 
            gap:8px; 
            font-size:1.5rem; 
            font-weight:700; 
            background:linear-gradient(45deg,#ff6b6b,#4ecdc4); 
            -webkit-background-clip:text; 
            -webkit-text-fill-color:transparent; 
            text-decoration:none; 
        }
        .logo i { font-size:1.5rem; }
        .nav-links { 
            display:flex; 
            align-items:center; 
            gap:10px; 
            flex-wrap:wrap;
        }
        .nav-links a { 
            color:#555; 
            text-decoration:none; 
            padding:6px 12px; 
            transition:0.3s; 
            font-weight:500; 
            font-size:0.85rem; 
        }
        .nav-links a:hover { color:#4ecdc4; }
        .user-info { 
            display:flex; 
            align-items:center; 
            gap:10px; 
            padding:4px 12px; 
            background:#f8f9fa; 
            border-radius:50px; 
            border:1px solid #e0e0e0; 
        }
        .user-info span { 
            color:#4ecdc4; 
            font-weight:600; 
            font-size:0.8rem; 
        }
        .logout-btn { 
            color:#ff6b6b; 
            padding:4px 10px; 
            border-left:1px solid #e0e0e0; 
            text-decoration:none; 
            font-weight:500; 
            font-size:0.8rem;
        }
        
        /* Main Container - with top padding for fixed navbar */
        .main-container { 
            padding:90px 5% 50px; 
            background:#f0f2f5; 
            min-height:100vh; 
        }
        
        /* Form Cards */
        .form-card { 
            background:#ffffff; 
            border-radius:20px; 
            border:none; 
            padding:25px; 
            margin-bottom:25px; 
            box-shadow:0 10px 30px rgba(0,0,0,0.05); 
        }
        .form-card h5 { 
            color:#333; 
            font-weight:600; 
            margin-bottom:20px; 
            font-size:1.1rem; 
        }
        .form-card h5 i { color:#4ecdc4; margin-right:10px; }
        
        /* Search Section */
        .search-wrapper {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }
        .search-input-wrapper {
            flex: 1;
            min-width: 200px;
        }
        .search-input-wrapper input {
            width: 100%;
            padding: 12px 15px;
            border: 1px solid #e0e0e0;
            border-radius: 10px;
            font-size: 0.85rem;
            outline: none;
            background: #f8f9fa;
        }
        .search-input-wrapper input:focus {
            border-color: #4ecdc4;
            box-shadow: 0 0 0 3px rgba(78,205,196,0.1);
        }
        .btn-find {
            background: linear-gradient(45deg,#ff6b6b,#4ecdc4);
            border: none;
            color: white;
            padding: 12px 25px;
            border-radius: 50px;
            font-weight: 600;
            font-size: 0.85rem;
            cursor: pointer;
            white-space: nowrap;
        }
        
        /* Alerts */
        .alert-success-custom, .alert-error-custom { 
            padding:12px 18px; 
            border-radius:12px; 
            margin-bottom:20px; 
            font-size:0.85rem; 
            display:flex; 
            align-items:center; 
            gap:10px; 
        }
        .alert-success-custom { background:#e6f7f5; border:1px solid #4ecdc4; color:#2a9d8f; }
        .alert-error-custom { background:#fff0f0; border:1px solid #ff6b6b; color:#c0392b; }
        
        /* Form Elements */
        .form-label { color:#555; font-weight:500; font-size:0.85rem; margin-bottom:6px; display:block; }
        .form-control, .form-select-custom { 
            background:#f8f9fa; 
            border:1px solid #e0e0e0; 
            color:#333; 
            padding:10px 15px; 
            border-radius:10px; 
            width:100%; 
            font-size:0.85rem; 
            outline:none; 
        }
        .form-control:focus, .form-select-custom:focus { border-color:#4ecdc4; box-shadow:0 0 0 3px rgba(78,205,196,0.1); }
        
        /* Service Grid */
        .service-grid { display:grid; grid-template-columns:repeat(4,1fr); gap:12px; margin-bottom:20px; }
        .service-option { 
            background:#f8f9fa; 
            border:2px solid #e0e0e0; 
            border-radius:14px; 
            padding:12px 8px; 
            text-align:center; 
            cursor:pointer; 
            transition:0.2s; 
        }
        .service-option:hover { border-color:#4ecdc4; background:#e6f7f5; }
        .service-option.selected { border-color:#4ecdc4; background:#e6f7f5; }
        .service-option i { font-size:1.3rem; color:#4ecdc4; margin-bottom:5px; display:block; }
        .service-option span { font-size:0.7rem; font-weight:600; color:#333; }
        
        /* Buttons */
        .btn-save { 
            background:linear-gradient(45deg,#ff6b6b,#4ecdc4); 
            border:none; 
            color:white; 
            padding:10px 25px; 
            border-radius:50px; 
            font-weight:600; 
            font-size:0.85rem; 
            cursor:pointer; 
            width:100%;
        }
        .btn-save:hover { transform:translateY(-2px); box-shadow:0 8px 20px rgba(255,107,107,0.2); }
        
        /* Stage Flow */
        .stage-flow { display:flex; align-items:center; flex-wrap:wrap; justify-content:center; gap:5px; }
        .stage-item { 
            flex:1; 
            text-align:center; 
            padding:12px 8px; 
            background:#f8f9fa; 
            border:2px solid #e0e0e0; 
            border-radius:14px; 
            min-width:90px; 
        }
        .stage-arrow { color:#ccc; font-size:1rem; }
        .stage-emoji { font-size:1.3rem; display:block; margin-bottom:3px; }
        .stage-name { font-size:0.7rem; font-weight:600; color:#333; }
        .stage-pct { font-size:0.7rem; font-weight:700; color:#4ecdc4; margin-top:3px; }
        
        /* Stats Row */
        .stats-row { display:grid; grid-template-columns:repeat(auto-fit, minmax(140px, 1fr)); gap:12px; margin-bottom:25px; }
        .stat-card { background:#ffffff; border-radius:16px; padding:15px 12px; text-align:center; box-shadow:0 10px 30px rgba(0,0,0,0.05); cursor:pointer; }
        .stat-icon { width:38px; height:38px; background:linear-gradient(45deg,rgba(255,107,107,0.1),rgba(78,205,196,0.1)); border-radius:12px; display:flex; align-items:center; justify-content:center; margin:0 auto 8px; }
        .stat-icon i { font-size:1rem; background:linear-gradient(45deg,#ff6b6b,#4ecdc4); -webkit-background-clip:text; -webkit-text-fill-color:transparent; }
        .stat-num { font-size:1.4rem; font-weight:700; color:#333; line-height:1; }
        .stat-lbl { font-size:0.65rem; color:#999; margin-top:4px; }
        
        /* Jobs Grid */
        .jobs-grid { display:grid; grid-template-columns:repeat(auto-fill, minmax(320px, 1fr)); gap:18px; }
        .job-card { background:#ffffff; border-radius:16px; padding:18px; box-shadow:0 10px 30px rgba(0,0,0,0.05); }
        .job-top { display:flex; justify-content:space-between; align-items:center; margin-bottom:12px; flex-wrap:wrap; gap:8px; }
        .job-bill { font-size:0.8rem; font-weight:700; color:#4ecdc4; background:#e6f7f5; padding:4px 10px; border-radius:8px; }
        .stage-badge { font-size:0.65rem; font-weight:600; padding:4px 10px; border-radius:50px; }
        .badge-jobcard { background:#fff9e6; color:#d4a017; }
        .badge-repair { background:#e8f4fd; color:#2980b9; }
        .badge-wash { background:#e6f7f5; color:#2a9d8f; }
        .badge-ready { background:#fff0f0; color:#ff6b6b; }
        .job-info { background:#f8f9fa; border-radius:10px; padding:10px; margin:10px 0; }
        .info-row { display:flex; justify-content:space-between; font-size:0.75rem; margin-bottom:4px; flex-wrap:wrap; gap:5px; }
        .progress-wrap { background:#f0f2f5; border-radius:50px; height:5px; margin:10px 0; overflow:hidden; }
        .progress-fill { background:linear-gradient(45deg,#ff6b6b,#4ecdc4); height:100%; border-radius:50px; }
        .job-bottom { display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; }
        .job-pct { font-size:0.7rem; color:#999; }
        .btn-update { background:transparent; color:#4ecdc4; border:1px solid #4ecdc4; padding:5px 14px; border-radius:50px; font-size:0.7rem; font-weight:600; cursor:pointer; }
        
        /* Mini Stage Flow */
        .mini-stage-flow { display:flex; align-items:center; justify-content:center; gap:0; margin:10px 0; padding:8px; background:#f8fafc; border-radius:12px; flex-wrap:wrap; }
        .mini-stage { text-align:center; flex:1; min-width:40px; }
        .mini-stage-circle { width:28px; height:28px; border-radius:50%; display:flex; align-items:center; justify-content:center; font-size:0.7rem; margin:0 auto 3px; border:2px solid #e0e0e0; background:#f8f9fa; position:relative; }
        .mini-stage-circle.done { background:#e6f7f5; border-color:#4ecdc4; }
        .mini-stage-circle.active { background:linear-gradient(45deg,rgba(255,107,107,0.15),rgba(78,205,196,0.15)); border-color:#4ecdc4; animation: pulse 1.5s infinite; }
        .mini-stage-circle.active::after { content:''; position:absolute; top:-3px; right:-3px; width:8px; height:8px; background:#4ecdc4; border-radius:50%; border:2px solid white; animation: blink 1.2s infinite; }
        @keyframes pulse { 0%,100% { box-shadow:0 0 0 0 rgba(78,205,196,0.4); } 50% { box-shadow:0 0 0 5px rgba(78,205,196,0); } }
        @keyframes blink { 0%,100% { opacity:1; } 50% { opacity:0.3; } }
        .mini-stage-label { font-size:0.5rem; font-weight:600; color:#aaa; }
        .mini-stage-label.active-label { color:#4ecdc4; }
        .mini-stage-label.done-label { color:#4ecdc4; }
        .mini-arrow { color:#e0e0e0; font-size:0.55rem; margin-bottom:12px; }
        
        /* Profile Grid */
        .profile-grid { display:grid; grid-template-columns:repeat(4,1fr); gap:10px; margin-top:15px; }
        .profile-item { background:#f8f9fa; border:1px solid #e0e0e0; border-radius:10px; padding:10px; }
        .profile-label { font-size:0.65rem; font-weight:600; color:#999; margin-bottom:3px; }
        .profile-value { font-size:0.8rem; font-weight:600; color:#333; }
        .hidden-card { display:none; }
        .hidden-card.show { display:block; }
        
        .filter-row { display:flex; gap:8px; margin-bottom:20px; flex-wrap:wrap; }
        .filter-btn { padding:6px 15px; border:1px solid #e0e0e0; border-radius:50px; font-size:0.75rem; background:white; cursor:pointer; }
        .filter-btn.active { background:linear-gradient(45deg,#ff6b6b,#4ecdc4); color:white; border-color:transparent; }
        
        .section-header { display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; flex-wrap:wrap; gap:10px; }
        .section-title { font-size:1rem; font-weight:600; color:#333; display:flex; align-items:center; gap:8px; }
        .empty-state { text-align:center; padding:40px; background:white; border-radius:16px; }
        
        /* Responsive */
        @media (max-width: 768px) {
            .navbar { flex-direction:column; gap:10px; padding:0.8rem 3%; }
            .nav-links { justify-content:center; width:100%; }
            .main-container { padding:130px 3% 40px; }
            .service-grid { grid-template-columns:repeat(2,1fr); }
            .stats-row { grid-template-columns:repeat(2,1fr); }
            .profile-grid { grid-template-columns:repeat(2,1fr); }
            .stage-flow { flex-direction:column; }
            .stage-arrow { display:none; }
            .stage-item { width:100%; }
            .jobs-grid { grid-template-columns:1fr; }
            .search-wrapper { flex-direction:column; }
            .btn-find { width:100%; text-align:center; }
        }
        @media (max-width: 576px) {
            .stats-row { grid-template-columns:1fr; }
            .service-grid { grid-template-columns:1fr; }
            .profile-grid { grid-template-columns:1fr; }
        }
    </style>
</head>
<body>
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

    <div class="main-container">
        <% if(message != null) { boolean isError = message.startsWith("ERROR"); %>
        <div class="container">
            <div class="<%= isError ? "alert-error-custom" : "alert-success-custom" %>">
                <i class="fas <%= isError ? "fa-exclamation-circle" : "fa-check-circle" %>"></i>
                <%= message %>
            </div>
        </div>
        <% } %>

        <!-- SEARCH SECTION - VISIBLE -->
        <div class="container">
            <div class="form-card">
                <h5><i class="fas fa-search"></i> Find Customer</h5>
                <div class="search-wrapper">
                    <div class="search-input-wrapper">
                        <input type="text" id="searchInput" placeholder="Search by bike number or phone number...">
                    </div>
                    <button class="btn-find" onclick="searchCustomer()"><i class="fas fa-search me-1"></i> Find</button>
                </div>
                <div class="hidden-card" id="customerCard">
                    <div class="profile-grid" id="customerDetails"></div>
                </div>
            </div>
        </div>

        <!-- CREATE JOB CARD -->
        <div class="container">
            <div class="form-card">
                <h5><i class="fas fa-plus-circle"></i> Create New Job Card</h5>
                <div class="mb-3">
                    <label class="form-label"><i class="fas fa-user me-1"></i> Select Customer</label>
                    <select class="form-select-custom" id="customerSelect" onchange="selectCustomer(this)">
                        <option value="">-- Choose Customer --</option>
                        <% for(Map<String, Object> cust : customersList) { %>
                        <option value="<%= cust.get("id") %>" data-name="<%= cust.get("name") %>" data-phone="<%= cust.get("phone") %>" data-bike="<%= cust.get("bikeNumber") %>" data-model="<%= cust.get("bikeModel") %>">
                            <%= cust.get("name") %> — <%= cust.get("bikeNumber") %>
                        </option>
                        <% } %>
                    </select>
                </div>
                <div class="mb-3">
                    <label class="form-label"><i class="fas fa-cog me-1"></i> Service Type</label>
                    <div class="service-grid">
                        <div class="service-option <%= "wash".equals(shopType)?"selected":"" %>" onclick="selectService('wash',this)"><i class="fas fa-tint"></i><span>Water Wash</span></div>
                        <div class="service-option <%= "repair".equals(shopType)?"selected":"" %>" onclick="selectService('repair',this)"><i class="fas fa-wrench"></i><span>Only Repair</span></div>
                        <div class="service-option <%= "both".equals(shopType)?"selected":"" %>" onclick="selectService('both',this)"><i class="fas fa-tools"></i><span>Repair + Wash</span></div>
                        <div class="service-option <%= "general".equals(shopType)?"selected":"" %>" onclick="selectService('general',this)"><i class="fas fa-cog"></i><span>General Service</span></div>
                    </div>
                </div>
                <form action="bikeStatus" method="post" id="createJobForm">
                    <input type="hidden" name="action" value="createJob">
                    <input type="hidden" name="customerId" id="selectedCustomerId">
                    <input type="hidden" name="serviceType" id="selectedServiceType" value="Water Wash">
                    <button type="button" class="btn-save" onclick="submitJobCard()"><i class="fas fa-plus-circle me-2"></i> CREATE JOB CARD</button>
                </form>
            </div>
        </div>

        <!-- STAGE FLOW -->
        <div class="container">
            <div class="form-card">
                <h5><i class="fas fa-route"></i> Service Stages & Progress</h5>
                <div class="stage-flow" id="stageFlow"></div>
            </div>
        </div>

        <!-- STATS -->
        <div class="container">
            <div class="stats-row">
                <div class="stat-card"><div class="stat-icon"><i class="fas fa-motorcycle"></i></div><div class="stat-num"><%= jobsList.size() %></div><div class="stat-lbl">Total Active</div></div>
                <div class="stat-card"><div class="stat-icon"><i class="fas fa-file-alt"></i></div><div class="stat-num"><% int jc=0; for(Map<String,Object> j:jobsList){ if("JOB_CARD".equals(j.get("currentStage"))) jc++; } %><%= jc %></div><div class="stat-lbl">Job Card</div></div>
                <div class="stat-card"><div class="stat-icon"><i class="fas fa-wrench"></i></div><div class="stat-num"><% int rc=0; for(Map<String,Object> j:jobsList){ String s=(String)j.get("currentStage"); if(s!=null&&(s.contains("REPAIR")||s.contains("INSPECTION")||s.contains("SERVICING"))) rc++; } %><%= rc %></div><div class="stat-lbl">Repair</div></div>
                <div class="stat-card"><div class="stat-icon"><i class="fas fa-soap"></i></div><div class="stat-num"><% int wc=0; for(Map<String,Object> j:jobsList){ String s=(String)j.get("currentStage"); if(s!=null&&(s.contains("WASH")||s.contains("WATER")||s.contains("DRYING"))) wc++; } %><%= wc %></div><div class="stat-lbl">Washing</div></div>
                <div class="stat-card"><div class="stat-icon"><i class="fas fa-check-circle"></i></div><div class="stat-num"><% int rdy=0; for(Map<String,Object> j:jobsList){ if("READY".equals(j.get("currentStage"))) rdy++; } %><%= rdy %></div><div class="stat-lbl">Ready</div></div>
            </div>
        </div>

        <!-- JOBS -->
        <div class="container">
            <div class="section-header">
                <div class="section-title"><i class="fas fa-tasks"></i> Current Service Jobs</div>
                <div class="filter-row">
                    <button class="filter-btn active" onclick="filterJobs('all',this)">All</button>
                    <button class="filter-btn" onclick="filterJobs('job card',this)">Job Card</button>
                    <button class="filter-btn" onclick="filterJobs('repair',this)">Repair</button>
                    <button class="filter-btn" onclick="filterJobs('wash',this)">Wash</button>
                    <button class="filter-btn" onclick="filterJobs('ready',this)">Ready</button>
                </div>
            </div>

            <div class="jobs-grid" id="jobsContainer">
                <% if(jobsList.isEmpty()) { %>
                <div class="empty-state">
                    <i class="fas fa-tools"></i><h5>No Jobs Found</h5><p>Create a new job card to get started</p>
                </div>
                <% } else {
                    for(Map<String, Object> job : jobsList) {
                        String currentStage = (String)job.get("currentStage");
                        String stageBadge = "badge-jobcard";
                        if(currentStage != null) {
                            if(currentStage.contains("REPAIR")||currentStage.contains("INSPECTION")||currentStage.contains("SERVICING")) stageBadge="badge-repair";
                            else if(currentStage.contains("WASH")||currentStage.contains("WATER")||currentStage.contains("DRYING")) stageBadge="badge-wash";
                            else if("READY".equals(currentStage)) stageBadge="badge-ready";
                        }
                        String st = (String)job.get("serviceType");
                        String stKey = "wash";
                        if(st != null) {
                            if(st.equals("Only Repair")) stKey="repair";
                            else if(st.equals("Repair + Wash")) stKey="both";
                            else if(st.equals("General Service")) stKey="general";
                        }

                        String[] miniStages, miniIcons;
                        if(stKey.equals("repair")) {
                            miniStages=new String[]{"JOB_CARD","INSPECTION","REPAIR","READY"};
                            miniIcons =new String[]{"📋","🔍","⚙️","✅"};
                        } else if(stKey.equals("both")) {
                            miniStages=new String[]{"JOB_CARD","REPAIR","WASH","DRYING","READY"};
                            miniIcons =new String[]{"📋","⚙️","🧼","🧽","✅"};
                        } else if(stKey.equals("general")) {
                            miniStages=new String[]{"JOB_CARD","SERVICING","WASH","DRYING","READY"};
                            miniIcons =new String[]{"📋","⚙️","🧼","🧽","✅"};
                        } else {
                            miniStages=new String[]{"JOB_CARD","WATER_WASH","DRYING","READY"};
                            miniIcons =new String[]{"📋","💧","🧽","✅"};
                        }

                        int curIdx = 0;
                        for(int mi=0;mi<miniStages.length;mi++){
                            if(miniStages[mi].equals(currentStage)){curIdx=mi;break;}
                        }
                %>
                <div class="job-card" id="job-<%= job.get("id") %>">
                    <div class="job-top">
                        <span class="job-bill"><%= job.get("billNo") %></span>
                        <span class="stage-badge <%= stageBadge %>"><%= currentStage != null ? currentStage.replace("_"," ") : "" %></span>
                    </div>
                    <div style="margin-bottom:8px;">
                        <div class="job-name"><i class="fas fa-user-circle me-1" style="color:#4ecdc4"></i><%= job.get("customerName") %></div>
                        <div class="job-phone"><i class="fas fa-phone-alt me-1"></i><%= job.get("phone") %></div>
                    </div>
                    <div class="job-info">
                        <div class="info-row"><span class="info-key">Bike No.</span><span class="info-val"><%= job.get("bikeNumber") %></span></div>
                        <div class="info-row"><span class="info-key">Model</span><span class="info-val"><%= job.get("bikeModel") %></span></div>
                        <div class="info-row"><span class="info-key">Service</span><span class="info-val"><%= job.get("serviceType") %></span></div>
                    </div>

                    <div class="mini-stage-flow">
                        <% for(int mi=0; mi<miniStages.length; mi++) {
                            String circleClass = mi < curIdx ? "done" : mi == curIdx ? "active" : "pending";
                            String labelClass  = mi < curIdx ? "done-label" : mi == curIdx ? "active-label" : "";
                            String arrowClass  = mi < curIdx ? "done-arrow" : "";
                            String shortName   = miniStages[mi].replace("_"," ").replace("WATER WASH","WASH").replace("JOB CARD","JOB");
                        %>
                        <div class="mini-stage">
                            <div class="mini-stage-circle <%= circleClass %>"><%= miniIcons[mi] %></div>
                            <div class="mini-stage-label <%= labelClass %>"><%= shortName %></div>
                        </div>
                        <% if(mi < miniStages.length-1) { %>
                        <div class="mini-arrow <%= arrowClass %>"><i class="fas fa-chevron-right"></i></div>
                        <% } %>
                        <% } %>
                    </div>

                    <div class="progress-wrap">
                        <div class="progress-fill" style="width:<%= job.get("percentage") %>%"></div>
                    </div>
                    <div class="job-bottom">
                        <span class="job-pct"><%= job.get("percentage") %>% Complete</span>
                        <button class="btn-update" onclick="openUpdateModal(<%= job.get("id") %>,'<%= currentStage %>','<%= job.get("mechanicNotes")!=null?job.get("mechanicNotes").toString().replace("'","\\'"):"" %>','<%= stKey %>')">
                            <i class="fas fa-edit"></i> Update
                        </button>
                    </div>
                </div>
                <% }} %>
            </div>
        </div>
    </div>

    <!-- UPDATE MODAL -->
    <div class="modal fade" id="updateModal" tabindex="-1">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-edit me-2" style="color:#4ecdc4"></i>Update Service Status</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body" style="padding:20px;">
                    <input type="hidden" id="updateServiceId">
                    <div class="mb-3">
                        <label class="form-label">Current Stage</label>
                        <div class="current-stage-box" id="currentStageDisplay"></div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Select New Stage</label>
                        <div class="modal-stage-grid" id="modalStageFlow"></div>
                    </div>
                    <div>
                        <label class="form-label">Mechanic Notes</label>
                        <textarea class="form-control" id="notesInput" rows="3" placeholder="Enter work details..."></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button class="btn-reset" data-bs-dismiss="modal">Cancel</button>
                    <button class="btn-save" onclick="updateStatus()">Update</button>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        var customers = [
            <% for(Map<String, Object> cust : customersList) { %>
            { id: <%= cust.get("id") %>, name: "<%= cust.get("name") %>", phone: "<%= cust.get("phone") %>", bikeNumber: "<%= cust.get("bikeNumber") %>", bikeModel: "<%= cust.get("bikeModel") %>" },
            <% } %>
        ];

        var stageTemplates = {
            wash:    [ {icon:"📋",name:"Job Card",  percent:10, value:"JOB_CARD",  note:"Job Card created"},
                       {icon:"💧",name:"Water Wash",percent:50, value:"WATER_WASH",note:"Water wash in progress"},
                       {icon:"🧽",name:"Drying",    percent:80, value:"DRYING",    note:"Drying process"},
                       {icon:"✅",name:"Ready",     percent:100,value:"READY",     note:"Service completed"} ],
            repair:  [ {icon:"📋",name:"Job Card",  percent:10, value:"JOB_CARD",  note:"Job Card created"},
                       {icon:"🔍",name:"Inspection",percent:30, value:"INSPECTION",note:"Inspection in progress"},
                       {icon:"⚙️",name:"Repair",    percent:70, value:"REPAIR",    note:"Repair work in progress"},
                       {icon:"✅",name:"Ready",     percent:100,value:"READY",     note:"Service completed"} ],
            both:    [ {icon:"📋",name:"Job Card",percent:5,  value:"JOB_CARD",note:"Job Card created"},
                       {icon:"⚙️",name:"Repair",  percent:40, value:"REPAIR",  note:"Repair work in progress"},
                       {icon:"🧼",name:"Wash",    percent:70, value:"WASH",    note:"Washing in progress"},
                       {icon:"🧽",name:"Drying",  percent:85, value:"DRYING",  note:"Drying process"},
                       {icon:"✅",name:"Ready",   percent:100,value:"READY",   note:"Service completed"} ],
            general: [ {icon:"📋",name:"Job Card", percent:5,  value:"JOB_CARD", note:"Job Card created"},
                       {icon:"⚙️",name:"Servicing",percent:50, value:"SERVICING",note:"Servicing in progress"},
                       {icon:"🧼",name:"Wash",     percent:75, value:"WASH",     note:"Washing in progress"},
                       {icon:"🧽",name:"Drying",   percent:85, value:"DRYING",   note:"Drying process"},
                       {icon:"✅",name:"Ready",    percent:100,value:"READY",    note:"Service completed"} ]
        };

        var currentCustomer=null, currentShopType='<%= shopType %>', selectedStage=null, modalInstance=null;

        window.onload = function() { updateStageFlow(currentShopType); };

        function searchCustomer() {
            var term=document.getElementById('searchInput').value.toLowerCase().trim();
            var card=document.getElementById('customerCard'), details=document.getElementById('customerDetails');
            if(!term){card.classList.remove('show');return;}
            var found=null;
            for(var i=0;i<customers.length;i++){
                if(customers[i].phone.includes(term)||customers[i].bikeNumber.toLowerCase().includes(term)){found=customers[i];break;}
            }
            if(found){
                currentCustomer=found;
                details.innerHTML='<div class="profile-item"><div class="profile-label">Name</div><div class="profile-value">'+found.name+'</div></div>'+
                    '<div class="profile-item"><div class="profile-label">Phone</div><div class="profile-value">'+found.phone+'</div></div>'+
                    '<div class="profile-item"><div class="profile-label">Bike No.</div><div class="profile-value">'+found.bikeNumber+'</div></div>'+
                    '<div class="profile-item"><div class="profile-label">Model</div><div class="profile-value">'+found.bikeModel+'</div></div>';
                card.classList.add('show');
                var sel=document.getElementById('customerSelect');
                for(var i=0;i<sel.options.length;i++){if(sel.options[i].value==found.id){sel.selectedIndex=i;break;}}
            } else {
                details.innerHTML='<div class="profile-item" style="grid-column:1/-1;text-align:center;color:#999">No customer found</div>';
                card.classList.add('show');
            }
        }

        function selectCustomer(select) {
            var sel=select.options[select.selectedIndex];
            if(sel.value){
                currentCustomer={id:sel.value,name:sel.dataset.name,phone:sel.dataset.phone,bikeNumber:sel.dataset.bike,bikeModel:sel.dataset.model};
                document.getElementById('customerDetails').innerHTML=
                    '<div class="profile-item"><div class="profile-label">Name</div><div class="profile-value">'+currentCustomer.name+'</div></div>'+
                    '<div class="profile-item"><div class="profile-label">Phone</div><div class="profile-value">'+currentCustomer.phone+'</div></div>'+
                    '<div class="profile-item"><div class="profile-label">Bike No.</div><div class="profile-value">'+currentCustomer.bikeNumber+'</div></div>'+
                    '<div class="profile-item"><div class="profile-label">Model</div><div class="profile-value">'+currentCustomer.bikeModel+'</div></div>';
                document.getElementById('customerCard').classList.add('show');
            }
        }

        function selectService(type,element){
            document.querySelectorAll('.service-option').forEach(function(c){c.classList.remove('selected');});
            element.classList.add('selected'); currentShopType=type;
            var names={wash:"Water Wash",repair:"Only Repair",both:"Repair + Wash",general:"General Service"};
            document.getElementById('selectedServiceType').value=names[type];
            updateStageFlow(type);
        }

        function updateStageFlow(type){
            var stages=stageTemplates[type], html='';
            for(var i=0;i<stages.length;i++){
                if(i>0) html+='<div class="stage-arrow"><i class="fas fa-chevron-right"></i></div>';
                html+='<div class="stage-item"><span class="stage-emoji">'+stages[i].icon+'</span><div class="stage-name">'+stages[i].name+'</div><div class="stage-pct">'+stages[i].percent+'%</div></div>';
            }
            document.getElementById('stageFlow').innerHTML=html;
        }

        function submitJobCard(){
            var dropdown=document.getElementById('customerSelect');
            if(dropdown&&dropdown.value&&!currentCustomer){var sel=dropdown.options[dropdown.selectedIndex];currentCustomer={id:sel.value,name:sel.dataset.name,phone:sel.dataset.phone,bikeNumber:sel.dataset.bike,bikeModel:sel.dataset.model};}
            if(!currentCustomer||!currentCustomer.id){alert('Please select a customer first!');return;}
            document.getElementById('selectedCustomerId').value=currentCustomer.id;
            document.getElementById('createJobForm').submit();
        }

        function filterJobs(filter,btn){
            document.querySelectorAll('.filter-btn').forEach(function(b){b.classList.remove('active');}); btn.classList.add('active');
            document.querySelectorAll('.job-card').forEach(function(job){
                if(filter==='all'){job.style.display='block';return;}
                var stage=job.querySelector('.stage-badge').innerText.trim().toLowerCase();
                job.style.display=stage.includes(filter)?'block':'none';
            });
        }

        function openUpdateModal(id,currentStage,notes,serviceTypeKey){
            document.getElementById('updateServiceId').value=id;
            document.getElementById('notesInput').value=notes||'';
            selectedStage=null;
            var stages=stageTemplates[serviceTypeKey]||stageTemplates[currentShopType];
            var current=stages[0];
            for(var i=0;i<stages.length;i++){if(stages[i].value===currentStage){current=stages[i];break;}}
            document.getElementById('currentStageDisplay').innerHTML=
                '<span style="font-size:1.3rem">'+current.icon+'</span>'+
                '<div><strong>'+current.name+'</strong><br><small style="color:#4ecdc4">'+current.percent+'% Complete</small></div>';
            var html='';
            for(var j=0;j<stages.length;j++){
                var s=stages[j], isSel=(s.value===currentStage)?'selected':'';
                html+='<div class="modal-stage-item '+isSel+'" onclick="selectModalStage(\''+s.value+'\',event)"><span class="emoji">'+s.icon+'</span><div class="sname">'+s.name+'</div><div class="spct">'+s.percent+'%</div></div>';
            }
            document.getElementById('modalStageFlow').innerHTML=html;
            selectedStage=currentStage;
            modalInstance=new bootstrap.Modal(document.getElementById('updateModal'));
            modalInstance.show();
        }

        function selectModalStage(stage,event){
            selectedStage=stage;
            document.querySelectorAll('.modal-stage-item').forEach(function(i){i.classList.remove('selected');});
            if(event&&event.currentTarget) event.currentTarget.classList.add('selected');
            var stages=stageTemplates[currentShopType];
            for(var i=0;i<stages.length;i++){if(stages[i].value===stage){document.getElementById('notesInput').value=stages[i].note;break;}}
        }

        function updateStatus(){
            var id=document.getElementById('updateServiceId').value, stage=selectedStage, notes=document.getElementById('notesInput').value;
            if(!stage){alert('Select a stage!');return;}
            fetch('bikeStatus',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=updateStage&serviceId='+id+'&newStage='+stage+'&notes='+encodeURIComponent(notes)})
            .then(function(r){return r.json();})
            .then(function(data){if(data.success){if(modalInstance)modalInstance.hide();location.reload();}else{alert('Error: '+(data.message||'Unknown error'));}})
            .catch(function(){alert('Network error. Please try again.');});
        }

        document.addEventListener('DOMContentLoaded',function(){
            document.getElementById('searchInput').addEventListener('keypress',function(e){if(e.key==='Enter')searchCustomer();});
        });
    </script>
</body>
</html>