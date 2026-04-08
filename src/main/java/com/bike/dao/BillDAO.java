 package com.bike.dao;

import com.bike.model.Bill;
import com.bike.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BillDAO {

    // Get customer bills by owner (for reminder)
    public List<Bill> getCustomerBillsByOwner(int customerId, int ownerId) {
        List<Bill> bills = new ArrayList<>();

        String sql = "SELECT p.id, p.customer_id, p.name AS customer_name, p.phone, " +
                     "p.bike_no AS bike_number, p.amount, p.status, " +
                     "DATE(p.created_at) AS service_date, " +
                     "MAX(sp.shop_name) AS shop_name, " +
                     "GROUP_CONCAT(DISTINCT se.service_type ORDER BY se.id SEPARATOR ', ') AS service_types " +
                     "FROM payments p " +
                     "LEFT JOIN shop_profiles sp ON sp.owner_id = p.owner_id " +
                     "LEFT JOIN service_entry se ON se.payment_id = p.id " +
                     "WHERE p.customer_id = ? AND p.owner_id = ? AND p.is_deleted = 0 " +
                     "GROUP BY p.id, p.customer_id, p.name, p.phone, p.bike_no, p.amount, p.status, DATE(p.created_at) " +
                     "ORDER BY p.id DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, customerId);
            ps.setInt(2, ownerId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) { bills.add(mapBill(rs)); }
            System.out.println("Found " + bills.size() + " bills for customer " + customerId + " from owner " + ownerId);

        } catch (Exception e) { e.printStackTrace(); }
        return bills;
    }

    // Get all bills for customer
    public List<Bill> getCustomerBills(int customerId) {
        List<Bill> bills = new ArrayList<>();

        String sql = "SELECT p.id, p.customer_id, p.name AS customer_name, p.phone, " +
                     "p.bike_no AS bike_number, p.amount, p.status, " +
                     "DATE(p.created_at) AS service_date, " +
                     "MAX(sp.shop_name) AS shop_name, " +
                     "GROUP_CONCAT(DISTINCT se.service_type ORDER BY se.id SEPARATOR ', ') AS service_types " +
                     "FROM payments p " +
                     "LEFT JOIN shop_profiles sp ON sp.owner_id = p.owner_id " +
                     "LEFT JOIN service_entry se ON se.payment_id = p.id " +
                     "WHERE p.customer_id = ? AND p.is_deleted = 0 " +
                     "GROUP BY p.id, p.customer_id, p.name, p.phone, p.bike_no, p.amount, p.status, DATE(p.created_at) " +
                     "ORDER BY p.id DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, customerId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) { bills.add(mapBill(rs)); }
            System.out.println("Found " + bills.size() + " bills for customer " + customerId);

        } catch (Exception e) { e.printStackTrace(); }
        return bills;
    }

    private Bill mapBill(ResultSet rs) throws SQLException {
        Bill bill = new Bill();
        bill.setId(rs.getInt("id"));
        bill.setBillNo("BMS-" + rs.getInt("id"));
        bill.setCustomerId(rs.getInt("customer_id"));
        bill.setCustomerName(rs.getString("customer_name"));
        bill.setPhone(rs.getString("phone"));
        bill.setBikeNumber(rs.getString("bike_number"));
        bill.setShopName(rs.getString("shop_name") != null ? rs.getString("shop_name") : "Bike Smart");
        bill.setServiceDate(rs.getString("service_date"));
        bill.setAmount(rs.getDouble("amount"));
        bill.setServiceType(rs.getString("service_types") != null ? rs.getString("service_types") : "General Service");
        bill.setStatus(rs.getString("status") != null ? rs.getString("status") : "Pending");
        bill.setPaymentId(rs.getInt("id"));
        return bill;
    }
}
