 # 🔧 BikeCare – Digital Bike Workshop Management System

A complete digital solution for bike workshops — from service entry to billing and record management.

---

## 📌 Problem Statement

Many small bike workshops struggle with manual work:

- Notebooks for service records
- Calculators for billing
- WhatsApp for sharing details manually

This takes **10–15 minutes per customer**, and records can get lost or contain errors.

**BikeCare solves all these problems with a full digital workflow.**

---

## ✨ Features

| # | Feature | Description |
|---|---------|-------------|
| 1 | Service Entry | Mechanic enters customer details, service type, parts, and labour charges |
| 2 | Live Tracking | Customer tracks status: Pending → In Progress → Ready |
| 3 | WhatsApp Bill | Auto-generates bill and sends to customer via WhatsApp |
| 4 | Payment Tracking | Green = Paid, Red = Not Paid |
| 5 | Auto Reminder | Day 3 reminder → Day 5 second reminder → Day 7 owner alert |
| 6 | Service History | Customers see all past services from any shop |
| 7 | Multi-Shop Support | Shop owners see only their own customers |
| 8 | Multi-Language | English and Tamil language support |

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| IDE | Eclipse IDE Enterprise |
| Backend | Java – Servlets & JSP (Jakarta EE) |
| Frontend | HTML, CSS, JavaScript, Bootstrap 5 |
| Database | MySQL |
| DB Connector | MySQL Connector JAR |
| Server | Apache Tomcat |
| Build Tool | Maven |

---

## 👥 User Roles

### 🔵 Admin
- View and manage all users
- Block / Unblock shop owners
- View all bills and revenue stats
- Read contact messages

### 🟢 Shop Owner
- Add and manage customers
- Create service entries
- Generate and send WhatsApp bills
- Set auto reminders
- View payment status

### 🟡 Customer
- View own bike service status (live tracking)
- View invoices and service history
- Login via OTP
- View payment status

---

## 🗄️ Database Design

11 tables grouped into 4 categories:

**User Management:** `users`, `shop_profiles`, `shop_settings`, `owner_settings`

**Customer & Service:** `customers`, `service_entry`, `bike_service_tracking`

**Payment & Reminder:** `payments`, `reminder_messages`

**Communication:** `feedback`, `contact_messages`

All tables connected via foreign keys: `customer_id`, `owner_id`, `service_entry_id`, `payment_id`

---

## ⚙️ How It Works

```
Step 1 → Service Entry    : Mechanic enters service details
Step 2 → Live Tracking    : Customer tracks bike status in real-time
Step 3 → WhatsApp Bill    : Bill auto-generates and sends to customer
Step 4 → Payment Tracking : If unpaid, auto-reminders go out (Day 3 / 5 / 7)
```

---

## 🚀 How to Run Locally

1. Clone this repository
   ```bash
   git clone https://github.com/seemathi-s/Cloud-Based-Bike-Workshop-Management-System.git
   ```

2. Open in **Eclipse IDE Enterprise**

3. Import as **Dynamic Web Project**

4. Create MySQL database and import the SQL schema

5. Update DB credentials in `DBConnection.java`
   ```java
   // src/main/java/com/bike/util/DBConnection.java
   String url = "jdbc:mysql://localhost:3306/your_db_name";
   String user = "your_username";
   String password = "your_password";
   ```

6. Add `mysql-connector-j-9.5.0.jar` to `WEB-INF/lib/`

7. Deploy on **Apache Tomcat** and run

8. Open browser → `http://localhost:8080/your-project-name/`

---

## 📊 Benefits

- ✅ Save time — no more 10–15 minutes per customer
- ✅ Reduce errors — fully digital records
- ✅ Improve customer satisfaction — live tracking + WhatsApp bill
- ✅ Easy payment tracking — green/red status at a glance

---

## 👩‍💻 Developer

**Seema** — Full Stack Java Developer (Fresher)

Built with hands-on experience in Java Web Development using Servlets, JSP, and MySQL.

---

## 📄 License

This project is for educational purposes only.
