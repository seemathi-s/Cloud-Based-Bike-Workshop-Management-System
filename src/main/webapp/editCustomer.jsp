 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.bike.util.DBConnection" %>
<%
    String id = request.getParameter("id");
    if(id == null) { 
        response.sendRedirect("addcustomer.jsp"); 
        return; 
    }
    
    String userName = (String) session.getAttribute("userName");
    Integer ownerId = (Integer) session.getAttribute("userID");
    
    if(ownerId == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String customerName = "", customerPhone = "", customerEmail = "", customerBikeModel = "", customerBikeNumber = "";
    int customerId = 0;
    
    try (Connection con = DBConnection.getConnection()) {
        String sql = "SELECT * FROM customers WHERE id = ? AND owner_id = ?";
        PreparedStatement ps = con.prepareStatement(sql);
        ps.setString(1, id);
        ps.setInt(2, ownerId);
        ResultSet rs = ps.executeQuery();

        if(rs.next()) {
            customerId = rs.getInt("id");
            customerName = rs.getString("name");
            customerPhone = rs.getString("phone");
            customerEmail = rs.getString("email") != null ? rs.getString("email") : "";
            customerBikeModel = rs.getString("bike_model");
            customerBikeNumber = rs.getString("bike_number");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=yes">
    <title>Edit Customer - BikeCare</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { 
            margin: 0; 
            padding: 0; 
            box-sizing: border-box; 
            font-family: 'Poppins', sans-serif; 
        }
        
        body { 
            background: #f0f2f5;
            color: #333; 
            min-height: 100vh;
        }

        /* ========== NAVBAR - RESPONSIVE ========== */
        .navbar {
            background: #ffffff;
            padding: 0.8rem 5%;
            position: fixed;
            width: 100%;
            top: 0;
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
            font-size: 1.4rem;
            font-weight: 700;
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            text-decoration: none;
        }
        
        .logo i { font-size: 1.3rem; }

        .nav-links {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }

        .nav-links a {
            color: #555;
            text-decoration: none;
            padding: 6px 12px;
            transition: 0.3s;
            font-weight: 500;
            font-size: 0.85rem;
        }

        .nav-links a:hover {
            color: #4ecdc4;
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 4px 12px;
            background: #f8f9fa;
            border-radius: 50px;
            border: 1px solid #e0e0e0;
        }

        .user-info span {
            color: #4ecdc4;
            font-weight: 600;
            font-size: 0.8rem;
        }

        .logout-btn {
            color: #ff6b6b;
            padding: 4px 10px;
            border-left: 1px solid #e0e0e0;
            text-decoration: none;
            font-weight: 500;
            font-size: 0.8rem;
        }

        .logout-btn:hover {
            color: #ff4757;
        }

        /* ========== MAIN CONTAINER ========== */
        .main-container {
            padding: 90px 5% 50px;
            background: #f0f2f5;
            min-height: 100vh;
        }

        /* ========== FORM CARD ========== */
        .form-card { 
            background: #ffffff;
            border-radius: 20px; 
            border: none;
            padding: 30px;
            max-width: 750px;
            margin: 0 auto;
            box-shadow: 0 10px 30px rgba(0,0,0,0.05);
        }

        .form-card h5 {
            color: #333;
            font-weight: 600;
            margin-bottom: 20px;
            font-size: 1.3rem;
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }

        .form-card h5 i {
            color: #4ecdc4;
            font-size: 1.3rem;
        }

        /* ========== INFO BADGE ========== */
        .info-badge {
            background: #f8f9fa;
            border-radius: 12px;
            padding: 12px 18px;
            margin-bottom: 25px;
            border-left: 4px solid #4ecdc4;
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }
        .info-badge i { color: #4ecdc4; font-size: 1.1rem; }
        .info-badge strong { color: #4ecdc4; }
        .info-badge p { margin: 0; color: #666; font-size: 0.85rem; }

        /* ========== FORM ELEMENTS ========== */
        .form-label {
            color: #555;
            font-weight: 500;
            font-size: 0.85rem;
            margin-bottom: 6px;
            display: block;
        }
        .form-label i {
            color: #4ecdc4;
            margin-right: 6px;
            width: 18px;
        }

        .form-control {
            background: #f8f9fa;
            border: 1px solid #e0e0e0;
            color: #333;
            padding: 10px 14px;
            border-radius: 10px;
            transition: 0.3s;
            width: 100%;
            font-size: 0.85rem;
        }

        .form-control:focus {
            background: #ffffff;
            border-color: #4ecdc4;
            box-shadow: 0 0 0 3px rgba(78, 205, 196, 0.1);
            outline: none;
        }

        /* ========== BUTTONS ========== */
        .btn-update {
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
            border: none;
            color: white;
            padding: 10px 28px;
            border-radius: 50px;
            font-weight: 600;
            transition: 0.3s;
            font-size: 0.85rem;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            cursor: pointer;
        }

        .btn-update:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(255, 107, 107, 0.2);
        }

        .btn-cancel {
            background: transparent;
            border: 2px solid #4ecdc4;
            color: #4ecdc4;
            padding: 10px 28px;
            border-radius: 50px;
            font-weight: 600;
            transition: 0.3s;
            font-size: 0.85rem;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }

        .btn-cancel:hover {
            background: #4ecdc4;
            color: white;
        }

        /* ========== ROW GRID ========== */
        .row {
            display: flex;
            flex-wrap: wrap;
            margin: 0 -12px;
        }
        .col-md-6, .col-md-12 {
            padding: 0 12px;
            margin-bottom: 18px;
        }
        .col-md-6 { width: 50%; }
        .col-md-12 { width: 100%; }
        
        .button-group {
            display: flex;
            gap: 15px;
            margin-top: 25px;
            flex-wrap: wrap;
        }

        /* ========== RESPONSIVE BREAKPOINTS ========== */
        @media (max-width: 768px) {
            .navbar {
                flex-direction: column;
                text-align: center;
                padding: 0.8rem 3%;
            }
            .nav-links {
                justify-content: center;
                width: 100%;
            }
            .main-container {
                padding: 120px 3% 40px;
            }
            .form-card {
                padding: 20px;
            }
            .form-card h5 {
                font-size: 1.1rem;
            }
            .col-md-6 {
                width: 100%;
            }
            .info-badge {
                padding: 10px 15px;
            }
            .info-badge p {
                font-size: 0.75rem;
            }
            .button-group {
                flex-direction: column;
            }
            .btn-update, .btn-cancel {
                width: 100%;
                justify-content: center;
                padding: 10px 20px;
            }
        }
        
        @media (max-width: 576px) {
            .form-card {
                padding: 18px;
            }
            .form-card h5 {
                font-size: 1rem;
            }
            .form-label {
                font-size: 0.75rem;
            }
            .form-control {
                padding: 8px 12px;
                font-size: 0.8rem;
            }
            .info-badge {
                flex-direction: column;
                align-items: flex-start;
            }
        }
        
        @media (max-width: 380px) {
            .main-container {
                padding: 110px 2% 30px;
            }
            .form-card {
                padding: 15px;
            }
        }
    </style>
</head>
<body>

    <!-- Navbar -->
    <nav class="navbar">
        <a href="index.jsp" class="logo"><i class="fas fa-motorcycle"></i><span>BikeCare</span></a>
        <div class="nav-links">
            <a href="ownerDashboard"><i class="fas fa-tachometer-alt me-1"></i> Dashboard</a>
            <a href="addcustomer.jsp"><i class="fas fa-user-plus me-1"></i> Add Customer</a>
            <div class="user-info">
                <span><i class="fas fa-user-circle"></i> <%= userName %> (OWNER)</span>
                <a href="LogoutServlet" class="logout-btn"><i class="fas fa-sign-out-alt me-1"></i> Logout</a>
            </div>
        </div>
    </nav>

    <!-- Main Container -->
    <div class="main-container">
        <div class="form-card">
            <h5>
                <i class="fas fa-edit"></i> 
                Edit Customer Details
            </h5>
            
            <!-- Customer ID Badge -->
            <div class="info-badge">
                <i class="fas fa-id-card"></i>
                <p><strong>Customer ID:</strong> CUST-<%= customerId %></p>
            </div>
            
            <form action="UpdateCustomerServlet" method="POST">
                <input type="hidden" name="id" value="<%= customerId %>">
                
                <div class="row">
                    <div class="col-md-6">
                        <label class="form-label"><i class="fas fa-user"></i> Customer Name</label>
                        <input type="text" name="name" value="<%= customerName %>" class="form-control" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label"><i class="fas fa-phone"></i> Phone Number</label>
                        <input type="tel" name="phone" value="<%= customerPhone %>" class="form-control" required pattern="[0-9]{10}" title="Enter 10 digit mobile number">
                    </div>
                    <div class="col-md-12">
                        <label class="form-label"><i class="fas fa-envelope"></i> Email Address</label>
                        <input type="email" name="email" value="<%= customerEmail %>" class="form-control" placeholder="Email (Optional)">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label"><i class="fas fa-motorcycle"></i> Bike Model</label>
                        <input type="text" name="bikeModel" value="<%= customerBikeModel %>" class="form-control" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label"><i class="fas fa-hashtag"></i> Bike Number</label>
                        <input type="text" name="bikeNumber" value="<%= customerBikeNumber %>" class="form-control" required>
                    </div>
                </div>
                
                <div class="button-group">
                    <button type="submit" class="btn-update">
                        <i class="fas fa-save"></i> Update Customer
                    </button>
                    <a href="addcustomer.jsp" class="btn-cancel">
                        <i class="fas fa-times"></i> Cancel
                    </a>
                </div>
            </form>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Phone number validation
        document.querySelector('input[name="phone"]').addEventListener('input', function(e) {
            this.value = this.value.replace(/[^0-9]/g, '').slice(0, 10);
        });
        
        // Bike number uppercase
        document.querySelector('input[name="bikeNumber"]').addEventListener('input', function(e) {
            this.value = this.value.toUpperCase();
        });
    </script>
</body>
</html>
<%
        } else {
            response.sendRedirect("addcustomer.jsp");
        }
    } catch(Exception e) { 
        e.printStackTrace();
        response.sendRedirect("addcustomer.jsp");
    }
%>