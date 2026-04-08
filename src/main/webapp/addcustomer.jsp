 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.bike.util.DBConnection" %>
<%
    Integer ownerId = (Integer) session.getAttribute("userID");
    if (ownerId == null) { response.sendRedirect("login.jsp"); return; }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add Customer - BikeCare</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }
        body { background:#f0f2f5; color:#333; min-height:100vh; }

        /* ── Navbar ── */
        .navbar { background:#fff; padding:0.8rem 4%; position:fixed; width:100%; top:0; z-index:1000; display:flex; justify-content:space-between; align-items:center; border-bottom:1px solid #e0e0e0; box-shadow:0 2px 10px rgba(0,0,0,0.05); }
        .logo { display:flex; align-items:center; gap:8px; font-size:1.5rem; font-weight:700; background:linear-gradient(45deg,#ff6b6b,#4ecdc4); -webkit-background-clip:text; -webkit-text-fill-color:transparent; text-decoration:none; }
        .nav-links { display:flex; align-items:center; gap:12px; }
        .nav-links a { color:#555; text-decoration:none; padding:6px 12px; transition:0.3s; font-weight:500; font-size:0.875rem; }
        .nav-links a:hover { color:#4ecdc4; }
        .user-info { display:flex; align-items:center; gap:10px; padding:5px 12px; background:#f8f9fa; border-radius:50px; border:1px solid #e0e0e0; }
        .user-info span { color:#4ecdc4; font-weight:600; font-size:0.82rem; }
        .logout-btn { color:#ff6b6b; padding:4px 12px; border-left:1px solid #e0e0e0; text-decoration:none; font-weight:500; font-size:0.82rem; }

        /* ── Main ── */
        .main-container { padding:80px 4% 100px; min-height:100vh; }

        /* ── Cards ── */
        .form-card { background:#fff; border-radius:18px; padding:28px; margin-bottom:24px; box-shadow:0 8px 24px rgba(0,0,0,0.05); }
        .form-card h5 { color:#333; font-weight:600; margin-bottom:22px; font-size:1.1rem; }
        .form-card h5 i { color:#4ecdc4; margin-right:8px; }

        /* ── Form ── */
        .form-label { color:#555; font-weight:500; font-size:0.85rem; margin-bottom:6px; }
        .form-control { background:#f8f9fa; border:1px solid #e0e0e0; color:#333; padding:11px 14px; border-radius:10px; font-family:'Poppins',sans-serif; font-size:0.9rem; }
        .form-control:focus { border-color:#4ecdc4; box-shadow:0 0 0 3px rgba(78,205,196,0.1); outline:none; }

        /* ── Buttons ── */
        .btn-save { background:linear-gradient(45deg,#ff6b6b,#4ecdc4); border:none; color:white; padding:11px 30px; border-radius:50px; font-weight:600; transition:0.3s; font-size:0.9rem; cursor:pointer; }
        .btn-save:hover { transform:translateY(-2px); box-shadow:0 6px 16px rgba(255,107,107,0.25); }
        .btn-reset { background:transparent; border:2px solid #4ecdc4; color:#4ecdc4; padding:11px 30px; border-radius:50px; font-weight:600; transition:0.3s; font-size:0.9rem; cursor:pointer; }
        .btn-reset:hover { background:#4ecdc4; color:white; }
        .btn-edit { background:transparent; border:1px solid #4ecdc4; color:#4ecdc4; padding:5px 11px; border-radius:7px; transition:0.3s; font-size:0.8rem; text-decoration:none; }
        .btn-edit:hover { background:#4ecdc4; color:white; }
        .btn-delete { background:transparent; border:1px solid #ff6b6b; color:#ff6b6b; padding:5px 11px; border-radius:7px; transition:0.3s; font-size:0.8rem; text-decoration:none; }
        .btn-delete:hover { background:#ff6b6b; color:white; }
        .btn-view { background:transparent; border:1px solid #4ecdc4; color:#4ecdc4; padding:7px 18px; border-radius:8px; transition:0.3s; text-decoration:none; font-size:0.85rem; }
        .btn-view:hover { background:#4ecdc4; color:white; }

        /* ── Table ── */
        .table { color:#333; margin-bottom:0; }
        .table thead th { background:#f8f9fa; color:#4ecdc4; border-bottom:2px solid #e0e0e0; font-weight:600; padding:12px 10px; font-size:0.82rem; white-space:nowrap; }
        .table td { color:#666; border-bottom:1px solid #f0f2f5; vertical-align:middle; padding:12px 10px; font-size:0.83rem; }
        .badge-cust { background:#e6f7f5; color:#4ecdc4; padding:4px 10px; border-radius:6px; font-size:0.72rem; font-weight:600; }
        .badge-active { background:#e6f7f5; color:#4ecdc4; padding:4px 10px; border-radius:6px; font-size:0.72rem; font-weight:600; }
        .badge-nologin { background:#fff9e6; color:#d4a017; padding:4px 10px; border-radius:6px; font-size:0.72rem; font-weight:600; }
        .action-buttons { display:flex; gap:6px; }

        /* ── Mobile Card View (replaces table on small screens) ── */
        .customer-mobile-card { background:#f8fafc; border-radius:12px; padding:14px; margin-bottom:10px; border:1px solid #edf2f7; display:none; }
        .cmobile-header { display:flex; justify-content:space-between; align-items:center; margin-bottom:8px; }
        .cmobile-name { font-size:0.9rem; font-weight:700; color:#1e293b; }
        .cmobile-row { display:flex; gap:6px; margin-bottom:4px; font-size:0.78rem; color:#64748b; }
        .cmobile-label { font-weight:600; color:#94a3b8; min-width:70px; }

        /* ── Bottom Nav ── */
        .bottom-nav { display:none; position:fixed; bottom:0; left:0; right:0; background:white; border-top:1px solid #e0e0e0; z-index:1000; padding:6px 0; box-shadow:0 -2px 10px rgba(0,0,0,0.08); }
        .bottom-nav-items { display:flex; justify-content:space-around; }
        .bottom-nav-item { display:flex; flex-direction:column; align-items:center; gap:2px; text-decoration:none; color:#999; padding:6px 10px; }
        .bottom-nav-item i { font-size:1.1rem; }
        .bottom-nav-item span { font-size:0.58rem; font-weight:600; }
        .bottom-nav-item.active, .bottom-nav-item:hover { color:#4ecdc4; }

        /* ── RESPONSIVE ── */
        @media (max-width: 768px) {
            .main-container { padding:72px 14px 90px; }
            .form-card { padding:20px 16px; }
            .navbar { padding:0.7rem 4%; }
            .logo { font-size:1.3rem; }
            .nav-links .dashboard-link,.nav-links .add-link { display:none; }
            .user-info span { display:none; }
            .bottom-nav { display:block; }

            /* Form 1 col */
            .col-md-6 { flex:0 0 100%; max-width:100%; }

            /* Buttons full width on mobile */
            .btn-save, .btn-reset { width:100%; text-align:center; display:block; margin-bottom:8px; }
            .btn-reset { margin-left:0 !important; }

            /* Hide table, show mobile cards */
            .desktop-table { display:none; }
            .customer-mobile-card { display:block; }

            .form-card h5 { font-size:1rem; }
        }

        @media (max-width: 400px) {
            .main-container { padding:70px 10px 90px; }
        }
    </style>
</head>
<body>

    <!-- Navbar -->
    <nav class="navbar">
        <a href="index.jsp" class="logo"><i class="fas fa-motorcycle"></i><span>BikeCare</span></a>
        <div class="nav-links">
            <a href="ownerDashboard" class="dashboard-link">Dashboard</a>
            <a href="addcustomer.jsp" class="add-link">Add Customer</a>
            <div class="user-info">
                <span><i class="fas fa-user-circle"></i> ${sessionScope.userName} (OWNER)</span>
                <a href="LogoutServlet" class="logout-btn">Logout</a>
            </div>
        </div>
    </nav>

    <div class="main-container">

        <!-- Add Customer Form -->
        <div class="container-fluid mb-4">
            <div class="form-card">
                <h5><i class="fas fa-user-plus"></i> Add New Customer</h5>
                <form action="AddCustomerServlet" method="POST">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label">Customer Name *</label>
                            <input type="text" name="customerName" class="form-control" placeholder="Full Name" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Phone Number *</label>
                            <input type="tel" name="phone" class="form-control" placeholder="10 Digit Number" required inputmode="numeric">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Email Address</label>
                            <input type="email" name="email" class="form-control" placeholder="Email (Optional)">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Bike Model *</label>
                            <input type="text" name="bikeModel" class="form-control" placeholder="e.g. Pulsar 150" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Bike Number *</label>
                            <input type="text" name="bikeNumber" class="form-control" placeholder="TN-XX-XX-XXXX" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Service Date</label>
                            <input type="date" name="serviceDate" class="form-control" value="<%= new java.sql.Date(System.currentTimeMillis()) %>">
                        </div>
                    </div>
                    <div class="mt-4 d-flex gap-2 flex-wrap">
                        <button type="submit" class="btn-save"><i class="fas fa-save me-2"></i>Save Customer</button>
                        <button type="reset" class="btn-reset"><i class="fas fa-undo me-2"></i>Reset</button>
                    </div>
                </form>
            </div>
        </div>

        <!-- Customers Table -->
        <div class="container-fluid">
            <div class="form-card">
                <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
                    <h5 style="margin:0;"><i class="fas fa-users"></i> Existing Customers</h5>
                    <a href="viewAllCustomers.jsp" class="btn-view">View All</a>
                </div>

                <%
                    java.util.List<java.util.Map<String,String>> customers = new java.util.ArrayList<>();
                    try (Connection con = DBConnection.getConnection()) {
                        String query = "SELECT c.*, u.username, u.is_password_set " +
                                       "FROM customers c LEFT JOIN users u ON c.id = u.id " +
                                       "WHERE c.owner_id = ? ORDER BY c.id DESC LIMIT 5";
                        PreparedStatement ps = con.prepareStatement(query);
                        ps.setInt(1, ownerId);
                        ResultSet rs = ps.executeQuery();
                        while(rs.next()) {
                            java.util.Map<String,String> row = new java.util.LinkedHashMap<>();
                            row.put("id",           String.valueOf(rs.getInt("id")));
                            row.put("name",         rs.getString("name") != null ? rs.getString("name") : "");
                            row.put("phone",        rs.getString("phone") != null ? rs.getString("phone") : "");
                            row.put("bikeModel",    rs.getString("bike_model") != null ? rs.getString("bike_model") : "");
                            row.put("bikeNumber",   rs.getString("bike_number") != null ? rs.getString("bike_number") : "");
                            row.put("pwdSet",       String.valueOf(rs.getInt("is_password_set")));
                            customers.add(row);
                        }
                    } catch(Exception e) { e.printStackTrace(); }
                %>

                <!-- Desktop Table -->
                <div class="table-responsive desktop-table">
                    <table class="table align-middle">
                        <thead>
                            <tr>
                                <th>Customer ID</th>
                                <th>Customer Details</th>
                                <th>Bike Details</th>
                                <th>Account Status</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if(customers.isEmpty()) { %>
                            <tr><td colspan="5" class="text-center p-4" style="color:#aaa;">No customers found.</td></tr>
                            <% } else { for(java.util.Map<String,String> c : customers) { %>
                            <tr>
                                <td><span class="badge-cust">CUST-<%= c.get("id") %></span></td>
                                <td><strong><%= c.get("name") %></strong><br><small style="color:#aaa;"><%= c.get("phone") %></small></td>
                                <td><strong><%= c.get("bikeModel") %></strong><br><small style="color:#aaa;"><%= c.get("bikeNumber") %></small></td>
                                <td>
                                    <% if("1".equals(c.get("pwdSet"))) { %>
                                    <span class="badge-active">✅ Active</span>
                                    <% } else { %>
                                    <span class="badge-nologin">⏳ No Login</span>
                                    <% } %>
                                </td>
                                <td>
                                    <div class="action-buttons">
                                        <a href="editCustomer.jsp?id=<%= c.get("id") %>" class="btn-edit"><i class="fas fa-edit"></i></a>
                                        <a href="DeleteCustomerServlet?id=<%= c.get("id") %>" class="btn-delete" onclick="return confirm('Delete பண்றீங்களா?')"><i class="fas fa-trash"></i></a>
                                    </div>
                                </td>
                            </tr>
                            <% } } %>
                        </tbody>
                    </table>
                </div>

                <!-- Mobile Cards -->
                <% if(customers.isEmpty()) { %>
                <div class="customer-mobile-card" style="text-align:center;color:#aaa;">No customers found.</div>
                <% } else { for(java.util.Map<String,String> c : customers) { %>
                <div class="customer-mobile-card">
                    <div class="cmobile-header">
                        <div>
                            <div class="cmobile-name"><%= c.get("name") %></div>
                            <span class="badge-cust">CUST-<%= c.get("id") %></span>
                        </div>
                        <% if("1".equals(c.get("pwdSet"))) { %>
                        <span class="badge-active">✅ Active</span>
                        <% } else { %>
                        <span class="badge-nologin">⏳ No Login</span>
                        <% } %>
                    </div>
                    <div class="cmobile-row"><span class="cmobile-label">📞 Phone</span><span><%= c.get("phone") %></span></div>
                    <div class="cmobile-row"><span class="cmobile-label">🏍️ Model</span><span><%= c.get("bikeModel") %></span></div>
                    <div class="cmobile-row"><span class="cmobile-label">🔢 Bike No</span><span><%= c.get("bikeNumber") %></span></div>
                    <div class="action-buttons mt-2">
                        <a href="editCustomer.jsp?id=<%= c.get("id") %>" class="btn-edit"><i class="fas fa-edit me-1"></i>Edit</a>
                        <a href="DeleteCustomerServlet?id=<%= c.get("id") %>" class="btn-delete" onclick="return confirm('Delete பண்றீங்களா?')"><i class="fas fa-trash me-1"></i>Delete</a>
                    </div>
                </div>
                <% } } %>
            </div>
        </div>
    </div>

    <!-- Mobile Bottom Nav -->
    <nav class="bottom-nav">
        <div class="bottom-nav-items">
            <a href="ownerDashboard" class="bottom-nav-item"><i class="fas fa-home"></i><span>Home</span></a>
            <a href="bikeStatus" class="bottom-nav-item"><i class="fas fa-tools"></i><span>Status</span></a>
            <a href="addcustomer.jsp" class="bottom-nav-item active"><i class="fas fa-user-plus"></i><span>Customer</span></a>
            <a href="viewPayments" class="bottom-nav-item"><i class="fas fa-wallet"></i><span>Payments</span></a>
            <a href="settings" class="bottom-nav-item"><i class="fas fa-cog"></i><span>Settings</span></a>
        </div>
    </nav>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
 