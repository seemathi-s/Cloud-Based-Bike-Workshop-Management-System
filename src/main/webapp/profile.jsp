 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.bike.util.DBConnection" %>

<%
    Integer ownerId = (Integer) session.getAttribute("owner_id");
    if (ownerId == null) { response.sendRedirect("login.jsp"); return; }

    String shopName="", owner="", ph="", mail="", st="", ct="", addr="", photo="", logo="", qr="";
    String contextPath = request.getContextPath();

    try (Connection con = DBConnection.getConnection()) {
        PreparedStatement ps = con.prepareStatement("SELECT * FROM shop_profiles WHERE owner_id=?");
        ps.setInt(1, ownerId);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            shopName = rs.getString("shop_name")  != null ? rs.getString("shop_name")  : "";
            owner    = rs.getString("owner_name") != null ? rs.getString("owner_name") : "";
            ph       = rs.getString("phone")      != null ? rs.getString("phone")      : "";
            mail     = rs.getString("email")      != null ? rs.getString("email")      : "";
            st       = rs.getString("state")      != null ? rs.getString("state")      : "";
            ct       = rs.getString("city")       != null ? rs.getString("city")       : "";
            addr     = rs.getString("address")    != null ? rs.getString("address")    : "";
            String dbPhoto = rs.getString("user_photo");
            photo = (dbPhoto!=null&&!dbPhoto.isEmpty()) ? contextPath+"/"+dbPhoto : "https://via.placeholder.com/110";
            String dbLogo = rs.getString("shop_logo");
            logo  = (dbLogo!=null&&!dbLogo.isEmpty())  ? contextPath+"/"+dbLogo  : "https://cdn-icons-png.flaticon.com/512/3198/3198336.png";
            String dbQr = rs.getString("payment_qr");
            qr    = (dbQr!=null&&!dbQr.isEmpty())      ? contextPath+"/"+dbQr    : "https://via.placeholder.com/150?text=Scan+to+Pay";
        } else {
            photo = "https://via.placeholder.com/110";
            logo  = "https://cdn-icons-png.flaticon.com/512/3198/3198336.png";
            qr    = "https://via.placeholder.com/150?text=Scan+to+Pay";
        }
    } catch(Exception e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Shop Profile - BikeCare</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *{margin:0;padding:0;box-sizing:border-box;font-family:'Poppins',sans-serif;}
        body{background:#f8f9fa;padding:20px 0;}
        .profile-container{max-width:900px;margin:0 auto;background:white;border-radius:15px;box-shadow:0 5px 20px rgba(0,0,0,0.05);padding:30px;}
        .back-btn{display:inline-block;padding:8px 20px;background:white;border:1px solid #dee2e6;border-radius:50px;color:#4ecdc4;text-decoration:none;font-weight:500;transition:0.3s;margin-bottom:20px;}
        .back-btn:hover{background:#4ecdc4;color:white;border-color:#4ecdc4;}
        .profile-header{text-align:center;margin-bottom:30px;}
        .profile-header h3{color:#333;font-weight:600;margin-bottom:5px;}
        .profile-header p{color:#777;font-size:0.9rem;}
        .profile-image-wrapper{text-align:center;margin-bottom:30px;}
        .profile-image{width:120px;height:120px;border-radius:50%;object-fit:cover;border:3px solid #4ecdc4;padding:3px;background:white;margin-bottom:10px;}
        .upload-btn{background:#f8f9fa;border:1px solid #dee2e6;padding:6px 15px;border-radius:50px;font-size:0.85rem;cursor:pointer;transition:0.3s;}
        .upload-btn:hover{background:#4ecdc4;color:white;border-color:#4ecdc4;}
        .form-grid{display:grid;grid-template-columns:1fr 1fr;gap:20px;margin-bottom:30px;}
        .form-group{margin-bottom:15px;}
        .form-group.full-width{grid-column:span 2;}
        .form-group label{display:block;margin-bottom:5px;color:#555;font-weight:500;font-size:0.9rem;}
        .form-group label i{color:#4ecdc4;margin-right:5px;}
        .form-control,.form-select-custom{width:100%;padding:10px 12px;border:1px solid #dee2e6;border-radius:8px;font-size:0.95rem;font-family:'Poppins',sans-serif;transition:0.3s;background:white;color:#333;appearance:none;-webkit-appearance:none;}
        .form-control:focus,.form-select-custom:focus{border-color:#4ecdc4;outline:none;box-shadow:0 0 0 3px rgba(78,205,196,0.1);}
        textarea.form-control{resize:vertical;min-height:80px;}
        .select-wrap{position:relative;}
        .select-wrap::after{content:'\f107';font-family:'Font Awesome 6 Free';font-weight:900;position:absolute;right:14px;top:50%;transform:translateY(-50%);color:#4ecdc4;pointer-events:none;}
        .branding-section{display:grid;grid-template-columns:1fr 1fr;gap:20px;margin:30px 0;padding-top:20px;border-top:1px solid #dee2e6;}
        .branding-card{background:#f8f9fa;border-radius:10px;padding:20px;text-align:center;}
        .branding-card h6{color:#333;font-weight:600;margin-bottom:15px;}
        .branding-card h6 i{color:#4ecdc4;margin-right:5px;}
        .preview-image{width:100%;height:130px;object-fit:contain;background:white;border-radius:8px;border:1px solid #dee2e6;padding:5px;margin-bottom:15px;}
        .file-input{width:100%;padding:6px;border:1px solid #dee2e6;border-radius:5px;background:white;font-size:0.85rem;}
        .submit-btn{width:100%;padding:14px;background:linear-gradient(45deg,#ff6b6b,#4ecdc4);border:none;border-radius:50px;color:white;font-weight:600;font-size:1rem;transition:0.3s;cursor:pointer;}
        .submit-btn:hover{transform:translateY(-2px);box-shadow:0 5px 15px rgba(255,107,107,0.3);}
        @media(max-width:768px){.form-grid{grid-template-columns:1fr;}.form-group.full-width{grid-column:span 1;}.branding-section{grid-template-columns:1fr;}.profile-container{padding:20px;}}
    </style>
</head>
<body>
<div class="container">
    <a href="ownerDashboard" class="back-btn"><i class="fas fa-arrow-left me-2"></i> Back to Dashboard</a>

    <div class="profile-container">
        <div class="profile-header">
            <h3><i class="fas fa-store me-2" style="color:#4ecdc4;"></i>Shop Profile Settings</h3>
            <p>Update your workshop details and branding</p>
        </div>

        <form action="UpdateProfileServlet" method="POST" enctype="multipart/form-data">

            <!-- Profile Image -->
            <div class="profile-image-wrapper">
                <img id="userPreview" src="<%= photo %>" class="profile-image" onerror="this.src='https://via.placeholder.com/110'">
                <div>
                    <label for="userImg" class="upload-btn">
                        <i class="fas fa-camera me-1"></i> Change Photo
                    </label>
                    <input type="file" id="userImg" name="userPhoto" hidden onchange="preview(event,'userPreview')">
                </div>
            </div>

            <!-- Form Grid -->
            <div class="form-grid">
                <div class="form-group">
                    <label><i class="fas fa-store"></i> Workshop Name *</label>
                    <input type="text" name="shopName" class="form-control" value="<%= shopName %>" required>
                </div>
                <div class="form-group">
                    <label><i class="fas fa-user"></i> Owner Name</label>
                    <input type="text" name="ownerName" class="form-control" value="<%= owner %>">
                </div>
                <div class="form-group">
                    <label><i class="fas fa-phone"></i> Phone Number</label>
                    <input type="tel" name="phone" class="form-control" value="<%= ph %>">
                </div>
                <div class="form-group">
                    <label><i class="fas fa-envelope"></i> Email</label>
                    <input type="email" name="email" class="form-control" value="<%= mail %>">
                </div>

                <!-- ✅ State Dropdown -->
                <div class="form-group">
                    <label><i class="fas fa-map-marker-alt"></i> State</label>
                    <div class="select-wrap">
                        <select name="state" id="stateSelect" class="form-select-custom" onchange="loadCities()">
                            <option value="">-- Select State --</option>
                        </select>
                    </div>
                </div>

                <!-- ✅ City Dropdown -->
                <div class="form-group">
                    <label><i class="fas fa-city"></i> City</label>
                    <div class="select-wrap">
                        <select name="city" id="citySelect" class="form-select-custom">
                            <option value="">-- Select State First --</option>
                        </select>
                    </div>
                </div>

                <div class="form-group full-width">
                    <label><i class="fas fa-address-card"></i> Address</label>
                    <textarea name="address" class="form-control" rows="2"><%= addr %></textarea>
                </div>
            </div>

            <!-- Branding -->
            <div class="branding-section">
                <div class="branding-card">
                    <h6><i class="fas fa-file-invoice"></i> Invoice Logo</h6>
                    <img id="logoPreview" src="<%= logo %>" class="preview-image" onerror="this.src='https://cdn-icons-png.flaticon.com/512/3198/3198336.png'">
                    <input type="file" name="shopLogo" class="file-input" onchange="preview(event,'logoPreview')">
                </div>
                <div class="branding-card">
                    <h6><i class="fas fa-qrcode"></i> Payment QR Code</h6>
                    <img id="qrPreview" src="<%= qr %>" class="preview-image" onerror="this.src='https://via.placeholder.com/150?text=Scan+to+Pay'">
                    <input type="file" name="paymentQR" class="file-input" onchange="preview(event,'qrPreview')">
                </div>
            </div>

            <button type="submit" class="submit-btn">
                <i class="fas fa-save me-2"></i> Save Changes
            </button>
        </form>
    </div>
</div>

<script>
    // ── India States & Cities ──
    var statesData = {
        "Andhra Pradesh":    ["Visakhapatnam","Vijayawada","Guntur","Nellore","Kurnool","Tirupati","Rajahmundry","Kakinada","Kadapa","Anantapur"],
        "Arunachal Pradesh": ["Itanagar","Naharlagun","Pasighat","Tezpur"],
        "Assam":             ["Guwahati","Silchar","Dibrugarh","Jorhat","Nagaon","Tinsukia","Tezpur","Bongaigaon"],
        "Bihar":             ["Patna","Gaya","Bhagalpur","Muzaffarpur","Darbhanga","Ara","Begusarai","Katihar"],
        "Chhattisgarh":      ["Raipur","Bhilai","Bilaspur","Korba","Durg","Rajnandgaon","Jagdalpur"],
        "Goa":               ["Panaji","Margao","Vasco da Gama","Mapusa","Ponda"],
        "Gujarat":           ["Ahmedabad","Surat","Vadodara","Rajkot","Bhavnagar","Jamnagar","Junagadh","Gandhinagar","Anand","Bharuch"],
        "Haryana":           ["Faridabad","Gurgaon","Rohtak","Hisar","Karnal","Panipat","Ambala","Sonipat","Yamunanagar","Panchkula"],
        "Himachal Pradesh":  ["Shimla","Mandi","Solan","Dharamshala","Hamirpur","Kullu","Manali","Bilaspur"],
        "Jharkhand":         ["Ranchi","Jamshedpur","Dhanbad","Bokaro","Deoghar","Phusro","Hazaribagh","Giridih"],
        "Karnataka":         ["Bengaluru","Mysuru","Hubballi","Mangaluru","Belagavi","Kalaburagi","Davanagere","Ballari","Tumkur","Shivamogga"],
        "Kerala":            ["Thiruvananthapuram","Kochi","Kozhikode","Thrissur","Kollam","Palakkad","Alappuzha","Kannur","Kottayam","Malappuram"],
        "Madhya Pradesh":    ["Indore","Bhopal","Jabalpur","Gwalior","Ujjain","Sagar","Dewas","Satna","Ratlam","Rewa"],
        "Maharashtra":       ["Mumbai","Pune","Nagpur","Thane","Nashik","Aurangabad","Solapur","Kolhapur","Amravati","Nanded"],
        "Manipur":           ["Imphal","Thoubal","Bishnupur","Churachandpur"],
        "Meghalaya":         ["Shillong","Tura","Jowai","Nongstoin"],
        "Mizoram":           ["Aizawl","Lunglei","Saiha","Champhai"],
        "Nagaland":          ["Kohima","Dimapur","Mokokchung","Tuensang"],
        "Odisha":            ["Bhubaneswar","Cuttack","Rourkela","Berhampur","Sambalpur","Puri","Balasore","Bhadrak"],
        "Punjab":            ["Ludhiana","Amritsar","Jalandhar","Patiala","Bathinda","Hoshiarpur","Mohali","Firozpur"],
        "Rajasthan":         ["Jaipur","Jodhpur","Udaipur","Kota","Ajmer","Bikaner","Alwar","Bharatpur","Sikar","Pali"],
        "Sikkim":            ["Gangtok","Namchi","Gyalshing","Mangan"],
        "Tamil Nadu":        ["Chennai","Coimbatore","Madurai","Tiruchirappalli","Salem","Tirunelveli","Tiruppur","Vellore","Erode","Thootukkudi","Dindigul","Thanjavur","Ranipet","Sivakasi","Karur","Udhagamandalam","Hosur","Nagercoil","Kanchipuram","Kumarapalayam"],
        "Telangana":         ["Hyderabad","Warangal","Nizamabad","Karimnagar","Khammam","Ramagundam","Mahbubnagar","Nalgonda"],
        "Tripura":           ["Agartala","Dharmanagar","Udaipur","Kailashahar"],
        "Uttar Pradesh":     ["Lucknow","Kanpur","Agra","Varanasi","Meerut","Allahabad","Ghaziabad","Noida","Firozabad","Bareilly","Aligarh","Moradabad","Gorakhpur","Saharanpur","Mathura"],
        "Uttarakhand":       ["Dehradun","Haridwar","Roorkee","Haldwani","Rudrapur","Kashipur","Rishikesh","Nainital"],
        "West Bengal":       ["Kolkata","Asansol","Siliguri","Durgapur","Bardhaman","Malda","Barasat","Krishnanagar","Howrah","Kharagpur"],
        "Delhi":             ["New Delhi","Delhi","Noida Extension","Dwarka","Rohini","Pitampura","Lajpat Nagar","Karol Bagh","Connaught Place","Saket"],
        "Jammu and Kashmir": ["Srinagar","Jammu","Anantnag","Baramulla","Sopore","Kathua"],
        "Ladakh":            ["Leh","Kargil"],
        "Andaman and Nicobar Islands": ["Port Blair","Car Nicobar"],
        "Chandigarh":        ["Chandigarh"],
        "Dadra and Nagar Haveli": ["Silvassa"],
        "Daman and Diu":     ["Daman","Diu"],
        "Lakshadweep":       ["Kavaratti"],
        "Puducherry":        ["Puducherry","Karaikal","Mahe","Yanam"]
    };

    var savedState = "<%= st.replace("\"","\\\"") %>";
    var savedCity  = "<%= ct.replace("\"","\\\"") %>";

    // Populate states
    window.onload = function() {
        var sel = document.getElementById('stateSelect');
        Object.keys(statesData).sort().forEach(function(s) {
            var opt = document.createElement('option');
            opt.value = s; opt.textContent = s;
            if(s === savedState) opt.selected = true;
            sel.appendChild(opt);
        });
        if(savedState) loadCities(savedCity);
    };

    function loadCities(preselect) {
        var state   = document.getElementById('stateSelect').value;
        var citySel = document.getElementById('citySelect');
        citySel.innerHTML = '<option value="">-- Select City --</option>';

        if(!state || !statesData[state]) return;

        statesData[state].sort().forEach(function(c) {
            var opt = document.createElement('option');
            opt.value = c; opt.textContent = c;
            if(c === (preselect || savedCity)) opt.selected = true;
            citySel.appendChild(opt);
        });
    }

    function preview(event, id) {
        var reader = new FileReader();
        reader.onload = function(e) { document.getElementById(id).src = e.target.result; };
        reader.readAsDataURL(event.target.files[0]);
    }

    document.addEventListener("DOMContentLoaded", function() {
        var p = new URLSearchParams(window.location.search);
        if(p.get('msg')==='success') {
            Swal.fire({icon:'success',title:'Saved!',text:'Profile updated successfully.',timer:3000,showConfirmButton:false});
        } else if(p.get('msg')==='error') {
            Swal.fire({icon:'error',title:'Error!',text:'Something went wrong.',confirmButtonColor:'#ff6b6b'});
        }
    });
</script>
</body>
</html>
 