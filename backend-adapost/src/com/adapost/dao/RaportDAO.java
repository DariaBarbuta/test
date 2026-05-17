package com.adapost.dao;

import com.adapost.DatabaseConfig;
import java.sql.*;

public class RaportDAO {

    /**
     * Apeleaza functia PL/pgSQL get_grad_ocupare() si returneaza JSON.
     * Demonstreaza apelul de functii stocate din Java (cerinta proiect).
     */
    public String getGradOcupare() {
        StringBuilder json = new StringBuilder("[");
        String sql = "SELECT * FROM get_grad_ocupare()";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            boolean first = true;
            while (rs.next()) {
                if (!first) json.append(",");
                json.append("{");
                json.append("\"adapost_id\":").append(rs.getInt("adapost_id")).append(",");
                json.append("\"nume_adapost\":\"").append(esc(rs.getString("nume_adapost"))).append("\",");
                json.append("\"capacitate_maxima\":").append(rs.getInt("capacitate_maxima")).append(",");
                json.append("\"numar_animale\":").append(rs.getLong("numar_animale")).append(",");
                json.append("\"procent_ocupare\":").append(rs.getDouble("procent_ocupare"));
                json.append("}");
                first = false;
            }
        } catch (SQLException e) {
            System.err.println("Eroare RaportDAO.getGradOcupare: " + e.getMessage());
            return "[]";
        }
        json.append("]");
        return json.toString();
    }

    /**
     * Apeleaza functia PL/pgSQL calculeaza_sansa_adoptie(id) si returneaza JSON.
     * Prinde exceptia daca animalul nu exista (cerinta proiect - min 2 exceptii).
     */
    public String getSansaAdoptie(int animalId) {
        StringBuilder json = new StringBuilder("[");
        String sql = "SELECT * FROM calculeaza_sansa_adoptie(?)";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, animalId);
            try (ResultSet rs = ps.executeQuery()) {
                boolean first = true;
                while (rs.next()) {
                    if (!first) json.append(",");
                    json.append("{");
                    json.append("\"animal_id\":").append(rs.getInt("animal_id")).append(",");
                    json.append("\"nume\":\"").append(esc(rs.getString("nume"))).append("\",");
                    json.append("\"scor\":").append(rs.getDouble("scor")).append(",");
                    json.append("\"nivel\":\"").append(esc(rs.getString("nivel"))).append("\"");
                    json.append("}");
                    first = false;
                }
            }
        } catch (SQLException e) {
            System.err.println("Exceptie DB calculeaza_sansa_adoptie: " + e.getMessage());
            return "{\"error\":\"" + esc(e.getMessage()) + "\"}";
        }
        json.append("]");
        return json.toString();
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ");
    }
}
