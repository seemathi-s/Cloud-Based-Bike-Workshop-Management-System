 package com.bike.model;

import java.sql.Timestamp;

public class Payment {

    private int id;
    private int customerId;
    private String name;
    private String phone;
    private String bikeNo;
    private double amount;
    private String status;
    private int ownerId;
    private Timestamp createdAt; // ✅ NEW

    public Payment() {}

    public Payment(int id, int customerId, String name, String phone, String bikeNo,
                   double amount, String status, int ownerId) {
        this.id = id;
        this.customerId = customerId;
        this.name = name;
        this.phone = phone;
        this.bikeNo = bikeNo;
        this.amount = amount;
        this.status = status;
        this.ownerId = ownerId;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getBikeNo() { return bikeNo; }
    public void setBikeNo(String bikeNo) { this.bikeNo = bikeNo; }

    public double getAmount() { return amount; }
    public void setAmount(double amount) { this.amount = amount; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public int getOwnerId() { return ownerId; }
    public void setOwnerId(int ownerId) { this.ownerId = ownerId; }

    // ✅ createdAt getter/setter
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}