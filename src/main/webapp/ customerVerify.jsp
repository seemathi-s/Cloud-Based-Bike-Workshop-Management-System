 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String phone = request.getParameter("phone");
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=yes">
    <title>Verify Account - BikeCare</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            padding: 20px;
        }
        .verify-card {
            background: white;
            border-radius: 24px;
            padding: 40px;
            max-width: 480px;
            width: 100%;
            box-shadow: 0 25px 60px rgba(0,0,0,0.3);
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
        .verify-header {
            text-align: center;
            margin-bottom: 30px;
        }
        .verify-header i {
            font-size: 3.5rem;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            -webkit-background-clip: text;
            background-clip: text;
            color: transparent;
            margin-bottom: 15px;
        }
        .verify-header h3 {
            color: #333;
            font-weight: 700;
            font-size: 1.5rem;
            margin-bottom: 8px;
        }
        .verify-header p {
            color: #666;
            font-size: 0.85rem;
            line-height: 1.5;
        }
        .form-control {
            height: 52px;
            border-radius: 12px;
            border: 1.5px solid #e0e0e0;
            padding: 10px 16px;
            font-size: 1rem;
            transition: all 0.2s;
        }
        .form-control:focus {
            border-color: #667eea;
            box-shadow: 0 0 0 4px rgba(102, 126, 234, 0.15);
            outline: none;
        }
        .form-label {
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
            font-size: 0.9rem;
        }
        .btn-send {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            height: 52px;
            border-radius: 12px;
            font-weight: 600;
            font-size: 1rem;
            width: 100%;
            transition: all 0.3s;
            cursor: pointer;
        }
        .btn-send:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 30px rgba(102, 126, 234, 0.4);
        }
        .btn-send:active {
            transform: translateY(0);
        }
        .alert {
            border-radius: 12px;
            padding: 12px 16px;
            margin-bottom: 20px;
            font-size: 0.85rem;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .alert-danger {
            background-color: #fee2e2;
            border: 1px solid #fecaca;
            color: #991b1b;
        }
        .back-link {
            text-align: center;
            margin-top: 20px;
        }
        .back-link a {
            color: #667eea;
            text-decoration: none;
            font-weight: 500;
            font-size: 0.85rem;
            transition: 0.2s;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }
        .back-link a:hover {
            color: #764ba2;
            text-decoration: underline;
        }
        
        /* ========== RESPONSIVE ========== */
        @media (max-width: 576px) {
            body {
                padding: 15px;
            }
            .verify-card {
                padding: 25px 20px;
                border-radius: 20px;
            }
            .verify-header i {
                font-size: 2.5rem;
            }
            .verify-header h3 {
                font-size: 1.2rem;
            }
            .verify-header p {
                font-size: 0.75rem;
            }
            .form-control {
                height: 46px;
                font-size: 0.9rem;
            }
            .btn-send {
                height: 46px;
                font-size: 0.9rem;
            }
            .form-label {
                font-size: 0.8rem;
            }
            .alert {
                padding: 10px 14px;
                font-size: 0.75rem;
            }
            .back-link a {
                font-size: 0.75rem;
            }
        }
        
        @media (max-width: 380px) {
            .verify-card {
                padding: 20px 15px;
            }
            .verify-header {
                margin-bottom: 20px;
            }
            .verify-header i {
                font-size: 2rem;
            }
        }
        
        /* Loading animation for button */
        .btn-send.loading {
            opacity: 0.7;
            cursor: not-allowed;
        }
        .btn-send.loading i {
            animation: spin 1s linear infinite;
        }
        @keyframes spin {
            from { transform: rotate(0deg); }
            to { transform: rotate(360deg); }
        }
    </style>
</head>
<body>
    <div class="verify-card">
        <div class="verify-header">
            <i class="fas fa-shield-alt"></i>
            <h3>Account Verification</h3>
            <p>An account already exists with this phone number.<br>Please verify to continue.</p>
        </div>
        
        <% if(error != null && !error.isEmpty()) { %>
            <div class="alert alert-danger">
                <i class="fas fa-exclamation-circle"></i>
                <span><%= error %></span>
            </div>
        <% } %>
        
        <form action="SendOTPServlet" method="post" id="verifyForm">
            <div class="mb-4">
                <label class="form-label">
                    <i class="fas fa-phone-alt me-2" style="color:#667eea;"></i>
                    Phone Number
                </label>
                <input type="text" 
                       name="phone" 
                       class="form-control" 
                       value="<%= phone != null ? phone : "" %>" 
                       placeholder="Enter 10 digit mobile number" 
                       maxlength="10" 
                       pattern="[6-9][0-9]{9}"
                       title="Please enter a valid 10-digit mobile number starting with 6,7,8,9"
                       required>
                <small class="text-muted" style="font-size: 0.7rem; display: block; margin-top: 5px;">
                    <i class="fas fa-info-circle"></i> Enter 10 digit mobile number
                </small>
            </div>
            <button type="submit" class="btn-send" id="sendBtn">
                <i class="fas fa-paper-plane me-2"></i>Send OTP
            </button>
        </form>
        
        <div class="back-link">
            <a href="login.jsp">
                <i class="fas fa-arrow-left"></i>
                Back to Login
            </a>
        </div>
    </div>
    
    <script>
        // Form validation and loading state
        document.getElementById('verifyForm').addEventListener('submit', function(e) {
            var phoneInput = document.querySelector('input[name="phone"]');
            var phone = phoneInput.value.trim();
            var phoneRegex = /^[6-9][0-9]{9}$/;
            
            if(!phone) {
                e.preventDefault();
                showError('Please enter your phone number');
                return false;
            }
            
            if(!phoneRegex.test(phone)) {
                e.preventDefault();
                showError('Please enter a valid 10-digit mobile number starting with 6,7,8,9');
                return false;
            }
            
            // Show loading state
            var btn = document.getElementById('sendBtn');
            btn.classList.add('loading');
            btn.innerHTML = '<i class="fas fa-spinner me-2"></i>Sending OTP...';
            btn.disabled = true;
        });
        
        function showError(message) {
            // Remove existing alert
            var existingAlert = document.querySelector('.alert-danger');
            if(existingAlert) existingAlert.remove();
            
            // Create new alert
            var alertDiv = document.createElement('div');
            alertDiv.className = 'alert alert-danger';
            alertDiv.innerHTML = '<i class="fas fa-exclamation-circle"></i><span>' + message + '</span>';
            
            // Insert at top of card
            var card = document.querySelector('.verify-card');
            var header = document.querySelector('.verify-header');
            card.insertBefore(alertDiv, header.nextSibling);
            
            // Auto hide after 3 seconds
            setTimeout(function() {
                if(alertDiv) alertDiv.remove();
            }, 3000);
        }
        
        // Clear error when user starts typing
        document.querySelector('input[name="phone"]').addEventListener('input', function() {
            var alert = document.querySelector('.alert-danger');
            if(alert && alert.querySelector('span').innerText !== '<%= error != null ? error : "" %>') {
                alert.remove();
            }
        });
    </script>
</body>
</html>