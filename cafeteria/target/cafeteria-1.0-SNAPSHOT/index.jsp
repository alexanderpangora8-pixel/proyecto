<%@page import="DAO.ModificacionDAO" %>
<%@page import="DAO.PedidoDAO" %>
<%@page import="Model.model" %>
<%@page import="Model.modelPedido" %>
<%@page import="conexiones.Conexion" %>
<%@page import="java.sql.*" %>
<%@page import="java.util.List" %>
<%@page import="java.util.ArrayList" %>
<%@page import="java.util.Map" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // 1. Validar sesión de usuario
    model clienteSesion = (model) session.getAttribute("clienteLogueado");
    if (clienteSesion == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Actualizar los puntos del cliente en la sesión desde la Base de Datos
    Connection conPuntos = null;
    PreparedStatement psPuntos = null;
    ResultSet rsPuntos = null;
    try {
        Conexion conClass = new Conexion();
        conPuntos = conClass.getConexion();
        String sqlPuntos = "SELECT puntos_fidelidad FROM clientes WHERE id_cliente = ?";
        psPuntos = conPuntos.prepareStatement(sqlPuntos);
        psPuntos.setInt(1, clienteSesion.getIdcliente());
        rsPuntos = psPuntos.executeQuery();
        if (rsPuntos.next()) {
            clienteSesion.setPuntosFidelidad(rsPuntos.getInt("puntos_fidelidad"));
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if(rsPuntos != null) rsPuntos.close();
        if(psPuntos != null) psPuntos.close();
        if(conPuntos != null) conPuntos.close();
    }

    boolean esAdmin = "ADMIN".equalsIgnoreCase(clienteSesion.getRol());

    // 2. Cargar la Zona del cliente desde la BD
    String nombreZonaCliente = "Cobertura General";
    double costoEnvioCliente = 1.50;

    Connection conZona = null;
    PreparedStatement psZona = null;
    ResultSet rsZona = null;

    try {
        Conexion conClass = new Conexion();
        conZona = conClass.getConexion();
        
        String sqlZona = "SELECT z.nombre_zona, z.costo_envio " +
                         "FROM direcciones_cliente d " +
                         "JOIN zonas_cobertura z ON d.id_zona = z.id_zona " +
                         "WHERE d.id_cliente = ? LIMIT 1";
        
        psZona = conZona.prepareStatement(sqlZona);
        psZona.setInt(1, clienteSesion.getIdcliente());
        rsZona = psZona.executeQuery();

        if (rsZona.next()) {
            nombreZonaCliente = rsZona.getString("nombre_zona");
            costoEnvioCliente = rsZona.getDouble("costo_envio");
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if(rsZona != null) rsZona.close();
        if(psZona != null) psZona.close();
        if(conZona != null) conZona.close();
    }

    // 3. Cargar Modificaciones
    ModificacionDAO modDao = new ModificacionDAO();
    List<Map<String, Object>> listaModificaciones = modDao.obtenerModificaciones();

    // 4. Procesar confirmación del pedido final
    if ("POST".equalsIgnoreCase(request.getMethod()) && "guardar".equals(request.getParameter("accion"))) {
        ArrayList<Map<String, Object>> carritoEnvio = (ArrayList<Map<String, Object>>) session.getAttribute("carrito");
        if (carritoEnvio != null && !carritoEnvio.isEmpty()) {
            
            List<modelPedido> listaProductos = new ArrayList<>();
            for (Map<String, Object> item : carritoEnvio) {
                modelPedido ped = new modelPedido();
                
                ped.setIdPedido((Integer) item.get("idProducto"));      
                ped.setIdCliente((Integer) item.get("cantidad"));        
                
                Object modObj = item.get("idModificacion");
                int idMod = 1;
                if (modObj instanceof Integer) {
                    idMod = (Integer) modObj;
                } else if (modObj instanceof String) {
                    idMod = Integer.parseInt((String) modObj);
                }
                ped.setIdDireccion(idMod);                               
                
                double precio = (Double) item.get("precioUnitario");
                int cantidad = (Integer) item.get("cantidad");
                ped.setMontoTotal(precio * cantidad);                  
                
                listaProductos.add(ped);
            }

            PedidoDAO dao = new PedidoDAO();
            boolean exito = dao.registrarPedidoCompleto(
                clienteSesion.getIdcliente(), 
                listaProductos, 
                request.getParameter("MetodoPago"), 
                request.getParameter("Notas"),
                request.getParameter("CodigoCupon")
            );
            
            if (exito) {
                session.removeAttribute("carrito"); 
                response.sendRedirect("confirmacion.jsp"); 
                return;
            } else {
                %>
                <script>alert("Hubo un error al procesar la compra. Verifica tu cupón/puntos e inténtalo de nuevo.");</script>
                <%
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <title>Menú de Pedido - Cafetería</title>
        <link rel="stylesheet" href="styleMenu.css">
        <script>
            function actualizarDatosMod(selectElement, hiddenNombreId, hiddenPrecioId) {
                var selectedOption = selectElement.options[selectElement.selectedIndex];
                document.getElementById(hiddenNombreId).value = selectedOption.getAttribute('data-nombre');
                document.getElementById(hiddenPrecioId).value = selectedOption.getAttribute('data-precio');
            }
        </script>
    </head>
    <body>
        <!-- ENCABEZADO -->
        <header class="header-container" style="display: flex !important; justify-content: space-between !important; align-items: center !important; width: 100% !important;">
            <div class="header-title">
                <h1>☕ Haz tu Pedido a Domicilio</h1>
                <p>Bienvenido/a, <b><%= clienteSesion.getNombre() %></b> (Tienes <b><%= clienteSesion.getPuntosFidelidad() %> PTS</b>)</p>
            </div>
            <nav class="nav-links" style="display: flex !important; gap: 10px !important; margin-left: auto !important;">
                <% if (esAdmin) { %>
                    <a href="adminPedidos.jsp" class="btn-seleccionar" style="background-color: #3e2723; width: auto !important; margin: 0 !important; display: inline-flex !important; white-space: nowrap !important;">
                        📦 Admin Pedidos
                    </a>
                <% } %>

                <a href="misPedidos.jsp" class="btn-seleccionar" style="width: auto !important; margin: 0 !important; display: inline-flex !important; white-space: nowrap !important;">
                    📋 Mis Pedidos
                </a>
                <a href="login.jsp" class="btn-eliminar" style="width: auto !important; margin: 0 !important; display: inline-flex !important; white-space: nowrap !important;">
                    🚪 Cerrar Sesión
                </a>
                <a href="puntos.jsp" class="btn-seleccionar" style="background-color: #f57f17; color: white; width: auto !important; margin: 0 !important; display: inline-flex !important; white-space: nowrap !important;">
                    ⭐ Mis Puntos (<%= clienteSesion.getPuntosFidelidad() %>)
                </a>
            </nav>
        </header>

        <!-- TARJETA INFORMATIVA DE ZONA -->
        <div class="card-zona">
            <span style="font-size: 1.2em;">📍</span>
            <div>
                <b>Tu Zona de Entrega:</b> <span><%= nombreZonaCliente %></span> 
                <span style="color: var(--verde-matcha); font-weight: bold; margin-left: 8px;">($<%= String.format("%.2f", costoEnvioCliente) %>)</span>
            </div>
        </div>

        <h3>1. Elige tu Producto</h3>
        <div class="menu-container">
            <% 
                Connection conProd = null;
                PreparedStatement psProd = null;
                ResultSet rsProd = null;

                String imgDefault = "https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=400";
                String[] imagenes = {
                    imgDefault, 
                    "https://images.unsplash.com/photo-1534778101976-62847782c213?w=400", 
                    "https://tse2.mm.bing.net/th/id/OIP.ndGWNtSSmg-Fs4wefa-NWgHaE7?r=0&rs=1&pid=ImgDetMain&o=7&rm=3", 
                    "https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=400", 
                    "https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=400"  
                };

                try {
                    Conexion conClass = new Conexion();
                    conProd = conClass.getConexion();
                    
                    String sqlProd;
                    if (esAdmin) {
                        sqlProd = "SELECT id_producto, nombre, precio_base, stock FROM productos";
                    } else {
                        sqlProd = "SELECT id_producto, nombre, precio_base, stock FROM productos WHERE disponible = 1 OR stock > 0";
                    }

                    psProd = conProd.prepareStatement(sqlProd);
                    rsProd = psProd.executeQuery();

                    boolean hayProductos = false;

                    while (rsProd.next()) {
                        int pId = rsProd.getInt("id_producto");
                        String pNom = rsProd.getString("nombre");
                        double pPrecio = rsProd.getDouble("precio_base");
                        int pStock = rsProd.getInt("stock");

                        if (pStock <= 0 && !esAdmin) {
                            continue; 
                        }

                        hayProductos = true;
                        String pImg = (pId > 0 && pId < imagenes.length) ? imagenes[pId] : imgDefault;
            %>
            <div class="producto-card">
                <img src="<%= pImg %>" alt="<%= pNom %>">
                <div class="producto-header">
                    <span class="producto-title"><%= pNom %></span>
                    <span class="producto-precio">$<%= String.format("%.2f", pPrecio) %></span>
                </div>

                <% if (esAdmin) { %>
                    <form action="ActualizarStockServlet" method="POST" style="background: #fdf8f5; padding: 8px; border-radius: 8px; margin: 8px 0; border: 1px dashed #8d6e63; text-align: left;">
                        <input type="hidden" name="idProducto" value="<%= pId %>">
                        <label style="font-size: 0.8rem; font-weight: bold; color: #4e342e; display: block; margin-bottom: 3px;">✏️ Stock (Admin):</label>
                        <div style="display: flex; gap: 5px; align-items: center;">
                            <input type="number" name="nuevoStock" value="<%= pStock %>" min="0" class="form-control-sm" style="width: 70px; padding: 4px;">
                            <button type="submit" class="btn-seleccionar" style="margin: 0; padding: 4px 10px; font-size: 0.8rem; background-color: #2e7d32;">Guardar</button>
                        </div>
                    </form>
                <% } %>

                <form action="CarritoServlet" method="POST">
                    <input type="hidden" name="accion" value="agregar">
                    <input type="hidden" name="IdProducto" value="<%= pId %>">
                    <input type="hidden" name="NombreProducto" value="<%= pNom %>">
                    <input type="hidden" name="PrecioBase" value="<%= pPrecio %>">

                    <div class="opciones-producto">
                        <p class="stock-info">Disponibles en tienda: <b><%= pStock %></b></p>

                        <% if (listaModificaciones != null && !listaModificaciones.isEmpty()) { %>
                            <label>Personalización:</label>
                            <select name="IdModificacion" class="form-control-sm" onchange="actualizarDatosMod(this, 'modNom_<%= pId %>', 'modPrec_<%= pId %>')">
                                <% for (Map<String, Object> m : listaModificaciones) { %>
                                    <option value="<%= m.get("id") %>" data-nombre="<%= m.get("nombre") %>" data-precio="<%= m.get("precio") %>">
                                        <%= m.get("nombre") %> <%= (Double)m.get("precio") > 0 ? "(+$" + String.format("%.2f", (Double)m.get("precio")) + ")" : "" %>
                                    </option>
                                <% } %>
                            </select>
                            <input type="hidden" id="modNom_<%= pId %>" name="NombreModificacion" value="<%= listaModificaciones.get(0).get("nombre") %>">
                            <input type="hidden" id="modPrec_<%= pId %>" name="PrecioExtra" value="<%= listaModificaciones.get(0).get("precio") %>">
                        <% } %>

                        <label>Cantidad:</label>
                        <input type="number" name="Cantidad" value="1" min="1" max="<%= pStock > 0 ? pStock : 1 %>" class="form-control-sm">
                    </div>

                    <button type="submit" class="btn-seleccionar" <%= pStock <= 0 ? "disabled" : "" %>>
                        <%= pStock > 0 ? "🛒 Agregar al Carrito" : "Agotado" %>
                    </button>
                </form>
            </div>
            <% 
                    }
                    if (!hayProductos) {
            %>
                        <p class="sin-productos">No hay productos disponibles en este momento.</p>
            <%
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                } finally {
                    if (rsProd != null) rsProd.close();
                    if (psProd != null) psProd.close();
                    if (conProd != null) conProd.close();
                }
            %>
        </div>

        <!-- CARRITO Y TOTALES -->
        <div class="seccion-pago">
            <h3>🛒 Carrito de Compras</h3>
            <table class="tabla-carrito">
                <thead>
                    <tr>
                        <th>Producto</th>
                        <th>Extra</th>
                        <th>Cant.</th>
                        <th>Precio Unit.</th>
                        <th>Subtotal</th>
                        <th>Acción</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        ArrayList<Map<String, Object>> carrito = (ArrayList<Map<String, Object>>) session.getAttribute("carrito");
                        double subtotalProductos = 0.0;

                        if (carrito == null || carrito.isEmpty()) {
                    %>
                        <tr><td colspan="6" class="carrito-vacio">🛒 El carrito está vacío.</td></tr>
                    <%
                        } else {
                            for (int i = 0; i < carrito.size(); i++) {
                                Map<String, Object> item = carrito.get(i);
                                double sub = (Double) item.get("subtotal");
                                subtotalProductos += sub;
                    %>
                        <tr>
                            <td><b><%= item.get("nombre") %></b></td>
                            <td><small><%= item.get("nombreMod") %></small></td>
                            <td><b><%= item.get("cantidad") %></b></td>
                            <td>$<%= String.format("%.2f", item.get("precioUnitario")) %></td>
                            <td><b>$<%= String.format("%.2f", sub) %></b></td>
                            <td><a href="CarritoServlet?accion=eliminar&id=<%= i %>" class="btn-eliminar">❌ Eliminar</a></td>
                        </tr>
                    <%
                            }
                        }
                        double totalPagar = subtotalProductos > 0 ? (subtotalProductos + costoEnvioCliente) : costoEnvioCliente;
                    %>
                </tbody>
            </table>

            <div class="calculadora-totales">
                <p>Subtotal Productos: <span>$<%= String.format("%.2f", subtotalProductos) %></span></p>
                <p>Costo Envío (<%= nombreZonaCliente %>): <span>$<%= String.format("%.2f", costoEnvioCliente) %></span></p>
                <p class="total-destacado">Total Estimado (Sin Cupón): <span>$<%= String.format("%.2f", totalPagar) %></span></p>
            </div>

            <form method="POST" action="index.jsp">
                <input type="hidden" name="accion" value="guardar">
                
                <!-- SELECCIÓN DE CUPÓN DESDE SUS PUNTOS -->
                <div class="campo-form" style="margin-bottom: 12px;">
                    <label><b>🎟️ Aplicar Cupón por Puntos:</b></label>
                    <select name="CodigoCupon" class="form-control-sm" style="font-weight: bold; color: #e65100;">
                        <option value="">-- Sin cupón / No canjear puntos --</option>
                        <%
                            Connection conCup = null;
                            PreparedStatement psCup = null;
                            ResultSet rsCup = null;
                            try {
                                Conexion conClass = new Conexion();
                                conCup = conClass.getConexion();
                                String sqlCup = "SELECT codigo_cupon, puntos_requeridos, descuento_monto "
                                              + "FROM cupones_descuento "
                                              + "WHERE activo = 1 AND puntos_requeridos <= ? "
                                              + "ORDER BY puntos_requeridos ASC";
                                psCup = conCup.prepareStatement(sqlCup);
                                psCup.setInt(1, clienteSesion.getPuntosFidelidad());
                                rsCup = psCup.executeQuery();

                                while (rsCup.next()) {
                                    String cod = rsCup.getString("codigo_cupon");
                                    int pts = rsCup.getInt("puntos_requeridos");
                                    double desc = rsCup.getDouble("descuento_monto");
                        %>
                                    <option value="<%= cod %>">
                                        <%= cod %> - Descuento de $<%= String.format("%.2f", desc) %> (<%= pts %> PTS)
                                    </option>
                        <%
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            } finally {
                                if (rsCup != null) rsCup.close();
                                if (psCup != null) psCup.close();
                                if (conCup != null) conCup.close();
                            }
                        %>
                    </select>
                </div>

                <div class="campo-form">
                    <label><b>Notas especiales:</b></label>
                    <textarea name="Notas" class="form-control-sm" rows="2" placeholder="Ej: Muy caliente, sin azúcar..."></textarea>
                </div>
                <div class="campo-form">
                    <label><b>Método de Pago:</b></label>
                    <select name="MetodoPago" class="form-control-sm" required>
                        <option value="Efectivo">Efectivo en puerta</option>
                        <option value="Datafono movil">Datáfono móvil</option>
                        <option value="Transferencia">Transferencia bancaria</option>
                    </select>
                </div>
                <br>
                <button type="submit" class="btn-seleccionar btn-confirmar" <%= (carrito == null || carrito.isEmpty()) ? "disabled" : "" %>>
                    🛒 Confirmar Pedido
                </button>
            </form>
        </div>
    </body>
</html>