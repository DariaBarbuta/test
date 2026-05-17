package com.adapost.dao;

import com.adapost.DatabaseConfig;
import java.sql.*;

public class AnimalDAO {

    public String getAllAsJson() {
        StringBuilder json = new StringBuilder("[");
        String sql = "SELECT * FROM \"ANIMAL\" ORDER BY id";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            boolean first = true;
            while (rs.next()) {
                if (!first) json.append(",");
                json.append("{");
                json.append("\"id\":").append(rs.getInt("id")).append(",");
                json.append("\"nume\":\"").append(esc(rs.getString("nume"))).append("\",");
                json.append("\"specie\":\"").append(esc(rs.getString("specie"))).append("\",");
                json.append("\"rasa\":\"").append(esc(rs.getString("rasa"))).append("\",");
                json.append("\"data_nasterii\":\"").append(esc(rs.getString("data_nasterii"))).append("\",");
                json.append("\"data_intrarii\":\"").append(esc(rs.getString("data_intrarii"))).append("\",");
                json.append("\"cusca_id\":").append(rs.getInt("cusca_id")).append(",");
                json.append("\"adoptat\":").append(rs.getBoolean("adoptat"));
                json.append("}");
                first = false;
            }
        } catch (SQLException e) {
            System.err.println("Eroare AnimalDAO.getAllAsJson: " + e.getMessage());
            return "[]";
        }
        json.append("]");
        return json.toString();
    }

    /**
     * Adauga un animal nou. Daca cusca este plina, triggerul DB arunca exceptie
     * cu mesajul CUSCA_PLINA care este prins si returnat clientului (cerinta proiect).
     */
    public String adaugaAnimal(String nume, String specie, String rasa,
                                String dataNasterii, String dataIntrarii, int cuscaId) {
        String sql = "INSERT INTO \"ANIMAL\" (nume, specie, rasa, data_nasterii, data_intrarii, cusca_id) " +
                     "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nume);
            ps.setString(2, specie);
            ps.setString(3, rasa.isEmpty() ? null : rasa);
            ps.setString(4, dataNasterii.isEmpty() ? null : dataNasterii);
            ps.setString(5, dataIntrarii);
            ps.setInt(6, cuscaId);
            ps.executeUpdate();
            return "{\"success\":true,\"mesaj\":\"Animal adaugat cu succes!\"}";
        } catch (SQLException e) {
            String msg = e.getMessage();
            System.err.println("Exceptie DB adaugaAnimal: " + msg);
            // Prinde exceptia CUSCA_PLINA aruncata de trigger (cerinta proiect)
            if (msg != null && msg.contains("CUSCA_PLINA")) {
                return "{\"success\":false,\"mesaj\":\"Cusca selectata este plina! Alege alta cusca.\"}";
            }
            return "{\"success\":false,\"mesaj\":\"Eroare la adaugare: " + esc(msg) + "\"}";
        }
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ");
    }
}
