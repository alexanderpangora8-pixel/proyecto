<%@page import="DAO.RepartidorDAO"%>
<%@page import="Model.modelRepartidor"%>
<%@page import="Model.model"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Validar sesión
    model usuarioSesion = (model) session.getAttribute("clienteLogueado");
    String rol = (String) session.getAttribute("rolUsuario");

    if (usuarioSesion == null || (!"ADMIN".equalsIgnoreCase(rol) && !"BARISTA".equalsIgnoreCase(rol))) {
        response.sendRedirect("login.jsp");
        return;
    }

    RepartidorDAO dao = new RepartidorDAO();
    List<modelRepartidor> listaRepartidores = dao.listarRepartidores();
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Gestión de Repartidores</title>
    <link rel="stylesheet" href="repartidores.css">
</head>
<body style="padding: 30px; font-family: sans-serif;">

    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
        <h2>🛵 Gestión de Repartidores</h2>
        <a href="adminPedidos.jsp" style="padding: 10px 15px; background-color: #6c757d; color: white; text-decoration: none; border-radius: 4px; font-weight: bold;">
            ⬅️ Volver a Comandas
        </a>
    </div>

    <%-- Alertas de estado --%>
    <% if ("true".equals(request.getParameter("registrado"))) { %>
        <div style="padding: 10px; background-color: #d4edda; color: #155724; border-radius: 4px; margin-bottom: 15px;">✅ Repartidor registrado con éxito.</div>
    <% } else if ("true".equals(request.getParameter("eliminado"))) { %>
        <div style="padding: 10px; background-color: #d4edda; color: #155724; border-radius: 4px; margin-bottom: 15px;">✅ Repartidor eliminado correctamente.</div>
    <% } else if ("true".equals(request.getParameter("error"))) { %>
        <div style="padding: 10px; background-color: #f8d7da; color: #721c24; border-radius: 4px; margin-bottom: 15px;">❌ Ocurrió un error al procesar la solicitud.</div>
    <% } %>

    <!-- FORMULARIO DE REGISTRO -->
    <div style="background-color: #f8f9fa; padding: 20px; border-radius: 8px; margin-bottom: 30px; border: 1px solid #ddd; max-width: 500px;">
        <h3>➕ Registrar Nuevo Repartidor</h3>
        <form method="POST" action="RepartidorServlet" style="display: flex; flex-direction: column; gap: 12px;">
            <input type="hidden" name="accion" value="guardarRepartidor">
            
            <div>
                <label>Nombre Completo:</label>
                <input type="text" name="nombre" required style="width: 100%; padding: 8px; margin-top: 4px; border: 1px solid #ccc; border-radius: 4px;">
            </div>
            
            <div>
                <label>Teléfono:</label>
                <input type="text" name="telefono" required style="width: 100%; padding: 8px; margin-top: 4px; border: 1px solid #ccc; border-radius: 4px;">
            </div>
            
            <div>
                <label>Vehículo / Placa:</label>
                <input type="text" name="vehiculo" placeholder="Ej: Moto Honda ABC-123" required style="width: 100%; padding: 8px; margin-top: 4px; border: 1px solid #ccc; border-radius: 4px;">
            </div>
            
            <button type="submit" style="background-color: #28a745; color: white; padding: 10px; border: none; border-radius: 4px; cursor: pointer; font-weight: bold; margin-top: 8px;">
                💾 Guardar Repartidor
            </button>
        </form>
    </div>

    <!-- TABLA DE REPARTIDORES -->
    <div style="background-color: #fff; padding: 20px; border-radius: 8px; border: 1px solid #ddd;">
        <h3>📋 Lista de Repartidores Registrados</h3>
        
        <table style="width: 100%; border-collapse: collapse; margin-top: 15px;">
            <thead>
                <tr style="background-color: #343a40; color: white;">
                    <th style="padding: 10px;">ID</th>
                    <th style="padding: 10px;">Nombre</th>
                    <th style="padding: 10px;">Teléfono</th>
                    <th style="padding: 10px;">Vehículo</th>
                    <th style="padding: 10px;">Estado</th>
                    <th style="padding: 10px;">Acción</th>
                </tr>
            </thead>
            <tbody>
                <% if (listaRepartidores.isEmpty()) { %>
                    <tr>
                        <td colspan="6" style="text-align: center; padding: 20px;">No hay repartidores registrados.</td>
                    </tr>
                <% } else { 
                    for (modelRepartidor r : listaRepartidores) {
                %>
                <tr style="border-bottom: 1px solid #eee; text-align: center;">
                    <td style="padding: 10px;"><b>#<%= r.getIdRepartidor() %></b></td>
                    <td style="padding: 10px;"><%= r.getNombre() %></td>
                    <td style="padding: 10px;"><%= r.getTelefono() %></td>
                    <td style="padding: 10px;"><%= r.getVehiculo() %></td>
                    <td style="padding: 10px;">
                        <span style="padding: 4px 8px; border-radius: 4px; font-size: 0.85rem; font-weight: bold; background-color: <%= "Disponible".equalsIgnoreCase(r.getEstado()) ? "#d4edda" : "#fff3cd" %>; color: <%= "Disponible".equalsIgnoreCase(r.getEstado()) ? "#155724" : "#856404" %>;">
                            <%= r.getEstado() %>
                        </span>
                    </td>
                    <td style="padding: 10px;">
                        <form method="POST" action="RepartidorServlet" onsubmit="return confirm('¿Seguro que deseas eliminar a este repartidor?');">
                            <input type="hidden" name="accion" value="eliminarRepartidor">
                            <input type="hidden" name="idRepartidor" value="<%= r.getIdRepartidor() %>">
                            <button type="submit" style="background-color: #dc3545; color: white; border: none; padding: 6px 12px; border-radius: 4px; cursor: pointer;">
                                🗑️ Eliminar
                            </button>
                        </form>
                    </td>
                </tr>
                <%   } 
                } %>
            </tbody>
        </table>
    </div>

</body>
</html>