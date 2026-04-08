  <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Service Entry - BikeCare</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *{margin:0;padding:0;box-sizing:border-box;font-family:'Poppins',sans-serif;}
        body{background:#f0f2f5;color:#333;min-height:100vh;}
        .navbar{background:#fff;padding:1rem 5%;position:fixed;width:100%;top:0;z-index:1000;display:flex;justify-content:space-between;align-items:center;border-bottom:1px solid #e0e0e0;box-shadow:0 2px 10px rgba(0,0,0,0.05);}
        .logo{display:flex;align-items:center;gap:10px;font-size:1.8rem;font-weight:700;background:linear-gradient(45deg,#ff6b6b,#4ecdc4);-webkit-background-clip:text;-webkit-text-fill-color:transparent;text-decoration:none;}
        .nav-links{display:flex;align-items:center;gap:20px;}
        .nav-links a{color:#555;text-decoration:none;padding:8px 15px;transition:0.3s;font-weight:500;}
        .nav-links a:hover{color:#4ecdc4;}
        .user-info{display:flex;align-items:center;gap:15px;padding:5px 15px;background:#f8f9fa;border-radius:50px;border:1px solid #e0e0e0;}
        .user-info span{color:#4ecdc4;font-weight:600;}
        .logout-btn{color:#ff6b6b;padding:5px 15px;border-left:1px solid #e0e0e0;text-decoration:none;font-weight:500;}
        .main-container{padding:100px 5% 50px;background:#f0f2f5;min-height:100vh;}
        .back-btn{background:transparent;border:1px solid #4ecdc4;color:#4ecdc4;padding:10px 25px;border-radius:50px;text-decoration:none;font-weight:500;transition:0.3s;display:inline-block;margin-bottom:20px;}
        .back-btn:hover{background:#4ecdc4;color:white;}
        .main-card{background:white;border-radius:20px;border:none;box-shadow:0 10px 30px rgba(0,0,0,0.05);overflow:hidden;}
        .card-header{background:white;padding:20px 25px;border-bottom:1px solid #e0e0e0;}
        .card-header h5{color:#333;font-weight:600;margin:0;}
        .card-header h5 i{color:#4ecdc4;margin-right:10px;}
        .search-section{background:#f8f9fa;padding:20px;border-radius:15px;margin-bottom:25px;}
        .search-input{background:white;border:1px solid #e0e0e0;border-radius:50px;padding:12px 20px;width:100%;}
        .search-input:focus{border-color:#4ecdc4;outline:none;box-shadow:0 0 0 3px rgba(78,205,196,0.1);}
        .find-btn{background:linear-gradient(45deg,#ff6b6b,#4ecdc4);border:none;color:white;padding:12px 30px;border-radius:50px;font-weight:600;transition:0.3s;width:100%;}
        .find-btn:hover{transform:translateY(-2px);box-shadow:0 5px 15px rgba(255,107,107,0.2);}
        .customer-card{background:#fff;border-radius:15px;padding:25px;margin-bottom:30px;box-shadow:0 4px 12px rgba(0,0,0,0.08);border:1px solid #e0e0e0;}
        .customer-card h6{color:#4ecdc4;font-weight:700;margin-bottom:20px;font-size:1.1rem;letter-spacing:0.5px;border-bottom:2px solid #4ecdc4;padding-bottom:10px;display:inline-block;}
        .profile-item{background:#f8f9fa;padding:15px;border-radius:12px;border-left:4px solid #4ecdc4;transition:0.3s;height:100%;}
        .profile-item:hover{transform:translateY(-3px);box-shadow:0 5px 15px rgba(78,205,196,0.15);}
        .profile-label{color:#666;font-size:0.75rem;text-transform:uppercase;letter-spacing:0.5px;font-weight:600;display:block;margin-bottom:5px;}
        .profile-value{color:#000;font-weight:700;font-size:1.2rem;margin:0;line-height:1.3;}
        .section-title{color:#333;font-weight:600;margin:25px 0 15px;}
        .section-title i{color:#4ecdc4;margin-right:10px;}
        .form-select,.form-control{background:#f8f9fa;border:1px solid #e0e0e0;border-radius:10px;padding:12px 15px;}
        .form-select:focus,.form-control:focus{border-color:#4ecdc4;box-shadow:0 0 0 3px rgba(78,205,196,0.1);}
        .table{color:#333;}
        .table thead th{background:#f8f9fa;color:#4ecdc4;border-bottom:2px solid #e0e0e0;font-weight:600;padding:15px;}
        .table td{padding:15px;border-bottom:1px solid #e0e0e0;vertical-align:middle;}
        .remove-btn{color:#ff6b6b;background:transparent;border:none;font-size:1.2rem;cursor:pointer;transition:0.3s;}
        .remove-btn:hover{color:#ff4757;transform:scale(1.1);}
        .add-btn{background:transparent;border:2px dashed #4ecdc4;color:#4ecdc4;padding:10px 25px;border-radius:50px;font-weight:500;transition:0.3s;margin:20px 0;}
        .add-btn:hover{background:#4ecdc4;color:white;}
        .total-box{background:linear-gradient(45deg,#ff6b6b,#4ecdc4);color:white;padding:20px;border-radius:15px;margin:20px 0;}
        .total-box .label{font-size:0.9rem;opacity:0.9;}
        .total-box .amount{font-size:2rem;font-weight:700;}
        .submit-btn{background:linear-gradient(45deg,#ff6b6b,#4ecdc4);border:none;color:white;padding:15px 40px;border-radius:50px;font-weight:600;font-size:1.1rem;transition:0.3s;width:100%;}
        .submit-btn:hover{transform:translateY(-3px);box-shadow:0 8px 25px rgba(255,107,107,0.3);}
        .found-badge{position:fixed;top:80px;right:20px;background:#2ecc71;color:white;padding:12px 25px;border-radius:50px;font-weight:600;z-index:2000;box-shadow:0 4px 15px rgba(0,0,0,0.2);display:none;animation:slideIn 0.5s;}
        @keyframes slideIn{from{transform:translateX(100%);}to{transform:translateX(0);}}
    </style>
</head>
<body>

    <div id="foundBadge" class="found-badge">
        <i class="fas fa-check-circle me-2"></i> Customer Details Loaded!
    </div>

    <nav class="navbar">
        <a href="index.jsp" class="logo"><i class="fas fa-motorcycle"></i><span>BikeCare</span></a>
        <div class="nav-links">
            <a href="ownerDashboard">Dashboard</a>
            <a href="addcustomer.jsp">Add Customer</a>
            <div class="user-info">
                <span><i class="fas fa-user-circle"></i> ${sessionScope.userName} (OWNER)</span>
                <a href="LogoutServlet" class="logout-btn">Logout</a>
            </div>
        </div>
    </nav>

    <div class="main-container">
        <div class="container">
            <a href="ownerDashboard" class="back-btn mb-4">
                <i class="fas fa-arrow-left me-2"></i> Back to Dashboard
            </a>

            <div class="main-card">
                <div class="card-header">
                    <h5><i class="fas fa-file-invoice"></i> Service Entry & Billing</h5>
                </div>

                <div class="p-4">
                    <form action="ServiceServlet" method="POST" id="serviceForm">

                        <!-- Search -->
                        <div class="search-section">
                            <div class="row g-3">
                                <div class="col-md-10">
                                    <input type="text" id="universalSearch" class="search-input"
                                           placeholder="Search by Bike Number or Phone...">
                                </div>
                                <div class="col-md-2">
                                    <button type="button" class="find-btn" onclick="findCustomer()">
                                        <i class="fas fa-search me-2"></i> FIND
                                    </button>
                                </div>
                            </div>
                        </div>

                        <!-- Hidden Fields -->
                        <input type="hidden" id="custIdField" name="customerId">
                        <input type="hidden" id="hiddenName" name="customerName">
                        <input type="hidden" id="hiddenPhone" name="phone">
                        <input type="hidden" id="hiddenBikeNo" name="bikeNumber">
                        <input type="hidden" id="hiddenModel" name="bikeModel">

                        <!-- Customer Profile -->
                        <div class="customer-card" id="customerInfo">
                            <h6><i class="fas fa-user-circle"></i> CUSTOMER PROFILE</h6>
                            <div class="row g-4">
                                <div class="col-md-3"><div class="profile-item"><span class="profile-label">Customer Name</span><h5 class="profile-value" id="dispName">---</h5></div></div>
                                <div class="col-md-3"><div class="profile-item"><span class="profile-label">Phone Number</span><h5 class="profile-value" id="dispPhone">---</h5></div></div>
                                <div class="col-md-3"><div class="profile-item"><span class="profile-label">Bike Number</span><h5 class="profile-value" id="dispBikeNo">---</h5></div></div>
                                <div class="col-md-3"><div class="profile-item"><span class="profile-label">Bike Model</span><h5 class="profile-value" id="dispModel">---</h5></div></div>
                            </div>
                        </div>

                        <!-- Service Details -->
                        <h6 class="section-title"><i class="fas fa-tools"></i> SERVICE DETAILS</h6>
                        <div class="row g-4 mb-4">
                            <div class="col-md-6">
                                <label class="form-label">Service Type</label>
                                <select name="serviceType" class="form-select">
                                    <option value="General Service">General Service</option>
                                    <option value="Oil Change">Oil Change</option>
                                    <option value="Water Wash">Water Wash</option>
                                    <option value="Brake Repair">Brake Repair</option>
                                    <option value="Engine Work">Engine Work</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Service Date</label>
                                <input type="date" name="serviceDate" id="serviceDate" class="form-control" required>
                            </div>
                        </div>

                        <!-- Service Items Table -->
                        <h6 class="section-title"><i class="fas fa-list"></i> SERVICE ITEMS</h6>
                        <div class="table-responsive">
                            <table class="table">
                                <thead>
                                    <tr>
                                        <th>Description</th>
                                        <th>Part Cost (₹)</th>
                                        <th>Labour (₹)</th>
                                        <th></th>
                                    </tr>
                                </thead>
                                <tbody id="productRows">
                                    <tr>
                                        <td><input type="text" name="productName" class="form-control" placeholder="e.g. Engine Oil" required></td>
                                        <td><input type="number" name="productCost" class="form-control cost-input" value="0" min="0" oninput="calculateTotal()"></td>
                                        <td><input type="number" name="rowLabourCost" class="form-control labour-input" value="0" min="0" oninput="calculateTotal()"></td>
                                        <td><button type="button" class="remove-btn" onclick="removeRow(this)"><i class="fas fa-times-circle"></i></button></td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>

                        <button type="button" class="add-btn" onclick="addRow()">
                            <i class="fas fa-plus-circle me-2"></i> Add Another Item
                        </button>

                        <div class="total-box d-flex justify-content-between align-items-center">
                            <div><span class="label">Items Count</span><br><span id="itemCount">1</span></div>
                            <div class="text-end"><span class="label">GRAND TOTAL</span><br><span class="amount">₹ <span id="finalTotal">0.00</span></span></div>
                        </div>

                        <button type="submit" class="submit-btn">
                            <i class="fas fa-check-double me-2"></i> COMPLETE SERVICE ENTRY
                        </button>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <script>
        window.onload = function() {
            document.getElementById('serviceDate').valueAsDate = new Date();
            calculateTotal();
        };

        function findCustomer() {
            let query = document.getElementById("universalSearch").value;
            if(query.trim() === "") { Swal.fire("Attention","Please enter Bike Number or Phone!","warning"); return; }
            fetch('SearchCustomerServlet?searchQuery=' + encodeURIComponent(query))
            .then(r => r.json())
            .then(data => {
                if(data.found) {
                    document.getElementById("dispName").innerText = data.name;
                    document.getElementById("dispPhone").innerText = data.phone;
                    document.getElementById("dispBikeNo").innerText = data.bikeno;
                    document.getElementById("dispModel").innerText = data.model;
                    document.getElementById("custIdField").value = data.id;
                    document.getElementById("hiddenName").value = data.name;
                    document.getElementById("hiddenPhone").value = data.phone;
                    document.getElementById("hiddenBikeNo").value = data.bikeno;
                    document.getElementById("hiddenModel").value = data.model;
                    document.getElementById("foundBadge").style.display = "block";
                    setTimeout(() => document.getElementById("foundBadge").style.display = "none", 3000);
                } else {
                    Swal.fire("Not Found","No customer found!","error");
                    clearFields();
                }
            }).catch(err => console.error("Error:", err));
        }

        function clearFields() {
            ['dispName','dispPhone','dispBikeNo','dispModel'].forEach(id => document.getElementById(id).innerText = '---');
            ['custIdField','hiddenName','hiddenPhone','hiddenBikeNo','hiddenModel'].forEach(id => document.getElementById(id).value = '');
        }

        function calculateTotal() {
            let total = 0, count = 0;
            document.querySelectorAll('#productRows tr').forEach(row => {
                let p = parseFloat(row.querySelector('.cost-input').value) || 0;
                let l = parseFloat(row.querySelector('.labour-input').value) || 0;
                total += p + l; count++;
            });
            document.getElementById('finalTotal').innerText = total.toFixed(2);
            document.getElementById('itemCount').innerText = count;
        }

        function addRow(name='', cost=0, labour=0) {
            const row = `<tr>
                <td><input type="text" name="productName" class="form-control" placeholder="Service/Part Name" value="${name}" required></td>
                <td><input type="number" name="productCost" class="form-control cost-input" value="${cost}" min="0" oninput="calculateTotal()"></td>
                <td><input type="number" name="rowLabourCost" class="form-control labour-input" value="${labour}" min="0" oninput="calculateTotal()"></td>
                <td><button type="button" class="remove-btn" onclick="removeRow(this)"><i class="fas fa-times-circle"></i></button></td>
            </tr>`;
            document.getElementById('productRows').insertAdjacentHTML('beforeend', row);
            calculateTotal();
        }

        function removeRow(btn) {
            if(document.querySelectorAll('#productRows tr').length > 1) {
                btn.closest('tr').remove(); calculateTotal();
            } else { Swal.fire("Info","At least one item required!","info"); }
        }

        document.getElementById('serviceForm').onsubmit = function(e) {
            if(!document.getElementById('custIdField').value) {
                e.preventDefault();
                Swal.fire("Customer Required","Please find a customer first!","warning");
            }
        };

        const urlParams = new URLSearchParams(window.location.search);
        if(urlParams.get('status') === 'success') {
            Swal.fire({ title:"Success!", text:"Service entry saved successfully!", icon:"success", confirmButtonColor:"#4ecdc4" })
            .then(() => window.location.href = "serviceEntry.jsp");
        }
    </script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
  