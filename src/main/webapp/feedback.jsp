 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=yes">
    <title>Give Feedback - BikeCare</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        * { 
            margin: 0; 
            padding: 0; 
            box-sizing: border-box; 
            font-family: 'Poppins', sans-serif; 
        }

        body {
            background: linear-gradient(135deg, #0a0a0a 0%, #1a1a1a 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 30px 20px;
        }

        .feedback-card {
            background: #ffffff;
            border-radius: 24px;
            padding: 35px;
            max-width: 520px;
            width: 100%;
            box-shadow: 0 25px 60px rgba(0,0,0,0.4);
            border: none;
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

        /* Header */
        .feed-header { 
            text-align: center; 
            margin-bottom: 28px; 
        }
        .feed-header .logo { 
            display: flex; 
            align-items: center; 
            justify-content: center; 
            gap: 10px; 
            margin-bottom: 16px; 
        }
        .feed-header .logo i { 
            font-size: 2rem; 
            color: #4ecdc4; 
        }
        .feed-header .logo span { 
            font-size: 1.5rem; 
            font-weight: 700; 
            color: #222; 
        }
        .feed-header .logo span em { 
            color: #4ecdc4; 
            font-style: normal; 
        }
        .feed-header h4 { 
            color: #222; 
            font-weight: 600; 
            margin-bottom: 5px; 
            font-size: 1.2rem;
        }
        .feed-header p { 
            color: #666; 
            font-size: 0.8rem; 
        }

        /* Form elements */
        .form-label { 
            color: #555; 
            font-size: 0.8rem; 
            font-weight: 500; 
            margin-bottom: 5px; 
            display: block;
        }
        .form-label i { margin-right: 5px; }

        .form-control, .form-select {
            background: #f8f9fa;
            border: 1.5px solid #e0e0e0;
            color: #333;
            border-radius: 12px;
            padding: 10px 14px;
            font-family: 'Poppins', sans-serif;
            transition: 0.2s;
            width: 100%;
            font-size: 0.85rem;
        }
        .form-control:focus, .form-select:focus {
            background: #ffffff;
            border-color: #4ecdc4;
            box-shadow: 0 0 0 3px rgba(78,205,196,0.1);
            color: #333;
            outline: none;
        }
        .form-control::placeholder { 
            color: #aaa; 
            font-size: 0.8rem;
        }
        .form-select option { 
            background: #ffffff; 
            color: #333; 
        }

        textarea.form-control { 
            resize: vertical; 
            min-height: 100px; 
        }

        /* Star Rating */
        .rating { 
            display: flex; 
            gap: 8px; 
            justify-content: center; 
            margin: 12px 0 8px; 
            flex-wrap: wrap;
        }
        .rating i { 
            font-size: 1.8rem; 
            color: #ccc; 
            cursor: pointer; 
            transition: 0.2s; 
        }
        .rating i:hover, .rating i.selected { 
            color: #ffc107; 
            transform: scale(1.1); 
        }
        .rating-label {
            text-align: center;
            font-size: 0.7rem;
            color: #999;
            margin-top: 5px;
        }

        /* Submit Button */
        .btn-submit {
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
            color: white; 
            border: none;
            padding: 12px;
            border-radius: 50px;
            width: 100%; 
            font-weight: 700; 
            font-size: 0.9rem;
            cursor: pointer; 
            transition: 0.3s;
            text-transform: uppercase; 
            letter-spacing: 0.5px;
        }
        .btn-submit:hover { 
            transform: translateY(-2px); 
            box-shadow: 0 8px 20px rgba(255,107,107,0.3); 
        }
        .btn-submit:disabled { 
            opacity: 0.6; 
            cursor: not-allowed; 
            transform: none; 
        }

        /* Back link */
        .back-link { 
            color: #4ecdc4; 
            text-decoration: none; 
            font-size: 0.8rem; 
            transition: 0.2s; 
            display: inline-flex;
            align-items: center;
            gap: 5px;
        }
        .back-link:hover { 
            color: #ff6b6b; 
        }

        /* Alert */
        .alert-danger { 
            background: #fff0f0; 
            border: 1px solid #ff6b6b; 
            color: #c0392b; 
            border-radius: 12px; 
            padding: 10px 15px; 
            margin-bottom: 20px; 
            font-size: 0.8rem; 
            display: flex;
            align-items: center;
            gap: 8px;
        }

        /* Divider */
        .divider { 
            border-color: #e0e0e0; 
            margin: 20px 0; 
        }
        
        /* Row spacing */
        .mb-3 { margin-bottom: 18px; }
        .mb-4 { margin-bottom: 22px; }
        
        /* ========== RESPONSIVE BREAKPOINTS ========== */
        @media (max-width: 576px) {
            body {
                padding: 20px 15px;
            }
            .feedback-card {
                padding: 25px 20px;
                border-radius: 20px;
            }
            .feed-header .logo i {
                font-size: 1.6rem;
            }
            .feed-header .logo span {
                font-size: 1.2rem;
            }
            .feed-header h4 {
                font-size: 1rem;
            }
            .feed-header p {
                font-size: 0.7rem;
            }
            .rating i {
                font-size: 1.4rem;
                gap: 6px;
            }
            .form-label {
                font-size: 0.75rem;
            }
            .form-control, .form-select {
                padding: 8px 12px;
                font-size: 0.8rem;
            }
            .btn-submit {
                padding: 10px;
                font-size: 0.85rem;
            }
            .alert-danger {
                padding: 8px 12px;
                font-size: 0.7rem;
            }
        }
        
        @media (max-width: 400px) {
            .feedback-card {
                padding: 20px 15px;
            }
            .rating {
                gap: 5px;
            }
            .rating i {
                font-size: 1.2rem;
            }
            .rating-label {
                font-size: 0.6rem;
            }
        }
        
        /* Loading spinner */
        .btn-spinner {
            display: none;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }
        .btn-spinner.show {
            display: inline-flex;
        }
        .btn-text {
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .btn-text.hide {
            display: none;
        }
    </style>
</head>
<body>
    <%
        Boolean alreadySubmitted = (Boolean) session.getAttribute("feedbackSubmitted");
        if(alreadySubmitted != null && alreadySubmitted) { session.removeAttribute("feedbackSubmitted"); }
        String error = request.getParameter("error");
    %>

    <div class="feedback-card">

        <!-- Header -->
        <div class="feed-header">
            <div class="logo">
                <i class="fas fa-motorcycle"></i>
                <span>Bike<em>Care</em></span>
            </div>
            <h4><i class="fas fa-star" style="color:#ffc107;margin-right:6px;"></i>Share Your Feedback</h4>
            <p>Help us improve your experience</p>
        </div>

        <% if(error != null && !error.isEmpty()) { %>
        <div class="alert-danger">
            <i class="fas fa-exclamation-circle"></i>
            <span>Error submitting feedback. Please try again.</span>
        </div>
        <% } %>

        <form action="FeedbackServlet" method="post" onsubmit="return preventDoubleSubmit()">

            <div class="mb-3">
                <label class="form-label"><i class="fas fa-user" style="color:#4ecdc4"></i> Your Name</label>
                <input type="text" name="name" class="form-control" placeholder="Enter your name" required maxlength="100">
            </div>

            <div class="mb-3">
                <label class="form-label"><i class="fas fa-user-tag" style="color:#4ecdc4"></i> You are a</label>
                <select name="role" class="form-select" required>
                    <option value="Mechanic">🔧 Mechanic / Shop Owner</option>
                    <option value="Customer">🏍️ Bike Owner / Customer</option>
                </select>
            </div>

            <div class="mb-3">
                <label class="form-label"><i class="fas fa-star" style="color:#ffc107"></i> Rating</label>
                <div class="rating" id="ratingContainer">
                    <i class="far fa-star" data-rating="1"></i>
                    <i class="far fa-star" data-rating="2"></i>
                    <i class="far fa-star" data-rating="3"></i>
                    <i class="far fa-star" data-rating="4"></i>
                    <i class="far fa-star" data-rating="5"></i>
                </div>
                <div class="rating-label" id="ratingLabel">Click on a star to rate</div>
                <input type="hidden" name="rating" id="ratingValue" required>
            </div>

            <div class="mb-4">
                <label class="form-label"><i class="fas fa-comment-alt" style="color:#4ecdc4"></i> Your Feedback</label>
                <textarea name="message" class="form-control" rows="4"
                          placeholder="Share your experience..." required maxlength="500"></textarea>
                <small style="font-size: 0.65rem; color: #aaa; display: block; margin-top: 4px;">
                    <i class="fas fa-info-circle"></i> Maximum 500 characters
                </small>
            </div>

            <button type="submit" id="submitBtn" class="btn-submit">
                <span class="btn-text" id="btnText">
                    <i class="fas fa-paper-plane"></i> Submit Feedback
                </span>
                <span class="btn-spinner" id="btnSpinner">
                    <i class="fas fa-spinner fa-spin"></i> Submitting...
                </span>
            </button>
        </form>

        <hr class="divider">

        <div class="text-center">
            <a href="index.jsp" class="back-link">
                <i class="fas fa-arrow-left"></i> Back to Home
            </a>
        </div>
    </div>

    <script>
        // Star rating functionality
        const stars = document.querySelectorAll('.rating i');
        const ratingInput = document.getElementById('ratingValue');
        const ratingLabel = document.getElementById('ratingLabel');
        
        const ratingTexts = {
            1: 'Poor - Needs improvement',
            2: 'Fair - Could be better',
            3: 'Good - Satisfactory',
            4: 'Very Good - Impressed',
            5: 'Excellent - Love it!'
        };

        stars.forEach(star => {
            star.addEventListener('mouseover', function() {
                let r = parseInt(this.getAttribute('data-rating'));
                stars.forEach((s, i) => {
                    if (i < r) {
                        s.classList.add('fas');
                        s.classList.remove('far');
                        s.classList.add('selected');
                    } else {
                        s.classList.add('far');
                        s.classList.remove('fas');
                        s.classList.remove('selected');
                    }
                });
            });
            
            star.addEventListener('mouseleave', function() {
                let selected = parseInt(ratingInput.value) || 0;
                stars.forEach((s, i) => {
                    if (i < selected) {
                        s.classList.add('fas');
                        s.classList.remove('far');
                        s.classList.add('selected');
                    } else {
                        s.classList.add('far');
                        s.classList.remove('fas');
                        s.classList.remove('selected');
                    }
                });
            });
            
            star.addEventListener('click', function() {
                let rating = parseInt(this.getAttribute('data-rating'));
                ratingInput.value = rating;
                ratingLabel.textContent = ratingTexts[rating] || 'Rating selected: ' + rating + ' stars';
                ratingLabel.style.color = '#ffc107';
                ratingLabel.style.fontWeight = '500';
            });
        });

        // Form validation and submit
        function preventDoubleSubmit() {
            if(!ratingInput.value) {
                Swal.fire({
                    icon: 'warning',
                    title: 'Please select a rating!',
                    text: 'Tap on the stars to give your rating',
                    confirmButtonColor: '#4ecdc4',
                    confirmButtonText: 'OK'
                });
                return false;
            }
            
            var btn = document.getElementById('submitBtn');
            if(btn.disabled) return false;
            
            btn.disabled = true;
            document.getElementById('btnText').classList.add('hide');
            document.getElementById('btnSpinner').classList.add('show');
            
            return true;
        }

        // Success popup
        const urlParams = new URLSearchParams(window.location.search);
        if(urlParams.get('success') === 'true') {
            Swal.fire({
                title: 'Thank You! 🎉',
                text: 'Your feedback has been submitted successfully.',
                icon: 'success',
                timer: 3000,
                showConfirmButton: false,
                background: '#ffffff',
                iconColor: '#4ecdc4'
            });
        }
        
        // Character counter for textarea
        const textarea = document.querySelector('textarea[name="message"]');
        if(textarea) {
            const counter = document.createElement('small');
            counter.style.cssText = 'font-size:0.65rem;color:#aaa;display:block;margin-top:4px;text-align:right;';
            counter.innerHTML = '0/500 characters';
            textarea.parentNode.appendChild(counter);
            
            textarea.addEventListener('input', function() {
                const len = this.value.length;
                counter.innerHTML = len + '/500 characters';
                if(len > 450) {
                    counter.style.color = '#ff6b6b';
                } else {
                    counter.style.color = '#aaa';
                }
            });
        }
    </script>
</body>
</html>