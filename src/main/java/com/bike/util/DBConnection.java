 
package com.bike.util;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {
    public static Connection getConnection() {
        Connection conn = null;
        try {
            // Driver-ah manual-ah load panni paarunga
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Database name 'bike_services' nu check pannikonga
            String url = "jdbc:mysql://localhost:3306/bike_services";
            String user = "root";     // Unga MySQL username
            String password = "1330";     // Unga MySQL password (XAMPP-na empty, Workbench-na unga pwd)
            
            conn = DriverManager.getConnection(url, user, password);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return conn;
    }
}