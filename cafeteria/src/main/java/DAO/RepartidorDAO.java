package DAO;

import Model.modelRepartidor;
import conexiones.Conexion;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class RepartidorDAO {

    public boolean registrarRepartidor(String nombre, String telefono, String vehiculo) {
        String sql = "{CALL sp_insertar_repartidor(?, ?, ?)}";
        
        try (Connection con = new Conexion().getConexion();
             CallableStatement cs = con.prepareCall(sql)) {
            
            cs.setString(1, nombre);
            cs.setString(2, telefono);
            cs.setString(3, vehiculo);
            
            cs.execute();
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<modelRepartidor> listarRepartidores() {
        List<modelRepartidor> lista = new ArrayList<>();
        String sql = "SELECT * FROM repartidores ORDER BY id_repartidor DESC";

        try (Connection con = new Conexion().getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                modelRepartidor rep = new modelRepartidor(
                    rs.getInt("id_repartidor"),
                    rs.getString("nombre"),
                    rs.getString("telefono"),
                    rs.getString("vehiculo"),
                    rs.getString("estado")
                );
                lista.add(rep);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public boolean eliminarRepartidor(int idRepartidor) {
        String sqlDesvincular = "UPDATE pedidos_domicilio SET id_repartidor = NULL WHERE id_repartidor = ?";
        String sqlEliminar = "DELETE FROM repartidores WHERE id_repartidor = ?";

        try (Connection con = new Conexion().getConexion()) {
            con.setAutoCommit(false);
            try (PreparedStatement ps1 = con.prepareStatement(sqlDesvincular);
                 PreparedStatement ps2 = con.prepareStatement(sqlEliminar)) {

                ps1.setInt(1, idRepartidor);
                ps1.executeUpdate();

                ps2.setInt(1, idRepartidor);
                ps2.executeUpdate();

                con.commit();
                return true;
            } catch (SQLException e) {
                con.rollback();
                e.printStackTrace();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}