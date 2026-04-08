 <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Send Reminder</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }

        body {
            background: rgba(0,0,0,0.6);
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 100vh;
            backdrop-filter: blur(4px);
        }

        .popup-card {
            width: 520px;
            background: white;
            border-radius: 20px;
            box-shadow: 0 25px 60px rgba(0,0,0,0.3);
            overflow: hidden;
            animation: slideIn 0.3s ease;
        }

        @keyframes slideIn {
            from { transform: translateY(-30px); opacity: 0; }
            to   { transform: translateY(0);     opacity: 1; }
        }

        /* HEADER */
        .popup-header {
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
            color: white;
            padding: 24px 28px;
            display: flex;
            align-items: center;
            gap: 14px;
        }

        .header-icon {
            width: 48px; height: 48px;
            background: rgba(255,255,255,0.2);
            border-radius: 12px;
            display: flex; align-items: center; justify-content: center;
            font-size: 1.4rem;
        }

        .popup-header h4 { font-weight: 700; margin:0; font-size:1.2rem; }
        .popup-header p  { margin:0; font-size:0.82rem; opacity:0.85; }

        /* BODY */
        .popup-body { padding: 24px 28px; }

        /* INVOICE CARD */
        .invoice-card {
            background: #f8f9fa;
            border: 1px solid #e0e0e0;
            border-radius: 14px;
            overflow: hidden;
            margin-bottom: 20px;
        }

        .invoice-card-header {
            background: linear-gradient(45deg, rgba(255,107,107,0.08), rgba(78,205,196,0.08));
            padding: 12px 16px;
            border-bottom: 1px solid #e0e0e0;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .bill-no {
            font-weight: 700; font-size: 0.95rem;
            color: #4ecdc4;
            background: #e6f7f5;
            padding: 4px 12px;
            border-radius: 8px;
        }

        .status-badge-pending {
            background: #fff0f0; color: #ff6b6b;
            border: 1px solid #ffb3b3;
            padding: 4px 12px; border-radius: 50px;
            font-size: 0.75rem; font-weight: 600;
        }

        .status-badge-paid {
            background: #e6f7f5; color: #4ecdc4;
            border: 1px solid #b2ebe8;
            padding: 4px 12px; border-radius: 50px;
            font-size: 0.75rem; font-weight: 600;
        }

        /* INFO ROWS */
        .info-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 0;
        }

        .info-item {
            padding: 12px 16px;
            border-bottom: 1px solid #e9ecef;
            border-right: 1px solid #e9ecef;
        }

        .info-item:nth-child(2n) { border-right: none; }
        .info-item:nth-last-child(-n+2) { border-bottom: none; }

        .info-label {
            font-size: 0.68rem; font-weight: 600;
            color: #999; text-transform: uppercase;
            letter-spacing: 0.05em; margin-bottom: 4px;
        }

        .info-value {
            font-size: 0.88rem; font-weight: 600; color: #333;
        }

        .amount-value {
            font-size: 1rem; font-weight: 700;
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        /* CUSTOMER ROW */
        .customer-row {
            padding: 12px 16px;
            border-top: 1px solid #e0e0e0;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .customer-avatar {
            width: 36px; height: 36px;
            border-radius: 50%;
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
            display: flex; align-items: center; justify-content: center;
            color: white; font-weight: 700; font-size: 0.9rem;
            flex-shrink: 0;
        }

        .customer-name { font-weight: 600; font-size: 0.88rem; color: #333; }
        .customer-phone { font-size: 0.75rem; color: #999; }

        /* BUTTONS */
        .btn-send {
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
            color: white; border: none;
            padding: 13px; border-radius: 50px;
            font-weight: 600; font-size: 0.9rem;
            width: 100%; cursor: pointer;
            transition: 0.2s; margin-bottom: 10px;
            font-family: 'Poppins', sans-serif;
            display: flex; align-items: center; justify-content: center; gap: 8px;
        }

        .btn-send:hover { opacity: 0.9; transform: translateY(-1px); }

        .btn-cancel {
            background: #f8f9fa; color: #555;
            border: 1px solid #e0e0e0;
            padding: 12px; border-radius: 50px;
            font-weight: 500; font-size: 0.875rem;
            width: 100%; cursor: pointer;
            transition: 0.2s;
            font-family: 'Poppins', sans-serif;
        }

        .btn-cancel:hover { background: #e9ecef; }

        .whatsapp-note {
            text-align: center;
            font-size: 0.75rem;
            color: #aaa;
            margin-top: 12px;
        }

        .whatsapp-note i { color: #25D366; margin-right: 4px; }
    </style>
</head>
<body>
    <%
        String billNo      = (String) request.getAttribute("billNo");
        String custName    = (String) request.getAttribute("customerName");
        String phone       = (String) request.getAttribute("phone");
        Object amountObj   = request.getAttribute("amount");
        Object payIdObj    = request.getAttribute("paymentId");
        Object custIdObj   = request.getAttribute("customerId");
        Object ownerIdObj  = request.getAttribute("ownerId");

        // Extra fields from SendReminderServlet
        String shopName    = (String) request.getAttribute("shopName");
        String serviceType = (String) request.getAttribute("serviceType");
        String serviceDate = (String) request.getAttribute("serviceDate");
        String status      = (String) request.getAttribute("status");

        // Defaults
        if(shopName    == null) shopName    = "Bike Smart";
        if(serviceType == null) serviceType = "General Service";
        if(serviceDate == null) serviceDate = "-";
        if(status      == null) status      = "Pending";

        String initial = (custName != null && !custName.isEmpty())
                         ? String.valueOf(custName.charAt(0)).toUpperCase() : "C";
        boolean isPaid = "Paid".equalsIgnoreCase(status) || "PAID".equalsIgnoreCase(status);
    %>

    <div class="popup-card">
        <!-- HEADER -->
        <div class="popup-header">
            <div class="header-icon"><i class="fas fa-bell"></i></div>
            <div>
                <h4>Payment Reminder</h4>
                <p>Review bill details before sending reminder</p>
            </div>
        </div>

        <!-- BODY -->
        <div class="popup-body">

            <!-- INVOICE CARD -->
            <div class="invoice-card">
                <!-- Bill No + Status -->
                <div class="invoice-card-header">
                    <span class="bill-no"><%= billNo %></span>
                    <span class="<%= isPaid ? "status-badge-paid" : "status-badge-pending" %>">
                        <%= status.toUpperCase() %>
                    </span>
                </div>

                <!-- Info Grid -->
                <div class="info-grid">
                    <div class="info-item">
                        <div class="info-label">📅 Date</div>
                        <div class="info-value"><%= serviceDate %></div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">🏪 Shop Name</div>
                        <div class="info-value"><%= shopName %></div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">🔧 Service Type</div>
                        <div class="info-value"><%= serviceType %></div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">💰 Amount</div>
                        <div class="info-value amount-value">₹<%= amountObj %></div>
                    </div>
                </div>

                <!-- Customer Row -->
                <div class="customer-row">
                    <div class="customer-avatar"><%= initial %></div>
                    <div>
                        <div class="customer-name"><%= custName %></div>
                        <div class="customer-phone"><i class="fas fa-phone-alt me-1"></i><%= phone %></div>
                    </div>
                </div>
            </div>

            <!-- FORM -->
            <form action="SendReminderServlet" method="post">
                <input type="hidden" name="paymentId"  value="<%= payIdObj %>">
                <input type="hidden" name="customerId" value="<%= custIdObj %>">
                <input type="hidden" name="ownerId"    value="<%= ownerIdObj %>">

                <button type="submit" name="action" value="send" class="btn-send">
                    <i class="fas fa-paper-plane"></i> Send Reminder
                </button>
                <button type="submit" name="action" value="cancel" class="btn-cancel">
                    Cancel
                </button>
            </form>

            <div class="whatsapp-note">
                <i class="fab fa-whatsapp"></i> Reminder will be noted in payment records
            </div>
        </div>
    </div>
</body>
</html>
 