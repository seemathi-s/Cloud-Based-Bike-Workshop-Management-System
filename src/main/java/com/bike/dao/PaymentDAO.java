 package com.bike.dao;

import java.sql.*;
import java.util.*;
import com.bike.model.Payment;
import com.bike.util.DBConnection;

public class PaymentDAO {

    // 1. Fetch All Payments for a Specific Owner
    public List<Payment> getAllPaymentsByOwner(int ownerId) {
        List<Payment> list = new ArrayList<>();
        // ✅ created_at add பண்ணினேன்
        String sql = "SELECT id, customer_id, name, phone, bike_no, amount, status, owner_id, created_at " +
                     "FROM payments WHERE owner_id = ? AND is_deleted = 0 ORDER BY id DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, ownerId);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Payment p = new Payment();
                p.setId(rs.getInt("id"));
                p.setCustomerId(rs.getInt("customer_id"));
                p.setName(rs.getString("name"));
                p.setPhone(rs.getString("phone"));
                p.setBikeNo(rs.getString("bike_no"));
                p.setAmount(rs.getDouble("amount"));
                p.setStatus(rs.getString("status"));
                p.setOwnerId(rs.getInt("owner_id"));
                p.setCreatedAt(rs.getTimestamp("created_at")); // ✅ NEW
                list.add(p);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 2. Mark Payment as Paid
    public boolean updateStatus(int id, String status) {
        boolean f = false;
        try (Connection con = DBConnection.getConnection()) {
            String sql = "UPDATE payments SET status = ? WHERE id = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, status);
            ps.setInt(2, id);
            if (ps.executeUpdate() == 1) f = true;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }

    // 3. Delete Payment Record
    public boolean deletePayment(int id) {
        boolean f = false;
        try (Connection con = DBConnection.getConnection()) {
            String sql = "DELETE FROM payments WHERE id = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, id);
            if (ps.executeUpdate() == 1) f = true;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }

    // 4. Get Payment by ID
    public Payment getPaymentById(int id) {
        Payment p = null;
        String sql = "SELECT id, customer_id, name, phone, bike_no, amount, status, owner_id, created_at " +
                     "FROM payments WHERE id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();

            if(rs.next()) {
                p = new Payment();
                p.setId(rs.getInt("id"));
                p.setCustomerId(rs.getInt("customer_id"));
                p.setName(rs.getString("name"));
                p.setPhone(rs.getString("phone"));
                p.setBikeNo(rs.getString("bike_no"));
                p.setAmount(rs.getDouble("amount"));
                p.setStatus(rs.getString("status"));
                p.setOwnerId(rs.getInt("owner_id"));
                p.setCreatedAt(rs.getTimestamp("created_at")); // ✅ NEW
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return p;
    }
}