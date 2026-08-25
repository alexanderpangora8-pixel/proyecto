package DAO;

import conexiones.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class ModificacionDAO {

    public List<Map<String, Object>> obtenerModificaciones() {
        List<Map<String, Object>> lista = new ArrayList<>();
        String sql = "SELECT id_modificacion, nombre, precio_adicional FROM modificaciones";

        try (Connection con = new Conexion().getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String, Object> mod = new HashMap<>();
                mod.put("id", rs.getInt("id_modificacion"));
                mod.put("nombre", rs.getString("nombre"));
                mod.put("precio", rs.getDouble("precio_adicional"));
                lista.add(mod);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }
}