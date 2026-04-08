 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String phone = request.getParameter("phone");
    String demoOtp = request.getParameter("demo");
    String error = request.getParameter("error");
    HttpSession sess = request.getSession();
    String sessionOtp = (String) sess.getAttribute("otp");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Verify OTP - BikeCare</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        /* ── CSS Variables for theme ── */
        :root {
            --bg1: #667eea; --bg2: #764ba2;
            --card: #ffffff; --text: #333; --sub: #666;
            --inp: #f8f9fa; --brd: #dee2e6;
            --demo-bg: #fff3cd; --demo-brd: #ffc107; --demo-txt: #856404;
        }
        [data-theme="dark"] {
            --bg1: #0f1117; --bg2: #1a1d27;
            --card: #1e2233; --text: #e2e8f0; --sub: #94a3b8;
            --inp: #252836; --brd: #2d3748;
            --demo-bg: #2d2a1a; --demo-brd: #b8860b; --demo-txt: #ffd700;
        }
        * { margin:0; padding:0; box-sizing:border-box; transition:background 0.3s,color 0.3s,border-color 0.3s; }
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
            position: relative;
        }
        /* Theme toggle button */
        .theme-btn {
            position: fixed; top:18px; right:18px;
            width:42px; height:42px; border-radius:50%;
            border:2px solid rgba(255,255,255,0.4);
            background:rgba(255,255,255,0.15);
            color:white; font-size:1.1rem; cursor:pointer;
            display:flex; align-items:center; justify-content:center;
            backdrop-filter:blur(8px); transition:0.3s; z-index:99;
        }
        .theme-btn:hover { background:rgba(255,255,255,0.3); transform:scale(1.1); }

        .otp-card {
            background: var(--card);
            border-radius: 20px; padding: 40px;
            max-width: 450px; width: 100%;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            border: 1px solid var(--brd);
        }
        .otp-header { text-align:center; margin-bottom:30px; }
        .otp-header i { font-size:3rem; color:#667eea; margin-bottom:15px; display:block; }
        .otp-header h3 { color:var(--text); font-weight:600; }
        .otp-header p { color:var(--sub); font-size:0.9rem; }

        .phone-display {
            background:var(--inp); border-radius:10px;
            padding:15px; text-align:center; margin-bottom:25px;
            border:1px solid var(--brd);
        }
        .phone-display i { color:#667eea; margin-right:10px; }
        .phone-display span { font-weight:600; font-size:1.2rem; color:var(--text); }

        .form-label { color:var(--text); font-weight:600; }

        .otp-input {
            text-align:center; font-size:1.5rem; letter-spacing:8px;
            font-weight:600; height:60px;
            background:var(--inp) !important;
            border:1.5px solid var(--brd) !important;
            color:var(--text) !important;
            border-radius:10px;
        }
        .otp-input:focus {
            border-color:#667eea !important;
            box-shadow:0 0 0 3px rgba(102,126,234,0.15) !important;
            outline:none;
        }
        .btn-verify {
            background:linear-gradient(135deg,#667eea 0%,#764ba2 100%);
            color:white; border:none; height:50px;
            border-radius:10px; font-weight:600; font-size:1rem;
            width:100%; transition:0.3s; cursor:pointer;
        }
        .btn-verify:hover { transform:translateY(-2px); box-shadow:0 10px 30px rgba(102,126,234,0.3); }
        .btn-verify:disabled { opacity:0.5; cursor:not-allowed; transform:none; }

        .timer { text-align:center; margin:15px 0; color:var(--sub); }
        .timer i { color:#667eea; }
        #timerDisplay { font-weight:700; color:#667eea; }

        .resend { text-align:center; margin-top:20px; }
        .resend a { color:#667eea; text-decoration:none; font-weight:500; }
        .resend a:hover { text-decoration:underline; }

        .demo-box {
            background:var(--demo-bg); border:1px solid var(--demo-brd);
            border-radius:10px; padding:10px; margin-bottom:20px; text-align:center;
        }
        .demo-box strong { color:var(--demo-txt); font-size:1.2rem; }

        .back-link { color:var(--sub); text-decoration:none; font-size:0.875rem; }
        .back-link:hover { color:#667eea; }

        .alert-danger-custom {
            background:#fff0f0; border:1px solid #ff6b6b; color:#c0392b;
            border-radius:10px; padding:12px 16px; margin-bottom:16px; font-size:0.875rem;
        }
        [data-theme="dark"] .alert-danger-custom {
            background:#2d1a1a; border-color:#7f1d1d; color:#fca5a5;
        }

        /* OTP dots */
        .otp-dots { display:flex; justify-content:center; gap:8px; margin-bottom:8px; }
        .otp-dot { width:12px; height:12px; border-radius:50%; background:var(--brd); transition:0.2s; }
        .otp-dot.filled { background:linear-gradient(45deg,#667eea,#764ba2); }
    </style>
</head>
<body>

<!-- Theme Toggle -->
<button class="theme-btn" onclick="toggleTheme()" id="themeBtn" title="Toggle Theme">🌙</button>

<div class="otp-card">
    <div class="otp-header">
        <i class="fas fa-lock"></i>
        <h3>Verify OTP</h3>
        <p>Enter the 6-digit code sent to your phone</p>
    </div>

    <div class="phone-display">
        <i class="fas fa-phone-alt"></i>
        <span><%= phone != null ? phone : "" %></span>
    </div>

    <% if(error != null) { %>
    <div class="alert-danger-custom">
        <i class="fas fa-exclamation-circle me-2"></i><%= error %>
    </div>
    <% } %>

    <% if(demoOtp != null) { %>
    <div class="demo-box">
        <i class="fas fa-info-circle me-2"></i>
        <strong>Demo OTP: <%= demoOtp %></strong>
    </div>
    <% } %>

    <form action="VerifyOTPServlet" method="post" id="otpForm">
        <input type="hidden" name="phone" value="<%= phone %>">

        <div class="mb-4">
            <label class="form-label fw-bold">Enter OTP</label>
            <!-- Visual dots -->
            <div class="otp-dots">
                <div class="otp-dot" id="d1"></div><div class="otp-dot" id="d2"></div>
                <div class="otp-dot" id="d3"></div><div class="otp-dot" id="d4"></div>
                <div class="otp-dot" id="d5"></div><div class="otp-dot" id="d6"></div>
            </div>
            <input type="text" name="otp" id="otpInput" class="form-control otp-input"
                   maxlength="6" placeholder="______" required
                   inputmode="numeric" autocomplete="one-time-code">
        </div>

        <div class="timer" id="timerWrap">
            <i class="far fa-clock me-1"></i>
            <span id="timerDisplay">05:00</span> remaining
        </div>

        <button type="submit" class="btn-verify" id="verifyBtn">
            <i class="fas fa-check-circle me-2"></i>Verify OTP
        </button>
    </form>

    <div class="resend">
        <a href="SendOTPServlet?resend=true">
            <i class="fas fa-redo-alt me-1"></i>Resend OTP
        </a>
    </div>

    <div class="text-center mt-3">
        <a href="customerVerify.jsp" class="back-link">
            <i class="fas fa-arrow-left me-1"></i>Change Phone Number
        </a>
    </div>
</div>

<script>
    // ── Theme ──
    var theme = localStorage.getItem('bikecare_theme') || 'light';
    function applyTheme(t) {
        document.documentElement.setAttribute('data-theme', t);
        // theme toggle hidden since bg is fixed
        document.getElementById('themeBtn').textContent = t==='dark' ? '☀️' : '🌙';
        localStorage.setItem('bikecare_theme', t);
        theme = t;
    }
    function toggleTheme() { applyTheme(theme==='dark' ? 'light' : 'dark'); }
    applyTheme(theme);

    // ── OTP dots ──
    document.getElementById('otpInput').addEventListener('input', function() {
        this.value = this.value.replace(/\D/g,'');
        for(var i=1;i<=6;i++) document.getElementById('d'+i).classList.toggle('filled', i<=this.value.length);
        if(this.value.length===6) setTimeout(function(){ document.getElementById('otpForm').submit(); }, 300);
    });

    // ── Timer ──
    var timeLeft = 300;
    var timerDisplay = document.getElementById('timerDisplay');
    function updateTimer() {
        var m=Math.floor(timeLeft/60), s=timeLeft%60;
        timerDisplay.textContent = String(m).padStart(2,'0')+':'+String(s).padStart(2,'0');
        if(timeLeft<=60) timerDisplay.style.color='#ff6b6b';
        if(timeLeft<=0) {
            clearInterval(timerInterval);
            document.getElementById('timerWrap').innerHTML='<span style="color:#ff6b6b;font-weight:600;">⏰ OTP Expired — Please resend</span>';
            document.getElementById('verifyBtn').disabled=true;
        }
        timeLeft--;
    }
    var timerInterval = setInterval(updateTimer, 1000);
</script>
</body>
</html>
 