<%@page import="DAO.ComandaDAO"%>
<%@page import="Model.model"%>
<%@page import="java.util.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // 1. Validar sesión y permisos
    model usuario = (model) session.getAttribute("clienteLogueado");
    String rol = (String) session.getAttribute("rolUsuario");

    if (usuario == null) { response.sendRedirect("login.jsp"); return; }
    if (!"ADMIN".equalsIgnoreCase(rol) && !"BARISTA".equalsIgnoreCase(rol)) { response.sendRedirect("index.jsp"); return; }

    ComandaDAO dao = new ComandaDAO();

    // 2. Procesar cambio de estado
    if ("POST".equalsIgnoreCase(request.getMethod()) && "cambiarEstado".equals(request.getParameter("accion"))) {
        int idPedido = Integer.parseInt(request.getParameter("idPedido"));
        String nuevoEstado = request.getParameter("nuevoEstado");

        if (dao.actualizarEstado(idPedido, nuevoEstado)) {
            out.print("<script>alert('Estado actualizado'); window.location.href='adminPedidos.jsp';</script>");
        } else {
            out.print("<script>alert('Error al actualizar'); window.location.href='adminPedidos.jsp';</script>");
        }
        return;
    }

    List<Map<String, Object>> comandas = dao.obtenerComandasAdmin();
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Panel de Administración - Comandas</title>
    <link rel="stylesheet" href="styleMenu.css">
    <meta http-equiv="refresh" content="30">
</head>
<body>

    <div style="display: flex; justify-content: space-between; align-items: center; margin: 20px;">
        <div>
            <h1>☕ Panel de Baristas y Administración</h1>
            <p>Control de comandas en tiempo real</p>
        </div>
        <div style="display: flex; gap: 10px;">
            <a href="nuevoRepartidor.jsp" style="background-color: #28a745; color: white; padding: 10px 15px; border-radius: 5px; text-decoration: none; font-weight: bold;">
    🛵 + Nuevo Repartidor
</a>
            <a href="index.jsp" class="btn-seleccionar" style="text-decoration: none; padding: 10px 15px;">🛒 Ir al Menú</a>
        </div>
    </div>

    <% if ("true".equals(request.getParameter("repartidorAgregado"))) { %>
        <div style="margin: 20px; padding: 10px; background-color: #d4edda; color: #155724; border-radius: 4px;">✅ Repartidor registrado exitosamente.</div>
    <% } %>

    <div class="seccion-pago" style="margin: 20px;">
        <h3>📋 Comandas Entrantes</h3>
        
        <table class="tabla-carrito" style="width: 100%; border-collapse: collapse;">
            <thead>
                <tr>
                    <th># Pedido</th>
                    <th>Cliente / Dirección</th>
                    <th>Detalle de Productos</th>
                    <th>Repartidor</th>
                    <th>Pago</th>
                    <th>Total</th>
                    <th>Estado</th>
                    <th>Acción</th>
                </tr>
            </thead>
            <tbody>
                <% if (comandas.isEmpty()) { %>
                    <tr><td colspan="8" style="text-align: center; padding: 20px;">☕ No hay pedidos registrados.</td></tr>
                <% } else { 
                    for (Map<String, Object> p : comandas) { 
                        String est = (String) p.get("estado");
                %>
                <tr>
                    <td><b>#<%= p.get("idPedido") %></b><br><small><%= p.get("ticket") %></small></td>
                    <td><b><%= p.get("cliente") %></b><br><small>📍 <%= p.get("direccion") %></small></td>
                    <td><div style="font-size: 0.85rem;"><%= p.get("productos") != null ? p.get("productos") : "Sin productos" %></div></td>
                    <td><small>🛵 <%= p.get("repartidor") != null ? p.get("repartidor") : "<i>Por asignar</i>" %></small></td>
                    <td><small>💳 <%= p.get("pago") %></small></td>
                    <td><b>$<%= String.format("%.2f", (Double) p.get("total")) %></b></td>
                    <td><b><%= est %></b></td>
                    <td>
                        <form method="POST" action="adminPedidos.jsp" style="display:flex; gap: 5px;">
                            <input type="hidden" name="accion" value="cambiarEstado">
                            <input type="hidden" name="idPedido" value="<%= p.get("idPedido") %>">
                            
                            <select name="nuevoEstado">
                                <option value="Recibido" <%= "Recibido".equalsIgnoreCase(est) ? "selected" : "" %>>Recibido</option>
                                <option value="En Preparación" <%= "En Preparación".equalsIgnoreCase(est) ? "selected" : "" %>>En Preparación</option>
                                <option value="En Ruta" <%= "En Ruta".equalsIgnoreCase(est) ? "selected" : "" %>>En Ruta</option>
                                <option value="Entregado" <%= "Entregado".equalsIgnoreCase(est) ? "selected" : "" %>>Entregado</option>
                                <option value="Cancelado" <%= "Cancelado".equalsIgnoreCase(est) ? "selected" : "" %>>Cancelado</option>
                            </select>
                            
                            <button type="submit">💾</button>
                        </form>
                    </td>
                </tr>
                <%  } 
                } %>
            </tbody>
        </table>
    </div>

</body>
</html>