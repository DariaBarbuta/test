package com.adapost.dao;

import com.adapost.DatabaseConfig;
import java.sql.*;

public class TransferDAO {

    public String getAllAsJson() {
        StringBuilder json = new StringBuilder("[");
        String sql = "SELECT * FROM \"TRANSFER\" ORDER BY id";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            boolean first = true;
            while (rs.next()) {
                if (!first) json.append(",");
                json.append("{");
                json.append("\"id\":").append(rs.getInt("id")).append(",");
                json.append("\"animal_id\":").append(rs.getInt("animal_id")).append(",");
                json.append("\"adapost_sursa_id\":").append(rs.getInt("adapost_sursa_id")).append(",");
                json.append("\"adapost_destinatie_id\":").append(rs.getInt("adapost_destinatie_id")).append(",");
                json.append("\"data_transfer\":\"").append(esc(rs.getString("data_transfer"))).append("\",");
                json.append("\"motiv\":\"").append(esc(rs.getString("motiv"))).append("\"");
                json.append("}");
                first = false;
            }
        } catch (SQLException e) {
            System.err.println("Eroare TransferDAO: " + e.getMessage());
            return "[]";
        }
        json.append("]");
        return json.toString();
    }

    /**
     * Apeleaza procedura PL/pgSQL transfer_animal.
     * Prinde exceptiile aruncate de baza de date (cerinta proiect).
     */
    public String executaTransfer(int animalId, int adapostDestId, String motiv) {
        String sql = "CALL transfer_animal(?, ?, ?)";
        try (Connection conn = DatabaseConfig.getConnection();
             CallableStatement cs = conn.prepareCall(sql)) {
            cs.setInt(1, animalId);
            cs.setInt(2, adapostDestId);
            cs.setString(3, motiv);
            cs.execute();
            return "{\"success\":true,\"mesaj\":\"Transfer realizat cu succes!\"}";
        } catch (SQLException e) {
            String msg = e.getMessage();
            System.err.println("Exceptie DB transfer_animal: " + msg);
            // Exceptii custom aruncate de PL/pgSQL (CUSCA_INDISPONIBILA, ANIMAL_NEGASIT, ADAPOST_IDENTIC)
            return "{\"success\":false,\"mesaj\":\"" + esc(msg) + "\"}";
        }
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ");
    }
}
