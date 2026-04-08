 package com.bike.model;

import java.util.List;  // ← ADD THIS IMPORT

public class Customer {
    private int id;
    private String name;
    private String phone;
    private String email;
    private String bikeModel;
    private String bikeNumber;
    private String serviceDate;  // This is from customers table? Actually it doesn't exist there!
    private int ownerId;
    
    // Extra fields for display
    private String username;
    private int isPasswordSet;
    
    // NEW FIELD - Add this for bills
    private List<Bill> bills;  // ← ADD THIS LINE
    
    // Constructors
    public Customer() {}
    
    public Customer(int id, String name, String phone, String bikeModel, String bikeNumber) {
        this.id = id;
        this.name = name;
        this.phone = phone;
        this.bikeModel = bikeModel;
        this.bikeNumber = bikeNumber;
    }
    
    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    
    public String getBikeModel() { return bikeModel; }
    public void setBikeModel(String bikeModel) { this.bikeModel = bikeModel; }
    
    public String getBikeNumber() { return bikeNumber; }
    public void setBikeNumber(String bikeNumber) { this.bikeNumber = bikeNumber; }
    
    public String getServiceDate() { return serviceDate; }
    public void setServiceDate(String serviceDate) { this.serviceDate = serviceDate; }
    
    public int getOwnerId() { return ownerId; }
    public void setOwnerId(int ownerId) { this.ownerId = ownerId; }
    
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    
    public int getIsPasswordSet() { return isPasswordSet; }
    public void setIsPasswordSet(int isPasswordSet) { this.isPasswordSet = isPasswordSet; }
    
    // NEW GETTER AND SETTER for bills
    public List<Bill> getBills() { 
        return bills; 
    }
    
    public void setBills(List<Bill> bills) { 
        this.bills = bills; 
    }
}