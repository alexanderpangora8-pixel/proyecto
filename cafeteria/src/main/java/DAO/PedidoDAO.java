package DAO;

import Model.modelPedido;
import conexiones.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.List;

public class PedidoDAO {

    public boolean registrarPedidoCompleto(int idCliente, List<modelPedido> listaCarrito, String metodoPago, String notas) {
        return registrarPedidoCompleto(idCliente, listaCarrito, metodoPago, notas, null);
    }

    public boolean registrarPedidoCompleto(int idCliente, List<modelPedido> listaCarrito, String metodoPago, String notas, String codigoCupon) {
        Connection con = null;
        PreparedStatement psDireccion = null;
        PreparedStatement psCup = null;
        PreparedStatement psRestarPuntos = null;
        PreparedStatement psPedido = null;
        PreparedStatement psDetalle = null;
        PreparedStatement psSeguimiento = null;
        PreparedStatement psModif = null;
        PreparedStatement psStock = null;
        PreparedStatement psRepartidor = null;
        PreparedStatement psUpdateRep = null;
        ResultSet rsKeys = null;
        ResultSet rsDir = null;
        ResultSet rsCup = null;
        ResultSet rsRep = null;

        if (listaCarrito == null || listaCarrito.isEmpty()) {
            return false;
        }

        try {
            con = new Conexion().getConexion();
            con.setAutoCommit(false); // Iniciar Transacción

            // 1. Obtener la dirección principal
            int idDireccion = 0;
            double costoEnvio = 1.50;
            String sqlDir = "SELECT d.id_direccion, z.costo_envio FROM direcciones_cliente d "
                          + "JOIN zonas_cobertura z ON d.id_zona = z.id_zona "
                          + "WHERE d.id_cliente = ? LIMIT 1";
            
            psDireccion = con.prepareStatement(sqlDir);
            psDireccion.setInt(1, idCliente);
            rsDir = psDireccion.executeQuery();

            if (rsDir.next()) {
                idDireccion = rsDir.getInt("id_direccion");
                costoEnvio = rsDir.getDouble("costo_envio");
            } else {
                con.rollback();
                return false;
            }

            // 2. Buscar repartidor disponible automáticamente desde el inicio
            Integer idRepartidorAsignado = null;
            String sqlBuscarRep = "SELECT id_repartidor FROM repartidores WHERE estado = 'Disponible' LIMIT 1";
            psRepartidor = con.prepareStatement(sqlBuscarRep);
            rsRep = psRepartidor.executeQuery();

            if (rsRep.next()) {
                idRepartidorAsignado = rsRep.getInt("id_repartidor");
            }

            // 3. Procesar Cupón de Descuento
            Integer idCuponAplicado = null;
            double montoDescuento = 0.0;

            if (codigoCupon != null && !codigoCupon.trim().isEmpty()) {
                String sqlCup = "SELECT c.id_cupon, c.puntos_requeridos, c.descuento_monto, cl.puntos_fidelidad "
                              + "FROM cupones_descuento c "
                              + "JOIN clientes cl ON cl.id_cliente = ? "
                              + "WHERE c.codigo_cupon = ? AND c.activo = 1 AND c.puntos_requeridos <= cl.puntos_fidelidad";
                
                psCup = con.prepareStatement(sqlCup);
                psCup.setInt(1, idCliente);
                psCup.setString(2, codigoCupon.trim().toUpperCase());
                rsCup = psCup.executeQuery();

                if (rsCup.next()) {
                    idCuponAplicado = rsCup.getInt("id_cupon");
                    int puntosRequeridos = rsCup.getInt("puntos_requeridos");
                    montoDescuento = rsCup.getDouble("descuento_monto");

                    String sqlRestar = "UPDATE clientes SET puntos_fidelidad = puntos_fidelidad - ? WHERE id_cliente = ?";
                    psRestarPuntos = con.prepareStatement(sqlRestar);
                    psRestarPuntos.setInt(1, puntosRequeridos);
                    psRestarPuntos.setInt(2, idCliente);
                    psRestarPuntos.executeUpdate();
                }
            }

            // 4. Calcular Totales
            double costoProductos = 0.0;
            for (modelPedido item : listaCarrito) {
                costoProductos += item.getMontoTotal(); 
            }
            double montoTotalGeneral = (costoProductos + costoEnvio) - montoDescuento;
            if (montoTotalGeneral < 0) montoTotalGeneral = 0.0;

            String ticket = "TCK-" + Long.toHexString(Double.doubleToLongBits(Math.random())).substring(0, 5).toUpperCase();

            // 5. Insertar Pedido asignando el repartidor encontrado
            String sqlPedido = "INSERT INTO pedidos_domicilio (id_cliente, id_direccion, id_repartidor, codigo_ticket, costo_productos, costo_envio, monto_total, metodo_pago_entrega, estado_pedido, fecha_hora, id_cupon) "
                             + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'Recibido', NOW(), ?)";

            psPedido = con.prepareStatement(sqlPedido, Statement.RETURN_GENERATED_KEYS);
            psPedido.setInt(1, idCliente);
            psPedido.setInt(2, idDireccion);
            
            if (idRepartidorAsignado != null) {
                psPedido.setInt(3, idRepartidorAsignado);
            } else {
                psPedido.setNull(3, java.sql.Types.INTEGER);
            }
            
            psPedido.setString(4, ticket);
            psPedido.setDouble(5, costoProductos);
            psPedido.setDouble(6, costoEnvio);
            psPedido.setDouble(7, montoTotalGeneral);
            psPedido.setString(8, metodoPago);

            if (idCuponAplicado != null) {
                psPedido.setInt(9, idCuponAplicado);
            } else {
                psPedido.setNull(9, java.sql.Types.INTEGER);
            }

            if (psPedido.executeUpdate() == 0) {
                con.rollback();
                return false;
            }

            // Cambiar estado del repartidor a Ocupado/En Ruta si se le asignó
            if (idRepartidorAsignado != null) {
                String sqlUpdRep = "UPDATE repartidores SET estado = 'En Ruta' WHERE id_repartidor = ?";
                psUpdateRep = con.prepareStatement(sqlUpdRep);
                psUpdateRep.setInt(1, idRepartidorAsignado);
                psUpdateRep.executeUpdate();
            }

            rsKeys = psPedido.getGeneratedKeys();
            int idPedidoGenerado = 0;
            if (rsKeys.next()) {
                idPedidoGenerado = rsKeys.getInt(1);
            }

            // 6. Insertar Detalle y Descontar Stock
            String sqlDetalle = "INSERT INTO detalle_pedido (id_pedido, id_producto, cantidad, subtotal) VALUES (?, ?, ?, ?)";
            String sqlModDet = "INSERT INTO detalle_modificaciones (id_detalle, id_modificacion) VALUES (?, ?)";
            String sqlUpdateStock = "UPDATE productos SET stock = stock - ?, disponible = IF(stock <= 0, 0, disponible) WHERE id_producto = ?";

            psDetalle = con.prepareStatement(sqlDetalle, Statement.RETURN_GENERATED_KEYS);
            psStock = con.prepareStatement(sqlUpdateStock);

            for (modelPedido item : listaCarrito) {
                int idProducto = item.getIdPedido();
                int cantidadComprada = item.getIdCliente();

                psDetalle.setInt(1, idPedidoGenerado); 
                psDetalle.setInt(2, idProducto);  
                psDetalle.setInt(3, cantidadComprada); 
                psDetalle.setDouble(4, item.getMontoTotal()); 
                psDetalle.executeUpdate();

                psStock.setInt(1, cantidadComprada);
                psStock.setInt(2, idProducto);
                psStock.executeUpdate();

                ResultSet rsDetKeys = psDetalle.getGeneratedKeys();
                if (rsDetKeys.next()) {
                    int idDetalleGenerado = rsDetKeys.getInt(1);

                    if (item.getIdDireccion() > 1) {
                        psModif = con.prepareStatement(sqlModDet);
                        psModif.setInt(1, idDetalleGenerado);
                        psModif.setInt(2, item.getIdDireccion());
                        psModif.executeUpdate();
                    }
                }
            }

            // 7. Seguimiento inicial
            String sqlSeg = "INSERT INTO seguimiento_pedidos (id_pedido, estado, comentario, fecha_hora) VALUES (?, 'Recibido', ?, NOW())";
            psSeguimiento = con.prepareStatement(sqlSeg);
            psSeguimiento.setInt(1, idPedidoGenerado);
            psSeguimiento.setString(2, (notas != null && !notas.trim().isEmpty()) ? notas : "Pedido registrado sin observaciones");
            psSeguimiento.executeUpdate();

            con.commit();
            return true;

        } catch (SQLException e) {
            if (con != null) try { con.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            e.printStackTrace();
            return false;
        } finally {
            try {
                if (rsKeys != null) rsKeys.close();
                if (rsDir != null) rsDir.close();
                if (rsCup != null) rsCup.close();
                if (rsRep != null) rsRep.close();
                if (psDireccion != null) psDireccion.close();
                if (psCup != null) psCup.close();
                if (psRestarPuntos != null) psRestarPuntos.close();
                if (psPedido != null) psPedido.close();
                if (psDetalle != null) psDetalle.close();
                if (psStock != null) psStock.close();
                if (psModif != null) psModif.close();
                if (psSeguimiento != null) psSeguimiento.close();
                if (psRepartidor != null) psRepartidor.close();
                if (psUpdateRep != null) psUpdateRep.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    public boolean eliminarPedido(int idPedido, int idCliente) {
        Connection con = null;
        PreparedStatement psModif = null;
        PreparedStatement psSeguimiento = null;
        PreparedStatement psDetalle = null;
        PreparedStatement psPedido = null;

        try {
            con = new Conexion().getConexion();
            con.setAutoCommit(false);

            String sqlDeleteModif = "DELETE dm FROM detalle_modificaciones dm INNER JOIN detalle_pedido dp ON dm.id_detalle = dp.id_detalle WHERE dp.id_pedido = ?";
            psModif = con.prepareStatement(sqlDeleteModif);
            psModif.setInt(1, idPedido);
            psModif.executeUpdate();

            String sqlDeleteSeg = "DELETE FROM seguimiento_pedidos WHERE id_pedido = ?";
            psSeguimiento = con.prepareStatement(sqlDeleteSeg);
            psSeguimiento.setInt(1, idPedido);
            psSeguimiento.executeUpdate();

            String sqlDeleteDet = "DELETE FROM detalle_pedido WHERE id_pedido = ?";
            psDetalle = con.prepareStatement(sqlDeleteDet);
            psDetalle.setInt(1, idPedido);
            psDetalle.executeUpdate();

            String sqlDeletePed = "DELETE FROM pedidos_domicilio WHERE id_pedido = ? AND id_cliente = ?";
            psPedido = con.prepareStatement(sqlDeletePed);
            psPedido.setInt(1, idPedido);
            psPedido.setInt(2, idCliente);

            int filasAfectadas = psPedido.executeUpdate();

            if (filasAfectadas > 0) {
                con.commit();
                return true;
            } else {
                con.rollback();
                return false;
            }

        } catch (SQLException e) {
            if (con != null) try { con.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            e.printStackTrace();
            return false;
        } finally {
            try {
                if (psModif != null) psModif.close();
                if (psSeguimiento != null) psSeguimiento.close();
                if (psDetalle != null) psDetalle.close();
                if (psPedido != null) psPedido.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}