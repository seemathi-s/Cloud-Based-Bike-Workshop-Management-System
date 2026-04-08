 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=yes">
    <title>BikeCare - Login</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { 
            margin: 0; 
            padding: 0; 
            box-sizing: border-box; 
            font-family: 'Poppins', sans-serif; 
        }
        
        body {
            background: linear-gradient(rgba(0,0,0,0.65), rgba(0,0,0,0.65)), 
                        url('https://images.unsplash.com/photo-1558981806-ec527fa84c39?auto=format&fit=crop&w=1350&q=80');
            background-size: cover;
            background-position: center;
            background-attachment: fixed;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            padding: 20px;
        }

        /* Pure White Popup Card - Responsive */
        .login-card {
            background: #ffffff; 
            padding: 40px;
            border-radius: 28px;
            width: 100%;
            max-width: 440px;
            box-shadow: 0 25px 50px rgba(0,0,0,0.3);
            border: none;
            text-align: center;
            animation: fadeInUp 0.5s ease;
        }
        
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .brand-header {
            margin-bottom: 30px;
        }

        .brand-header i {
            font-size: 3rem;
            color: #4ecdc4;
            margin-bottom: 10px;
        }

        .brand-header h2 {
            font-size: 1.8rem;
            font-weight: 700;
            color: #222;
        }

        .brand-header span {
            color: #4ecdc4;
        }
        
        .brand-header p {
            color: #888;
            font-size: 0.85rem;
            margin-top: 5px;
        }

        .form-group {
            margin-bottom: 22px;
            text-align: left;
        }

        .form-group label {
            display: block;
            margin-bottom: 6px;
            color: #555;
            font-size: 0.85rem;
            font-weight: 600;
        }

        .input-container {
            position: relative;
            display: flex;
            align-items: center;
        }

        .input-container i {
            position: absolute;
            left: 16px;
            color: #4ecdc4;
            font-size: 1rem;
            z-index: 1;
        }

        .input-container input {
            width: 100%;
            padding: 13px 15px 13px 48px;
            background: #f8f9fa;
            border: 1.5px solid #e0e0e0;
            border-radius: 14px;
            color: #333;
            outline: none;
            transition: 0.3s;
            font-size: 0.9rem;
        }

        .input-container input:focus {
            border-color: #4ecdc4;
            background: #fff;
            box-shadow: 0 0 0 4px rgba(78, 205, 196, 0.1);
        }
        
        .input-container input::placeholder {
            color: #aaa;
            font-size: 0.85rem;
        }

        /* Gradient Button */
        .btn-login {
            width: 100%;
            padding: 14px;
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
            border: none;
            border-radius: 50px;
            color: white;
            font-weight: 700;
            font-size: 1rem;
            cursor: pointer;
            margin-top: 8px;
            transition: 0.3s;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .btn-login:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 25px rgba(255, 107, 107, 0.3);
        }
        
        .btn-login:active {
            transform: translateY(0);
        }

        .forgot-password {
            display: inline-block;
            margin-top: 10px;
            font-size: 0.75rem;
            color: #999;
            text-decoration: none;
            transition: 0.2s;
        }
        
        .forgot-password:hover {
            color: #4ecdc4;
        }

        .signup-footer {
            margin-top: 28px;
            color: #777;
            font-size: 0.85rem;
            border-top: 1px solid #f0f0f0;
            padding-top: 22px;
        }

        .signup-footer a {
            color: #ff6b6b;
            text-decoration: none;
            font-weight: 600;
            transition: 0.2s;
        }
        
        .signup-footer a:hover {
            color: #4ecdc4;
        }
        
        /* Error Message Styling */
        .error-message {
            background: #fee2e2;
            border: 1px solid #fecaca;
            color: #991b1b;
            padding: 10px 15px;
            border-radius: 12px;
            font-size: 0.8rem;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 8px;
            text-align: left;
        }
        
        /* Loading State */
        .btn-login.loading {
            opacity: 0.7;
            cursor: not-allowed;
            transform: none;
        }
        .btn-login.loading i {
            animation: spin 1s linear infinite;
        }
        @keyframes spin {
            from { transform: rotate(0deg); }
            to { transform: rotate(360deg); }
        }
        
        /* ========== RESPONSIVE BREAKPOINTS ========== */
        @media (max-width: 576px) {
            body {
                padding: 15px;
            }
            .login-card {
                padding: 28px 22px;
                border-radius: 24px;
            }
            .brand-header i {
                font-size: 2.5rem;
            }
            .brand-header h2 {
                font-size: 1.5rem;
            }
            .brand-header p {
                font-size: 0.75rem;
            }
            .form-group label {
                font-size: 0.8rem;
            }
            .input-container input {
                padding: 11px 15px 11px 45px;
                font-size: 0.85rem;
            }
            .input-container i {
                left: 14px;
                font-size: 0.9rem;
            }
            .btn-login {
                padding: 12px;
                font-size: 0.9rem;
            }
            .signup-footer {
                font-size: 0.75rem;
                margin-top: 22px;
                padding-top: 18px;
            }
            .forgot-password {
                font-size: 0.7rem;
            }
            .error-message {
                padding: 8px 12px;
                font-size: 0.7rem;
            }
        }
        
        @media (max-width: 380px) {
            .login-card {
                padding: 22px 18px;
            }
            .brand-header {
                margin-bottom: 22px;
            }
            .brand-header i {
                font-size: 2rem;
            }
            .brand-header h2 {
                font-size: 1.3rem;
            }
            .form-group {
                margin-bottom: 18px;
            }
            .input-container input {
                padding: 10px 12px 10px 42px;
            }
        }
    </style>
