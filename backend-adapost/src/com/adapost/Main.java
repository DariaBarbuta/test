package com.adapost;

import com.adapost.dao.*;
import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.sun.net.httpserver.HttpServer;
import com.sun.net.httpserver.HttpExchange;
import java.io.IOException;
import java.io.OutputStream;
import java.io.InputStreamReader;
import java.net.InetSocketAddress;

public class Main {
    public static void main(String[] args) throws IOException {
        System.out.println("=========================================");
        System.out.println("Pornire Backend Adapost (JDBC - No ORM)");
        System.out.println("=========================================");
        
        HttpServer server = HttpServer.create(new InetSocketAddress(8081), 0);
        
        Gson gson = new Gson();
        AnimalDAO animalDAO = new AnimalDAO();
        AdapostDAO adapostDAO = new AdapostDAO();
        AngajatDAO angajatDAO = new AngajatDAO();
        AdoptieDAO adoptieDAO = new AdoptieDAO();
        TransferDAO transferDAO = new TransferDAO();
        RaportDAO raportDAO = new RaportDAO();
        
        // Context /api/animale
        server.createContext("/api/animale", exchange -> {
            setCorsHeaders(exchange);
            if ("OPTIONS".equalsIgnoreCase(exchange.getRequestMethod())) {
                exchange.sendResponseHeaders(204, -1);
                return;
            }
            
            if ("GET".equalsIgnoreCase(exchange.getRequestMethod())) {
                String response = animalDAO.getAllAsJson();
                sendResponse(exchange, 200, response);
            } else if ("POST".equalsIgnoreCase(exchange.getRequestMethod())) {
                try {
                    InputStreamReader isr = new InputStreamReader(exchange.getRequestBody(), "utf-8");
                    JsonObject obj = gson.fromJson(isr, JsonObject.class);
                    
                    String nume = obj.has("nume") ? obj.get("nume").getAsString() : "";
                    String specie = obj.has("specie") ? obj.get("specie").getAsString() : "";
                    String rasa = obj.has("rasa") ? obj.get("rasa").getAsString() : "";
                    String dataNasterii = obj.has("data_nasterii") ? obj.get("data_nasterii").getAsString() : "";
                    String dataIntrarii = obj.has("data_intrarii") ? obj.get("data_intrarii").getAsString() : "";
                    int cuscaId = obj.has("cusca_id") ? obj.get("cusca_id").getAsInt() : 0;
                    
                    String response = animalDAO.adaugaAnimal(nume, specie, rasa, dataNasterii, dataIntrarii, cuscaId);
                    sendResponse(exchange, 200, response);
                } catch (Exception e) {
                    sendResponse(exchange, 400, "{\"success\":false,\"mesaj\":\"Date invalide!\"}");
                }
            }
        });
        
        // Context /api/adaposturi
        server.createContext("/api/adaposturi", exchange -> {
            setCorsHeaders(exchange);
            if ("OPTIONS".equalsIgnoreCase(exchange.getRequestMethod())) {
                exchange.sendResponseHeaders(204, -1);
                return;
            }
            if ("GET".equalsIgnoreCase(exchange.getRequestMethod())) {
                sendResponse(exchange, 200, adapostDAO.getAllAsJson());
            }
        });

        // Context /api/angajati
        server.createContext("/api/angajati", exchange -> {
            setCorsHeaders(exchange);
            if ("OPTIONS".equalsIgnoreCase(exchange.getRequestMethod())) {
                exchange.sendResponseHeaders(204, -1);
                return;
            }
            if ("GET".equalsIgnoreCase(exchange.getRequestMethod())) {
                sendResponse(exchange, 200, angajatDAO.getAllAsJson());
            }
        });

        // Context /api/adoptii
        server.createContext("/api/adoptii", exchange -> {
            setCorsHeaders(exchange);
            if ("OPTIONS".equalsIgnoreCase(exchange.getRequestMethod())) {
                exchange.sendResponseHeaders(204, -1);
                return;
            }
            if ("GET".equalsIgnoreCase(exchange.getRequestMethod())) {
                sendResponse(exchange, 200, adoptieDAO.getAllAsJson());
            }
        });

        // Context /api/transferuri
        server.createContext("/api/transferuri", exchange -> {
            setCorsHeaders(exchange);
            if ("OPTIONS".equalsIgnoreCase(exchange.getRequestMethod())) {
                exchange.sendResponseHeaders(204, -1);
                return;
            }
            if ("GET".equalsIgnoreCase(exchange.getRequestMethod())) {
                sendResponse(exchange, 200, transferDAO.getAllAsJson());
            } else if ("POST".equalsIgnoreCase(exchange.getRequestMethod())) {
                try {
                    InputStreamReader isr = new InputStreamReader(exchange.getRequestBody(), "utf-8");
                    JsonObject obj = gson.fromJson(isr, JsonObject.class);
                    
                    int animalId = obj.get("animal_id").getAsInt();
                    int adapostDestId = obj.get("adapost_destinatie_id").getAsInt();
                    String motiv = obj.has("motiv") ? obj.get("motiv").getAsString() : "Transfer";
                    
                    String response = transferDAO.executaTransfer(animalId, adapostDestId, motiv);
                    sendResponse(exchange, 200, response);
                } catch (Exception e) {
                    sendResponse(exchange, 400, "{\"success\":false,\"mesaj\":\"Date invalide!\"}");
                }
            }
        });

        // Context /api/rapoarte/ocupare
        server.createContext("/api/rapoarte/ocupare", exchange -> {
            setCorsHeaders(exchange);
            if ("OPTIONS".equalsIgnoreCase(exchange.getRequestMethod())) {
                exchange.sendResponseHeaders(204, -1);
                return;
            }
            if ("GET".equalsIgnoreCase(exchange.getRequestMethod())) {
                sendResponse(exchange, 200, raportDAO.getGradOcupare());
            }
        });
        
        server.setExecutor(null);
        server.start();
        System.out.println("Serverul a pornit pe portul 8081");
        System.out.println("Acceseaza http://localhost:8081/api/animale pentru a vedea datele.");
    }
    
    private static void setCorsHeaders(HttpExchange exchange) {
        exchange.getResponseHeaders().add("Access-Control-Allow-Origin", "*");
        exchange.getResponseHeaders().add("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
        exchange.getResponseHeaders().add("Access-Control-Allow-Headers", "Content-Type");
        exchange.getResponseHeaders().add("Content-Type", "application/json");
    }
    
    private static void sendResponse(HttpExchange exchange, int status, String response) throws IOException {
        byte[] bytes = response.getBytes("UTF-8");
        exchange.sendResponseHeaders(status, bytes.length);
        OutputStream os = exchange.getResponseBody();
        os.write(bytes);
        os.close();
    }
}
