 package com.bike.scheduler;

import com.bike.util.DBConnection;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import java.net.URLEncoder;
import java.sql.*;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;

@WebListener
public class ReminderScheduler implements ServletContextListener {

    private ScheduledExecutorService scheduler;

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        scheduler = Executors.newSingleThreadScheduledExecutor();

        // ✅ Every 24 hours check பண்ணும்
        scheduler.scheduleAtFixedRate(() -> {
            try {
                checkAndSendReminders();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }, 0, 24, TimeUnit.HOURS);

        System.out.println("✅ ReminderScheduler started!");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        if (scheduler != null) scheduler.shutdown();
    }

    private void checkAndSendReminders() throws Exception {
        System.out.println("🔔 Checking reminders...");

        try (Connection con = DBConnection.getConnection()) {

            // Pending payments fetch - created_at based on days
            String sql = "SELECT p.id, p.customer_id, p.owner_id, p.name, p.phone, " +
                         "p.bike_no, p.amount, p.status, p.reminder_count, " +
                         "p.last_reminder_date, p.created_at, " +
                         "DATEDIFF(CURDATE(), DATE(p.created_at)) AS days_since, " +
                         "sp.shop_name, sp.phone AS owner_phone " +
                         "FROM payments p " +
                         "LEFT JOIN shop_profiles sp ON sp.owner_id = p.owner_id " +
                         "WHERE p.status != 'Paid' AND p.is_deleted = 0 " +
                         "AND p.customer_id > 0";

            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                int paymentId    = rs.getInt("id");
                int customerId   = rs.getInt("customer_id");
                int ownerId      = rs.getInt("owner_id");
                String custName  = rs.getString("name");
                String phone     = rs.getString("phone");
                String bikeNo    = rs.getString("bike_no");
                double amount    = rs.getDouble("amount");
                int reminderCount = rs.getInt("reminder_count");
                int daysSince    = rs.getInt("days_since");
                String shopName  = rs.getString("shop_name") != null ? rs.getString("shop_name") : "BikeCare";
                String ownerPhone = rs.getString("owner_phone");

                // ✅ Day 1 - First reminder
                if (daysSince >= 1 && reminderCount == 0) {
                    sendReminder(con, paymentId, customerId, ownerId,
                        custName, phone, bikeNo, amount, shopName, 1,
                        "Hi " + custName + ",\n\n" +
                        "*Payment Due - " + shopName + "*\n" +
                        "Bill No: BMS-" + paymentId + "\n" +
                        "Bike: " + bikeNo + "\n" +
                        "Amount: Rs." + amount + "\n\n" +
                        "Kindly pay at your earliest convenience.\n" +
                        "Thank you! - BikeCare");
                }

                // ✅ Day 3 - Gentle reminder
                else if (daysSince >= 3 && reminderCount == 1) {
                    sendReminder(con, paymentId, customerId, ownerId,
                        custName, phone, bikeNo, amount, shopName, 3,
                        "Hi " + custName + ",\n\n" +
                        "*Gentle Reminder - " + shopName + "*\n" +
                        "Bill No: BMS-" + paymentId + "\n" +
                        "Bike: " + bikeNo + "\n" +
                        "Amount Due: Rs." + amount + "\n\n" +
                        "We noticed your payment is still pending.\n" +
                        "Please pay to avoid any inconvenience.\n" +
                        "Thank you! - BikeCare");
                }

                // ✅ Day 5 - Second reminder
                else if (daysSince >= 5 && reminderCount == 2) {
                    sendReminder(con, paymentId, customerId, ownerId,
                        custName, phone, bikeNo, amount, shopName, 5,
                        "Hi " + custName + ",\n\n" +
                        "*Second Reminder - " + shopName + "*\n" +
                        "Bill No: BMS-" + paymentId + "\n" +
                        "Bike: " + bikeNo + "\n" +
                        "Amount Due: Rs." + amount + "\n\n" +
                        "This is your second reminder for pending payment.\n" +
                        "Please pay immediately.\n" +
                        "Thank you! - BikeCare");
                }

                // ✅ Day 7 - Owner alert
                else if (daysSince >= 7 && reminderCount == 3 && ownerPhone != null) {
                    sendOwnerAlert(con, paymentId, customerId, ownerId,
                        custName, phone, bikeNo, amount, shopName,
                        ownerPhone, daysSince);
                }
            }
        }
    }

    private void sendReminder(Connection con, int paymentId, int customerId,
            int ownerId, String custName, String phone, String bikeNo,
            double amount, String shopName, int day, String message) throws Exception {

        // 1. Save to reminder_messages table (inbox like Gmail)
        PreparedStatement ins = con.prepareStatement(
            "INSERT INTO reminder_messages (payment_id, customer_id, owner_id, message, reminder_day, is_read) " +
            "VALUES (?, ?, ?, ?, ?, 0)");
        ins.setInt(1, paymentId);
        ins.setInt(2, customerId);
        ins.setInt(3, ownerId);
        ins.setString(4, message);
        ins.setInt(5, day);
        ins.executeUpdate();

        // 2. Set reminder_sent = 1 for dashboard popup
        PreparedStatement upd = con.prepareStatement(
            "UPDATE payments SET reminder_count = reminder_count + 1, " +
            "last_reminder_date = CURDATE(), reminder_sent = 1, reminder_viewed = 0 " +
            "WHERE id = ?");
        upd.setInt(1, paymentId);
        upd.executeUpdate();

        // 3. WhatsApp link log (actual sending requires WhatsApp Business API)
        String waUrl = "https://wa.me/91" + phone + "?text=" +
                       URLEncoder.encode(message, "UTF-8");
        System.out.println("📱 Day " + day + " Reminder WhatsApp URL for " + custName + ": " + waUrl);
    }

    private void sendOwnerAlert(Connection con, int paymentId, int customerId,
            int ownerId, String custName, String phone, String bikeNo,
            double amount, String shopName, String ownerPhone, int days) throws Exception {

        String ownerMsg = "*Payment Alert - " + shopName + "*\n\n" +
            "Customer: " + custName + "\n" +
            "Phone: " + phone + "\n" +
            "Bike: " + bikeNo + "\n" +
            "Amount: Rs." + amount + "\n" +
            "Pending since: " + days + " days\n\n" +
            "Please follow up with the customer.\n" +
            "Bill No: BMS-" + paymentId;

        // Save owner alert to reminder_messages
        PreparedStatement ins = con.prepareStatement(
            "INSERT INTO reminder_messages (payment_id, customer_id, owner_id, message, reminder_day, is_read) " +
            "VALUES (?, ?, ?, ?, 7, 0)");
        ins.setInt(1, paymentId);
        ins.setInt(2, customerId);
        ins.setInt(3, ownerId);
        ins.setString(4, "OWNER ALERT: " + ownerMsg);
        ins.executeUpdate();

        // Update reminder count
        PreparedStatement upd = con.prepareStatement(
            "UPDATE payments SET reminder_count = reminder_count + 1, " +
            "last_reminder_date = CURDATE() WHERE id = ?");
        upd.setInt(1, paymentId);
        upd.executeUpdate();

        String waUrl = "https://wa.me/91" + ownerPhone + "?text=" +
                       URLEncoder.encode(ownerMsg, "UTF-8");
        System.out.println("🚨 Day 7 Owner Alert WhatsApp URL: " + waUrl);
    }
}