</head>
<body>

    <div class="login-card">
        <div class="brand-header">
            <i class="fas fa-motorcycle"></i>
            <h2>Bike<span>Care</span></h2>
            <p>Welcome Back! 👋</p>
        </div>

        <!-- Display error message if login fails -->
        <%
            String error = request.getParameter("error");
            if(error != null && !error.isEmpty()) {
        %>
        <div class="error-message">
            <i class="fas fa-exclamation-circle"></i>
            <span><%= error %></span>
        </div>
        <%
            }
        %>

        <form action="LoginServlet" method="post" id="loginForm">
            <div class="form-group">
                <label><i class="fas fa-user" style="margin-right: 5px; color: #4ecdc4;"></i> Username</label>
                <div class="input-container">
                    <i class="fas fa-user"></i>
                    <input type="text" name="username" placeholder="Enter your username" required autocomplete="off">
                </div>
            </div>

            <div class="form-group">
                <label><i class="fas fa-lock" style="margin-right: 5px; color: #4ecdc4;"></i> Password</label>
                <div class="input-container">
                    <i class="fas fa-lock"></i>
                    <input type="password" name="password" placeholder="Enter your password" required id="passwordField">
                </div>
                <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 8px;">
                    <a href="forgotPassword.jsp" class="forgot-password">Forgot Password?</a>
                    <span style="cursor: pointer; font-size: 0.7rem; color: #aaa;" onclick="togglePassword()">
                        <i class="fas fa-eye" id="toggleIcon"></i> Show
                    </span>
                </div>
            </div>

            <button type="submit" class="btn-login" id="loginBtn">
                <span id="btnText"><i class="fas fa-sign-in-alt"></i> Login</span>
                <span id="btnSpinner" style="display: none;">
                    <i class="fas fa-spinner fa-spin"></i> Logging in...
                </span>
            </button>
        </form>

        <div class="signup-footer">
            Don't have an account? <a href="signup.jsp">Register Now</a>
        </div>
    </div>

    <script>
        // Toggle password visibility
        function togglePassword() {
            var passwordField = document.getElementById('passwordField');
            var toggleIcon = document.getElementById('toggleIcon');
            if (passwordField.type === 'password') {
                passwordField.type = 'text';
                toggleIcon.classList.remove('fa-eye');
                toggleIcon.classList.add('fa-eye-slash');
            } else {
                passwordField.type = 'password';
                toggleIcon.classList.remove('fa-eye-slash');
                toggleIcon.classList.add('fa-eye');
            }
        }
        
        // Prevent double submit and show loading state
        document.getElementById('loginForm').addEventListener('submit', function(e) {
            var btn = document.getElementById('loginBtn');
            if(btn.disabled) {
                e.preventDefault();
                return false;
            }
            btn.disabled = true;
            btn.classList.add('loading');
            document.getElementById('btnText').style.display = 'none';
            document.getElementById('btnSpinner').style.display = 'inline';
            return true;
        });
        
        // Clear error when user starts typing
        var inputs = document.querySelectorAll('input');
        inputs.forEach(function(input) {
            input.addEventListener('input', function() {
                var errorDiv = document.querySelector('.error-message');
                if(errorDiv) {
                    errorDiv.style.display = 'none';
                }
            });
        });
    </script>
</body>
</html>