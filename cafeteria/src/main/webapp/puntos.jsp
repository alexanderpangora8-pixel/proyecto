<%@page import="Model.model"%>
<%@page import="conexiones.Conexion"%>
<%@page import="java.sql.*"%>
<%@page import="java.util.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // 1. Validar sesión de usuario
    model clienteSesion = (model) session.getAttribute("clienteLogueado");
    if (clienteSesion == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // 2. Consultar puntos actuales del cliente
    int puntosCliente = 0;
    Connection conPuntos = null;
    PreparedStatement psPuntos = null;
    ResultSet rsPuntos = null;

    try {
        Conexion conClass = new Conexion();
        conPuntos = conClass.getConexion();
        
        String sqlP = "SELECT puntos_fidelidad FROM clientes WHERE id_cliente = ?";
        psPuntos = conPuntos.prepareStatement(sqlP);
        psPuntos.setInt(1, clienteSesion.getIdcliente());
        rsPuntos = psPuntos.executeQuery();
        if (rsPuntos.next()) {
            puntosCliente = rsPuntos.getInt("puntos_fidelidad");
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if(rsPuntos != null) rsPuntos.close();
        if(psPuntos != null) psPuntos.close();
        if(conPuntos != null) conPuntos.close();
    }

    // 3. Consultar todos los cupones activos
    List<Map<String, Object>> listaCupones = new ArrayList<>();
    Connection conCup = null;
    PreparedStatement psCup = null;
    ResultSet rsCup = null;

    try {
        Conexion conClass = new Conexion();
        conCup = conClass.getConexion();
        
        String sqlC = "SELECT * FROM cupones_descuento WHERE activo = 1 ORDER BY puntos_requeridos ASC";
        psCup = conCup.prepareStatement(sqlC);
        rsCup = psCup.executeQuery();

        while (rsCup.next()) {
            Map<String, Object> cup = new HashMap<>();
            cup.put("id", rsCup.getInt("id_cupon"));
            cup.put("codigo", rsCup.getString("codigo_cupon"));
            cup.put("puntosReq", rsCup.getInt("puntos_requeridos"));
            cup.put("descuento", rsCup.getDouble("descuento_monto"));
            listaCupones.add(cup);
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if(rsCup != null) rsCup.close();
        if(psCup != null) psCup.close();
        if(conCup != null) conCup.close();
    }
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <title>Mis Puntos de Fidelidad</title>
        <link rel="stylesheet" href="styleMenu.css">
        <style>
            .puntos-container {
                max-width: 800px;
                margin: 30px auto;
                padding: 20px;
            }
            .banner-puntos {
                background: linear-gradient(135deg, #f57f17, #ffb300);
                color: white;
                padding: 25px;
                border-radius: 12px;
                text-align: center;
                box-shadow: 0 4px 10px rgba(0,0,0,0.1);
            }
            .grid-cupones {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
                gap: 15px;
                margin-top: 20px;
            }
            .cupon-card {
                border: 2px dashed #ffb300;
                border-radius: 10px;
                padding: 15px;
                background: #fff8e1;
                text-align: center;
            }
            .cupon-card.bloqueado {
                border-color: #ccc;
                background: #f5f5f5;
                opacity: 0.7;
            }
        </style>
    </head>
    <body>
        <div class="puntos-container">
            <a href="index.jsp" class="btn-seleccionar" style="background-color: #5d4037; display: inline-block; margin-bottom: 15px;">⬅️ Volver al Menú</a>
            
            <div class="banner-puntos">
                <h2>⭐ Programa de Fidelidad</h2>
                <p>Hola <b><%= clienteSesion.getNombre() %></b>, actualmente tienes:</p>
                <h1 style="font-size: 3em; margin: 10px 0;"><%= puntosCliente %> PTS</h1>
                <small>¡Acumula más puntos con cada compra que realices!</small>
            </div>

            <h3 style="margin-top: 30px; color: #4e342e;">🎟️ Cupones y Descuentos Disponibles</h3>
            
            <% if (listaCupones.isEmpty()) { %>
                <p>No hay cupones disponibles por el momento.</p>
            <% } else { %>
                <div class="grid-cupones">
                    <% 
                        for (Map<String, Object> c : listaCupones) { 
                            int req = (Integer) c.get("puntosReq");
                            boolean alcanza = puntosCliente >= req;
                    %>
                        <div class="cupon-card <%= alcanza ? "" : "bloqueado" %>">
                            <h3 style="margin: 0; color: #e65100;"><%= c.get("codigo") %></h3>
                            <p style="font-size: 1.2em; font-weight: bold; margin: 10px 0; color: #2e7d32;">
                                -$<%= String.format("%.2f", c.get("descuento")) %> OFF
                            </p>
                            <p style="margin: 5px 0; font-size: 0.9em;">Requiere: <b><%= req %> puntos</b></p>
                            
                            <% if (alcanza) { %>
                                <span style="background: #2e7d32; color: white; padding: 4px 8px; border-radius: 4px; font-size: 0.8em; font-weight: bold;">
                                    ✅ Disponible para usar
                                </span>
                            <% } else { %>
                                <span style="background: #757575; color: white; padding: 4px 8px; border-radius: 4px; font-size: 0.8em;">
                                    🔒 Te faltan <%= (req - puntosCliente) %> pts
                                </span>
                            <% } %>
                        </div>
                    <% } %>
                </div>
            <% } %>
        </div>
    </body>
</html>