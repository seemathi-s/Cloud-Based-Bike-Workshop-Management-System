 package com.bike.dao;

import com.bike.model.Customer;
import com.bike.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
 
 
import com.bike.model.Bill;  // Make sure Bill class exists

public class CustomerDAO {
    
    // ========== CHECK METHODS ==========
    
    // Check if customer already added for this owner
    public boolean isCustomerAddedForOwner(int customerId, int ownerId) {
        String sql = "SELECT COUNT(*) FROM customers WHERE id = ? AND owner_id = ?";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, customerId);
            ps.setInt(2, ownerId);
            ResultSet rs = ps.executeQuery();
            
            if(rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch(Exception e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Check if customer has service history
    public boolean hasServiceHistory(int customerId) {
        String sql = "SELECT COUNT(*) FROM service_entry WHERE customer_id = ?";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, customerId);
            ResultSet rs = ps.executeQuery();
            
            if(rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch(Exception e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // ========== ADD METHODS ==========
    
    // Add customer with existing user ID (user already has account)
    public void addCustomerWithExistingId(int customerId, String name, String phone, String email,
                                         String bikeModel, String bikeNumber, String serviceDate, int ownerId) {
        String sql = "INSERT INTO customers (id, name, phone, email, bike_model, bike_number, service_date, owner_id) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, customerId);
            ps.setString(2, name);
            ps.setString(3, phone);
            ps.setString(4, email != null ? email : "");
            ps.setString(5, bikeModel);
            ps.setString(6, bikeNumber);
            ps.setString(7, serviceDate);
            ps.setInt(8, ownerId);
            ps.executeUpdate();
            
        } catch(Exception e) {
            e.printStackTrace();
        }
    }
    
    // Add new customer (no existing user account)
    public void addNewCustomer(int customerId, String name, String phone, String email,
                              String bikeModel, String bikeNumber, String serviceDate, int ownerId) {
        addCustomerWithExistingId(customerId, name, phone, email, bikeModel, bikeNumber, serviceDate, ownerId);
    }
    
    // ========== GET METHODS ==========
    
    // Get all customers for owner (including both types)
    public List<Customer> getAllCustomersForOwner(int ownerId) {
        List<Customer> list = new ArrayList<>();
        String sql = "SELECT c.*, u.username, u.is_password_set " +
                     "FROM customers c " +
                     "LEFT JOIN users u ON c.id = u.id " +
                     "WHERE c.owner_id = ? " +
                     "ORDER BY c.id DESC";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, ownerId);
            ResultSet rs = ps.executeQuery();
            
            while(rs.next()) {
                Customer cust = new Customer();
                cust.setId(rs.getInt("id"));
                cust.setName(rs.getString("name"));
                cust.setPhone(rs.getString("phone"));
                cust.setEmail(rs.getString("email"));
                cust.setBikeModel(rs.getString("bike_model"));
                cust.setBikeNumber(rs.getString("bike_number"));
                cust.setServiceDate(rs.getString("service_date"));
                cust.setOwnerId(rs.getInt("owner_id"));
                cust.setUsername(rs.getString("username"));
                cust.setIsPasswordSet(rs.getInt("is_password_set"));
                list.add(cust);
            }
        } catch(Exception e) {
            e.printStackTrace();
        }
        return list;
    }
    
    // Get customer by ID
    public Customer getCustomerById(int id) {
        Customer cust = null;
        String sql = "SELECT * FROM customers WHERE id = ?";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            
            if(rs.next()) {
                cust = new Customer();
                cust.setId(rs.getInt("id"));
                cust.setName(rs.getString("name"));
                cust.setPhone(rs.getString("phone"));
                cust.setEmail(rs.getString("email"));
                cust.setBikeModel(rs.getString("bike_model"));
                cust.setBikeNumber(rs.getString("bike_number"));
                cust.setServiceDate(rs.getString("service_date"));
                cust.setOwnerId(rs.getInt("owner_id"));
            }
        } catch(Exception e) {
            e.printStackTrace();
        }
        return cust;
    }
    
