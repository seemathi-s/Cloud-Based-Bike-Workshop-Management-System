 package com.bike.model;

public class Bill {
    private int id;
    private String billNo;
    private int customerId;
    private String customerName;
    private String phone;
    private String bikeNumber;
    private String shopName;
    private String serviceType;
    private String serviceDate;
    private double amount;
    private String status;
    private int paymentId;
    
    // Constructors
    public Bill() {}
    
    public Bill(int id, String billNo, String customerName, String serviceDate, 
                String serviceType, double amount, String status) {
        this.id = id;
        this.billNo = billNo;
        this.customerName = customerName;
        this.serviceDate = serviceDate;
        this.serviceType = serviceType;
        this.amount = amount;
        this.status = status;
    }
    
    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public String getBillNo() { return billNo; }
    public void setBillNo(String billNo) { this.billNo = billNo; }
    
    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }
    
    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }
    
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    
    public String getBikeNumber() { return bikeNumber; }
    public void setBikeNumber(String bikeNumber) { this.bikeNumber = bikeNumber; }
    
    public String getShopName() { return shopName; }
    public void setShopName(String shopName) { this.shopName = shopName; }
    
    public String getServiceType() { return serviceType; }
    public void setServiceType(String serviceType) { this.serviceType = serviceType; }
    
    public String getServiceDate() { return serviceDate; }
    public void setServiceDate(String serviceDate) { this.serviceDate = serviceDate; }
    
    public double getAmount() { return amount; }
    public void setAmount(double amount) { this.amount = amount; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public int getPaymentId() { return paymentId; }
    public void setPaymentId(int paymentId) { this.paymentId = paymentId; }
}