package com.adapost.dao;

import com.adapost.DatabaseConfig;
import java.sql.*;

public class AngajatDAO {

    public String getAllAsJson() {
        StringBuilder json = new StringBuilder("[");
        String sql = "SELECT * FROM \"ANGAJAT\" ORDER BY id";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            boolean first = true;
            while (rs.next()) {
                if (!first) json.append(",");
                json.append("{");
                json.append("\"id\":").append(rs.getInt("id")).append(",");
                json.append("\"nume\":\"").append(esc(rs.getString("nume"))).append("\",");
                json.append("\"prenume\":\"").append(esc(rs.getString("prenume"))).append("\",");
                json.append("\"telefon\":\"").append(esc(rs.getString("telefon"))).append("\",");
                json.append("\"functie\":\"").append(esc(rs.getString("functie"))).append("\",");
                json.append("\"salariu\":").append(rs.getDouble("salariu")).append(",");
                json.append("\"adapost_id\":").append(rs.getInt("adapost_id")).append(",");
                String spec = rs.getString("specializare_specie");
                json.append("\"specializare_specie\":").append(spec == null ? "null" : "\"" + esc(spec) + "\"");
                json.append("}");
                first = false;
            }
        } catch (SQLException e) {
            System.err.println("Eroare AngajatDAO: " + e.getMessage());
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