    // Get customer by phone number
    public Customer getCustomerByPhone(String phone) {
        Customer cust = null;
        String sql = "SELECT * FROM customers WHERE phone = ?";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setString(1, phone);
            ResultSet rs = ps.executeQuery();
            
            if(rs.next()) {
                cust = new Customer();
                cust.setId(rs.getInt("id"));
                cust.setName(rs.getString("name"));
                cust.setPhone(rs.getString("phone"));
                cust.setEmail(rs.getString("email"));
                cust.setBikeModel(rs.getString("bike_model"));
                cust.setBikeNumber(rs.getString("bike_number"));
                cust.setServiceDate(rs.getString("service_date"));
                cust.setOwnerId(rs.getInt("owner_id"));
            }
        } catch(Exception e) {
            e.printStackTrace();
        }
        return cust;
    }
    
    // ========== OWNER DASHBOARD STATS METHODS ==========
    
    // Get total customers count for owner
    public int getTotalCustomers(int ownerId) {
        String sql = "SELECT COUNT(*) FROM customers WHERE owner_id = ?";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, ownerId);
            ResultSet rs = ps.executeQuery();
            
            if(rs.next()) {
                return rs.getInt(1);
            }
        } catch(Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    // Get total bikes count (unique) for owner
    public int getTotalBikes(int ownerId) {
        String sql = "SELECT COUNT(DISTINCT bike_number) FROM customers WHERE owner_id = ?";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, ownerId);
            ResultSet rs = ps.executeQuery();
            
            if(rs.next()) {
                return rs.getInt(1);
            }
        } catch(Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    // Get services this month
    public int getServicesThisMonth(int ownerId) {
        String sql = "SELECT COUNT(*) FROM service_entry s " +
                     "JOIN customers c ON s.customer_id = c.id " +
                     "WHERE c.owner_id = ? " +
                     "AND MONTH(s.service_date) = MONTH(CURRENT_DATE()) " +
                     "AND YEAR(s.service_date) = YEAR(CURRENT_DATE())";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, ownerId);
            ResultSet rs = ps.executeQuery();
            
            if(rs.next()) {
                return rs.getInt(1);
            }
        } catch(Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    // Get pending services count
    public int getPendingServices(int ownerId) {
        String sql = "SELECT COUNT(*) FROM service_entry s " +
                     "JOIN customers c ON s.customer_id = c.id " +
                     "WHERE c.owner_id = ? AND s.status = 'Pending'";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, ownerId);
            ResultSet rs = ps.executeQuery();
            
            if(rs.next()) {
                return rs.getInt(1);
            }
        } catch(Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    // ========== UPDATE METHODS ==========
    
    // Update customer details
    public boolean updateCustomer(int customerId, String name, String phone, String email,
                                  String bikeModel, String bikeNumber) {
        String sql = "UPDATE customers SET name = ?, phone = ?, email = ?, bike_model = ?, bike_number = ? WHERE id = ?";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setString(1, name);
            ps.setString(2, phone);
            ps.setString(3, email);
            ps.setString(4, bikeModel);
            ps.setString(5, bikeNumber);
            ps.setInt(6, customerId);
            
            return ps.executeUpdate() > 0;
        } catch(Exception e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Update service date
    public boolean updateServiceDate(int customerId, String serviceDate) {
        String sql = "UPDATE customers SET service_date = ? WHERE id = ?";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setString(1, serviceDate);
            ps.setInt(2, customerId);
            
            return ps.executeUpdate() > 0;
        } catch(Exception e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // ========== DELETE METHODS ==========
    
    // Delete customer (soft delete) - Add is_deleted column first if needed
    public boolean deleteCustomer(int customerId) {
        // First check if is_deleted column exists, if not, use hard delete
        String sql = "UPDATE customers SET is_deleted = 1 WHERE id = ?";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, customerId);
            
            return ps.executeUpdate() > 0;
        } catch(Exception e) {
            // If column doesn't exist, fallback to hard delete
            return hardDeleteCustomer(customerId);
        }
    }
    
    // Hard delete (use carefully!)
    public boolean hardDeleteCustomer(int customerId) {
        String sql = "DELETE FROM customers WHERE id = ?";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, customerId);
            
            return ps.executeUpdate() > 0;
        } catch(Exception e) {
            e.printStackTrace();
        }
        return false;
    }
 // ========== NEW METHOD: Get customer with bills from service_entry ==========
    public Customer getCustomerWithBills(int customerId) {
        Customer cust = null;
        
        String customerSql = "SELECT * FROM customers WHERE id = ?";
        
        try (Connection con = DBConnection.getConnection()) {
            
            // Get customer details
            try (PreparedStatement ps = con.prepareStatement(customerSql)) {
                ps.setInt(1, customerId);
                ResultSet rs = ps.executeQuery();
                
                if(rs.next()) {
                    cust = new Customer();
                    cust.setId(rs.getInt("id"));
                    cust.setName(rs.getString("name"));
                    cust.setPhone(rs.getString("phone"));
                    cust.setEmail(rs.getString("email"));
                    cust.setBikeModel(rs.getString("bike_model"));
                    cust.setBikeNumber(rs.getString("bike_number"));
                    cust.setOwnerId(rs.getInt("owner_id"));
                    
                    // DON'T set serviceDate here - it's not in customers table!
                    // cust.setServiceDate(rs.getString("service_date"));  ← REMOVE THIS
                }
            }
            
            // Get bills from service_entry
            if(cust != null) {
                String billSql = "SELECT s.*, sp.shop_name " +
                                 "FROM service_entry s " +
                                 "LEFT JOIN shop_profiles sp ON s.owner_id = sp.owner_id " +
                                 "WHERE s.customer_id = ? " +
                                 "ORDER BY s.id DESC";
                
                try (PreparedStatement ps = con.prepareStatement(billSql)) {
                    ps.setInt(1, customerId);
                    ResultSet rs = ps.executeQuery();
                    
                    List<Bill> bills = new ArrayList<>();
                    while(rs.next()) {
                        Bill bill = new Bill();
                        bill.setId(rs.getInt("id"));
                        bill.setBillNo("BMS-" + rs.getInt("id"));
                        bill.setCustomerId(rs.getInt("customer_id"));
                        bill.setCustomerName(rs.getString("customer_name"));
                        bill.setPhone(rs.getString("phone"));
                        bill.setBikeNumber(rs.getString("bike_number"));
                        bill.setShopName(rs.getString("shop_name") != null ? rs.getString("shop_name") : "Bike Smart");
                        bill.setServiceType(rs.getString("service_type"));
                        bill.setServiceDate(rs.getString("service_date"));  // ← This is correct - service_entry table
                        bill.setAmount(rs.getDouble("total_amount"));
                        
                        String status = rs.getString("status");
                        bill.setStatus(status != null ? status : "PENDING");
                        
                        bill.setPaymentId(rs.getInt("payment_id"));
                        
                        bills.add(bill);
                    }
                    
                    cust.setBills(bills);
                    System.out.println("Found " + bills.size() + " bills for customer " + customerId);
                }
            }
            
        } catch(Exception e) {
            e.printStackTrace();
        }
        return cust;
    }}