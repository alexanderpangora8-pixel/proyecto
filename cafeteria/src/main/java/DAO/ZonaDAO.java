package DAO;

import conexiones.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class ZonaDAO {

    public List<Map<String, Object>> obtenerTodasLasZonas() {
        List<Map<String, Object>> zonas = new ArrayList<>();
        String sql = "SELECT id_zona, nombre_zona, costo_envio FROM zonas_cobertura";

        try (Connection con = new Conexion().getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String, Object> z = new HashMap<>();
                z.put("id", rs.getInt("id_zona"));
                z.put("nombre", rs.getString("nombre_zona"));
                z.put("costo", rs.getDouble("costo_envio"));
                zonas.add(z);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return zonas;
    }
}