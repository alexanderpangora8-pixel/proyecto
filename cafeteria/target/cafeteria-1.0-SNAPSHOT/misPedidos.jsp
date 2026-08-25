<%@page import="DAO.PedidoDAO"%>
<%@page import="Model.model"%>
<%@page import="conexiones.Conexion"%>
<%@page import="java.sql.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    model cliente = (model) session.getAttribute("clienteLogueado");
    if (cliente == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Lógica para procesar la eliminación del pedido
    String accion = request.getParameter("accion");
    if ("eliminar".equals(accion) || "cancelar".equals(accion)) {
        try {
            int idPedido = Integer.parseInt(request.getParameter("idPedido"));
            PedidoDAO dao = new PedidoDAO();
            if (dao.eliminarPedido(idPedido, cliente.getIdcliente())) {
                out.print("<script>alert('Pedido #" + idPedido + " eliminado correctamente.'); window.location.href='misPedidos.jsp';</script>");
            } else {
                out.print("<script>alert('No se pudo eliminar el pedido. Verifica los datos.');</script>");
            }
        } catch (Exception e) {
            out.print("<script>alert('Error al procesar: " + e.getMessage() + "');</script>");
        }
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Mis Pedidos - Cafetería</title>
        <link rel="stylesheet" href="styleMenu.css">
    </head>
    <body style="padding: 30px;">
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
            <h1>📋 Mis Pedidos</h1>
            <div style="display: flex; gap: 10px;">
                <a href="index.jsp" class="btn-seleccionar" style="text-decoration:none; padding: 8px 15px;">☕ Volver al Menú</a>
                <a href="login.jsp" class="btn-eliminar" style="text-decoration:none; padding: 8px 15px; background-color: #c0392b; color: white; border-radius: 5px; font-weight: bold;">🚪 Cerrar Sesión</a>
            </div>
        </div>

        <table class="tabla-carrito" style="width:100%; margin-top:20px;">
            <thead>
                <tr>
                    <th># Pedido</th>
                    <th>Ticket</th>
                    <th>Fecha / Hora</th>
                    <th>Total</th>
                    <th>Estado</th>
                    <th>Acción</th>
                </tr>
            </thead>
            <tbody>
                <%
                    boolean hayPedidos = false;
                    String errorSql = null;

                    String sql = "SELECT p.id_pedido, p.codigo_ticket, p.fecha_hora, p.monto_total, "
                               + "COALESCE(s.estado, p.estado_pedido) AS estado_actual "
                               + "FROM pedidos_domicilio p "
                               + "LEFT JOIN ( "
                               + "    SELECT id_pedido, estado "
                               + "    FROM seguimiento_pedidos "
                               + "    WHERE id_seguimiento IN (SELECT MAX(id_seguimiento) FROM seguimiento_pedidos GROUP BY id_pedido) "
                               + ") s ON p.id_pedido = s.id_pedido "
                               + "WHERE p.id_cliente = ? "
                               + "ORDER BY p.id_pedido DESC";

                    try (Connection con = new Conexion().getConexion();
                         PreparedStatement ps = con.prepareStatement(sql)) {
                        
                        ps.setInt(1, cliente.getIdcliente());
                        try (ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                                hayPedidos = true;
                                int idPed = rs.getInt("id_pedido");
                                String ticket = rs.getString("codigo_ticket");
                                String fecha = rs.getString("fecha_hora");
                                double total = rs.getDouble("monto_total");
                                String estado = rs.getString("estado_actual");
                %>
                <tr>
                    <td><b>#<%= idPed %></b></td>
                    <td><code><%= ticket %></code></td>
                    <td><%= fecha %></td>
                    <td><b>$<%= String.format("%.2f", total) %></b></td>
                    <td><b><%= estado %></b></td>
                    <td>
                        <form action="misPedidos.jsp" method="POST" style="margin:0;" onsubmit="return confirm('¿Deseas eliminar permanentemente el pedido #<%= idPed %>?');">
                            <input type="hidden" name="accion" value="eliminar">
                            <input type="hidden" name="idPedido" value="<%= idPed %>">
                            <button type="submit" class="btn-eliminar">🗑️ Eliminar Pedido</button>
                        </form>
                    </td>
                </tr>
                <%
                            }
                        }
                    } catch (Exception e) {
                        errorSql = e.getMessage();
                    }

                    if (errorSql != null) {
                %>
                <tr>
                    <td colspan="6" style="text-align:center; padding:20px; color:red;">
                        ⚠️ Error al cargar pedidos: <%= errorSql %>
                    </td>
                </tr>
                <%
                    } else if (!hayPedidos) {
                %>
                <tr>
                    <td colspan="6" style="text-align:center; padding:20px;">🛒 No tienes pedidos registrados aún.</td>
                </tr>
                <%
                    }
                %>
            </tbody>
        </table>
    </body>
</html>