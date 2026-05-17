package com.adapost;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DatabaseConfig {
    // Detalii de conectare pentru PostgreSQL
    private static final String URL = "jdbc:postgresql://localhost:5432/db_adapost";
    private static final String USER = "admin_daria";
    private static final String PASSWORD = "STUDENT11";

    public static Connection getConnection() throws SQLException {
        try {
            // Incarca driverul PostgreSQL
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("Driverul JDBC nu a fost gasit!");
            e.printStackTrace();
        }
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
