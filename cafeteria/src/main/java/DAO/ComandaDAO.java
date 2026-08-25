package DAO;

import conexiones.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class ComandaDAO {

    public boolean actualizarEstado(int idPedido, String nuevoEstado) {
        String sqlSeguimiento = "INSERT INTO seguimiento_pedidos (id_pedido, estado, comentario, fecha_hora) VALUES (?, ?, 'Actualizado por administración', NOW())";
        String sqlPedido = "UPDATE pedidos_domicilio SET estado_pedido = ? WHERE id_pedido = ?";

        try (Connection con = new Conexion().getConexion()) {
            con.setAutoCommit(false);
            try (PreparedStatement psSeg = con.prepareStatement(sqlSeguimiento);
                 PreparedStatement psPed = con.prepareStatement(sqlPedido)) {

                psSeg.setInt(1, idPedido);
                psSeg.setString(2, nuevoEstado);
                psSeg.executeUpdate();

                psPed.setString(1, nuevoEstado);
                psPed.setInt(2, idPedido);
                psPed.executeUpdate();

                con.commit();
                return true;
            } catch (Exception e) {
                con.rollback();
                e.printStackTrace();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<Map<String, Object>> obtenerComandasAdmin() {
        List<Map<String, Object>> lista = new ArrayList<>();
        String sql = "SELECT v.*, r.nombre AS nombre_repartidor FROM vista_comandas_admin v "
                   + "LEFT JOIN pedidos_domicilio p ON v.id_pedido = p.id_pedido "
                   + "LEFT JOIN repartidores r ON p.id_repartidor = r.id_repartidor "
                   + "ORDER BY v.id_pedido DESC";

        try (Connection con = new Conexion().getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("idPedido", rs.getInt("id_pedido"));
                map.put("ticket", rs.getString("codigo_ticket"));
                map.put("cliente", rs.getString("cliente"));
                map.put("direccion", rs.getString("direccion_completa"));
                map.put("productos", rs.getString("lista_productos"));
                map.put("total", rs.getDouble("monto_total"));
                map.put("estado", rs.getString("estado_actual"));
                map.put("pago", rs.getString("metodo_pago_entrega"));
                map.put("repartidor", rs.getString("nombre_repartidor"));
                lista.add(map);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }
}