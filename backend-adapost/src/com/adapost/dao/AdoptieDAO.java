package com.adapost.dao;

import com.adapost.DatabaseConfig;
import java.sql.*;

public class AdoptieDAO {

    public String getAllAsJson() {
        StringBuilder json = new StringBuilder("[");
        String sql = "SELECT * FROM \"ADOPTIE\" ORDER BY id";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            boolean first = true;
            while (rs.next()) {
                if (!first) json.append(",");
                json.append("{");
                json.append("\"id\":").append(rs.getInt("id")).append(",");
                json.append("\"animal_id\":").append(rs.getInt("animal_id")).append(",");
                json.append("\"nume_adoptator\":\"").append(esc(rs.getString("nume_adoptator"))).append("\",");
                json.append("\"telefon_adoptator\":\"").append(esc(rs.getString("telefon_adoptator"))).append("\",");
                json.append("\"data_adoptiei\":\"").append(esc(rs.getString("data_adoptiei"))).append("\",");
                String dataRet = rs.getString("data_returnare");
                json.append("\"data_returnare\":").append(dataRet == null ? "null" : "\"" + esc(dataRet) + "\"").append(",");
                String motiv = rs.getString("motiv_returnare");
                json.append("\"motiv_returnare\":").append(motiv == null ? "null" : "\"" + esc(motiv) + "\"");
                json.append("}");
                first = false;
            }
        } catch (SQLException e) {
            System.err.println("Eroare AdoptieDAO: " + e.getMessage());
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
