 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>BikeCare - Create Account</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Poppins', sans-serif; }
        
        body {
            background: linear-gradient(rgba(0,0,0,0.6), rgba(0,0,0,0.6)), 
                        url('https://images.unsplash.com/photo-1558981806-ec527fa84c39?auto=format&fit=crop&w=1350&q=80');
            background-size: cover;
            background-position: center;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
        }

        .signup-card {
            background: #ffffff; 
            padding: 40px;
            border-radius: 25px;
            width: 100%;
            max-width: 450px;
            box-shadow: 0 25px 50px rgba(0,0,0,0.3);
        }

        .brand-header {
            text-align: center;
            margin-bottom: 25px;
        }

        .brand-header i {
            font-size: 2.5rem;
            color: #4ecdc4; 
            margin-bottom: 5px;
        }

        .brand-header h2 {
            font-size: 1.8rem;
            font-weight: 700;
            color: #222;
        }

        .brand-header span { color: #4ecdc4; }

        .form-group { margin-bottom: 15px; }

        .form-group label {
            display: block;
            margin-bottom: 5px;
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
            left: 18px;
            color: #4ecdc4;
        }

        .input-container input, .input-container select {
            width: 100%;
            padding: 12px 15px 12px 52px;
            background: #f8f9fa;
            border: 1px solid #ddd;
            border-radius: 12px;
            color: #333;
            outline: none;
            transition: 0.3s;
        }

        /* Hidden Shop Name Field Styling */
        #shopNameField {
            display: none; /* Hidden by default */
            transition: all 0.5s ease-in-out;
        }

        .btn-signup {
            width: 100%;
            padding: 14px;
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
            border: none;
            border-radius: 50px;
            color: white;
            font-weight: 700;
            font-size: 1rem;
            cursor: pointer;
            margin-top: 15px;
            text-transform: uppercase;
        }

        .login-footer {
            text-align: center;
            margin-top: 20px;
            color: #777;
            font-size: 0.9rem;
        }

        .login-footer a { color: #ff6b6b; text-decoration: none; font-weight: 600; }
    </style>
</head>
<body>

    <div class="signup-card">
        <div class="brand-header">
            <i class="fas fa-motorcycle"></i>
            <h2>Bike<span>Care</span></h2>
        </div>

        <form action="SignupServlet" method="POST">
            <div class="form-group">
                <label>Username</label>
                <div class="input-container">
                    <i class="fas fa-user-circle"></i>
                    <input type="text" name="username" placeholder="Enter username" required>
                </div>
            </div>

            <div class="form-group">
                <label>Email Address</label>
                <div class="input-container">
                    <i class="fas fa-envelope"></i>
                    <input type="email" name="email" placeholder="example@mail.com" required>
                </div>
            </div>
            
             <div class="form-group">  
           <label>phoneNumber</label>   
               <div class="input-container">
                 <i class="fas fa-phone">
                 </i> <input type="text" name="phone" placeholder="Phone Number" required>
             </div>
           </div>
            
            <div class="form-group">
                <label>Password</label>
                <div class="input-container">
                    <i class="fas fa-lock"></i>
                    <input type="password" name="password" placeholder="Create password" required>
                </div>
              </div>
                
            <div class="form-group">
                <label>Are you a Customer or Shop Owner?</label>
                <div class="input-container">
                    <i class="fas fa-user-tag"></i>
                    <select name="role" id="roleSelect" onchange="toggleShopName()" required>
                        <option value="" disabled selected>Select Role</option>
                        <option value="Customer">CUSTOMER</option>
                        <option value="Shop Owner">OWNER</option>
                    </select>
                </div>
            </div>

            <div class="form-group" id="shopNameField">
                <label>Shop Name</label>
                <div class="input-container">
                    <i class="fas fa-store"></i>
                    <input type="text" name="shopName" id="shopNameInput" placeholder="e.g. Velo Bike Service">
                </div>
            </div>

            <button type="submit" class="btn-signup">Sign Up Now</button>
        </form>

        <div class="login-footer">
            Already have an account? <a href="login.jsp">Login</a>
        </div>
    </div>

    <script>
        function toggleShopName() {
            var role = document.getElementById("roleSelect").value;
            var shopField = document.getElementById("shopNameField");
            var shopInput = document.getElementById("shopNameInput");

            if (role === "Shop Owner") {
                shopField.style.display = "block";
                shopInput.setAttribute("required", "required"); // Make it mandatory
            } else {
                shopField.style.display = "none";
                shopInput.removeAttribute("required"); // Not mandatory for customers
            }
        }
    </script>

</body>
</html>



