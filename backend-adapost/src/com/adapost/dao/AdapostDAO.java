package com.adapost.dao;

import com.adapost.DatabaseConfig;
import java.sql.*;

public class AdapostDAO {

    public String getAllAsJson() {
        StringBuilder json = new StringBuilder("[");
        String sql = "SELECT * FROM \"ADAPOST\" ORDER BY id";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            boolean first = true;
            while (rs.next()) {
                if (!first) json.append(",");
                json.append("{");
                json.append("\"id\":").append(rs.getInt("id")).append(",");
                json.append("\"nume\":\"").append(esc(rs.getString("nume"))).append("\",");
                json.append("\"oras\":\"").append(esc(rs.getString("oras"))).append("\",");
                json.append("\"tara\":\"").append(esc(rs.getString("tara"))).append("\",");
                json.append("\"capacitate_maxima\":").append(rs.getInt("capacitate_maxima")).append(",");
                double lat = rs.getDouble("latitudine");
                double lng = rs.getDouble("longitudine");
                json.append("\"latitudine\":").append(rs.wasNull() ? "null" : lat).append(",");
                json.append("\"longitudine\":").append(rs.wasNull() ? "null" : lng);
                json.append("}");
                first = false;
            }
        } catch (SQLException e) {
            System.err.println("Eroare AdapostDAO.getAllAsJson: " + e.getMessage());
            return "[]";
        }
        json.append("]");
        return json.toString();
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n");
    }
}
