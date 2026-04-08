 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String phone = request.getParameter("phone");
    String error = request.getParameter("error");
    
    if(phone == null) {
        response.sendRedirect("signup.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Setup Password - BikeCare</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body {
            background: linear-gradient(rgba(0,0,0,0.6), rgba(0,0,0,0.6)),
                        url('https://images.unsplash.com/photo-1558981806-ec527fa84c39?auto=format&fit=crop&w=1350&q=80');
            background-size: cover;
            background-position: center;
            background-attachment: fixed;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: 'Segoe UI', sans-serif;
        }
        .setup-card { background:white; border-radius:20px; padding:40px; max-width:450px; width:100%; box-shadow:0 20px 60px rgba(0,0,0,0.3); }
        .setup-header { text-align:center; margin-bottom:30px; }
        .setup-header i { font-size:3rem; color:#4ecdc4; margin-bottom:15px; display:block; }
        .setup-header h3 { color:#333; font-weight:600; }
        .setup-header p { color:#666; font-size:0.9rem; }
        .form-control { height:50px; border-radius:10px; border:1px solid #e0e0e0; padding:10px 15px; }
        .form-control:focus { border-color:#4ecdc4; box-shadow:0 0 0 3px rgba(78,205,196,0.1); }
        .btn-setup {
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
            color:white; border:none; height:50px; border-radius:50px;
            font-weight:700; font-size:1rem; width:100%; transition:0.3s;
            text-transform: uppercase; letter-spacing: 0.5px;
        }
        .btn-setup:hover { transform:translateY(-2px); box-shadow:0 10px 30px rgba(255,107,107,0.3); color:white; }
        .phone-display { background:#f8f9fa; border-radius:10px; padding:15px; text-align:center; margin-bottom:25px; border:1px solid #e0e0e0; }
        .phone-display i { color:#4ecdc4; margin-right:10px; }
        .phone-display span { font-weight:600; color:#333; }
        .password-strength { height:5px; border-radius:5px; margin-top:5px; transition:0.3s; }
        .weak { background:#dc3545; width:33%; }
        .medium { background:#ffc107; width:66%; }
        .strong { background:#28a745; width:100%; }
        .back-link { color:#4ecdc4; text-decoration:none; font-size:0.875rem; }
        .back-link:hover { color:#ff6b6b; }
    </style>
</head>
<body>
    <div class="setup-card">
        <div class="setup-header">
            <i class="fas fa-motorcycle"></i>
            <h3>Bike<span style="color:#4ecdc4">Care</span></h3>
            <p>Set up your username and password to activate your account</p>
        </div>

        <div class="phone-display">
            <i class="fas fa-phone-alt"></i>
            <span><%= phone %></span>
        </div>

        <% if(error != null) { %>
        <div class="alert alert-danger">
            <i class="fas fa-exclamation-circle me-2"></i><%= error %>
        </div>
        <% } %>

        <form action="SetupPasswordServlet" method="post" id="setupForm">
            <input type="hidden" name="phone" value="<%= phone %>">

            <div class="mb-3">
                <label class="form-label fw-bold">Choose Username</label>
                <input type="text" name="username" class="form-control" placeholder="Enter username" required autocomplete="off">
            </div>

            <div class="mb-3">
                <label class="form-label fw-bold">Create Password</label>
                <input type="password" name="password" id="password" class="form-control"
                       placeholder="Enter password" required onkeyup="checkPasswordStrength()">
                <div class="password-strength" id="strengthBar"></div>
                <small class="text-muted" id="strengthText"></small>
            </div>

            <div class="mb-4">
                <label class="form-label fw-bold">Confirm Password</label>
                <input type="password" name="confirmPassword" id="confirmPassword" class="form-control"
                       placeholder="Re-enter password" required onkeyup="checkMatch()">
                <small class="text-muted" id="matchText"></small>
            </div>

            <button type="submit" class="btn-setup" id="submitBtn">
                <i class="fas fa-check-circle me-2"></i>Create Account
            </button>
        </form>

        <div class="text-center mt-3">
            <a href="login.jsp" class="back-link">
                <i class="fas fa-arrow-left me-1"></i>Back to Login
            </a>
        </div>
    </div>

    <script>
        function checkPasswordStrength() {
            var pwd = document.getElementById('password').value;
            var bar = document.getElementById('strengthBar');
            var txt = document.getElementById('strengthText');
            var strength = 0;
            if(pwd.length >= 8) strength++;
            if(pwd.match(/[a-z]+/)) strength++;
            if(pwd.match(/[A-Z]+/)) strength++;
            if(pwd.match(/[0-9]+/)) strength++;
            if(pwd.match(/[$@#&!]+/)) strength++;
            bar.className = 'password-strength';
            if(pwd.length === 0){ bar.style.width='0'; txt.textContent=''; }
            else if(strength < 2){ bar.classList.add('weak'); txt.textContent='Weak password'; txt.style.color='#dc3545'; }
            else if(strength < 4){ bar.classList.add('medium'); txt.textContent='Medium password'; txt.style.color='#ffc107'; }
            else { bar.classList.add('strong'); txt.textContent='Strong password ✓'; txt.style.color='#28a745'; }
        }

        function checkMatch() {
            var pwd = document.getElementById('password').value;
            var conf = document.getElementById('confirmPassword').value;
            var txt = document.getElementById('matchText');
            if(conf.length === 0){ txt.textContent=''; }
            else if(pwd === conf){ txt.textContent='✓ Passwords match'; txt.style.color='#28a745'; }
            else { txt.textContent='✗ Passwords do not match'; txt.style.color='#dc3545'; }
        }

        document.getElementById('setupForm').onsubmit = function(e) {
            var pwd = document.getElementById('password').value;
            var conf = document.getElementById('confirmPassword').value;
            if(pwd !== conf) {
                e.preventDefault();
                document.getElementById('matchText').textContent = '✗ Passwords do not match';
                document.getElementById('matchText').style.color = '#dc3545';
            }
        };
    </script>
</body>
</html>