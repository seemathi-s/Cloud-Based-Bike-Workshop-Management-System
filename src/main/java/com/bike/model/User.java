 package com.bike.model;

public class User {
    private int id;
    private String username;
    private String email;
    private String phone;
    private String password;
    private String role;
    private String shopName;
    private int isPasswordSet;      // 0 or 1
    private String createdAt;
    
    // Constructors
    public User() {}
    
    public User(int id, String username, String email, String phone, String role) {
        this.id = id;
        this.username = username;
        this.email = email;
        this.phone = phone;
        this.role = role;
    }
    
    // ========== GETTERS AND SETTERS ==========
    
    public int getId() {
        return id;
    }
    
    public void setId(int id) {
        this.id = id;
    }
    
    public String getUsername() {
        return username;
    }
    
    public void setUsername(String username) {
        this.username = username;
    }
    
    public String getEmail() {
        return email;
    }
    
    public void setEmail(String email) {
        this.email = email;
    }
    
    public String getPhone() {
        return phone;
    }
    
    public void setPhone(String phone) {
        this.phone = phone;
    }
    
    public String getPassword() {
        return password;
    }
    
    public void setPassword(String password) {
        this.password = password;
    }
    
    public String getRole() {
        return role;
    }
    
    public void setRole(String role) {
        this.role = role;
    }
    
    public String getShopName() {
        return shopName;
    }
    
    public void setShopName(String shopName) {
        this.shopName = shopName;
    }
    
    // ✅ FIX: Add this method
    public int getIsPasswordSet() {
        return isPasswordSet;
    }
    
    // ✅ FIX: Add this method
    public void setIsPasswordSet(int isPasswordSet) {
        this.isPasswordSet = isPasswordSet;
    }
    
    // ✅ FIX: Add this method
    public String getCreatedAt() {
        return createdAt;
    }
    
    // ✅ FIX: Add this method
    public void setCreatedAt(String createdAt) {
        this.createdAt = createdAt;
    }
    
    // Helper method to check if password is set
    public boolean isPasswordSet() {
        return isPasswordSet == 1;
    }
    
    @Override
    public String toString() {
        return "User{" +
                "id=" + id +
                ", username='" + username + '\'' +
                ", phone='" + phone + '\'' +
                ", role='" + role + '\'' +
                ", isPasswordSet=" + isPasswordSet +
                '}';
    }

 
private int isActive = 1; // default active

public int getIsActive() { return isActive; }
public void setIsActive(int isActive) { this.isActive = isActive; }

 }