package controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "CarritoServlet", urlPatterns = {"/CarritoServlet"})
public class CarritoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String accion = request.getParameter("accion");
        HttpSession session = request.getSession();

        // 1. CAMBIAR ZONA DE ENVÍO
        if ("cambiarZona".equalsIgnoreCase(accion)) {
            try {
                int idZonaNueva = Integer.parseInt(request.getParameter("idZona"));
                
                conexiones.Conexion conClass = new conexiones.Conexion();
                Connection con = conClass.getConexion();
                
                String sql = "SELECT nombre_zona, costo_envio FROM zonas_cobertura WHERE id_zona = ?";
                PreparedStatement ps = con.prepareStatement(sql);
                ps.setInt(1, idZonaNueva);
                ResultSet rs = ps.executeQuery();
                
                if (rs.next()) {
                    session.setAttribute("costoEnvioSeleccionado", rs.getDouble("costo_envio"));
                    session.setAttribute("nombreZonaSeleccionada", rs.getString("nombre_zona"));
                    session.setAttribute("idZonaSeleccionada", idZonaNueva);
                }
                
                rs.close();
                ps.close();
                con.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
            
            response.sendRedirect("index.jsp");
            return;
        }

        // 2. ELIMINAR PRODUCTO DEL CARRITO
        if ("eliminar".equalsIgnoreCase(accion)) {
            String indexStr = request.getParameter("id");
            ArrayList<Map<String, Object>> carrito = (ArrayList<Map<String, Object>>) session.getAttribute("carrito");
            
            if (carrito != null && indexStr != null) {
                try {
                    int index = Integer.parseInt(indexStr);
                    if (index >= 0 && index < carrito.size()) {
                        carrito.remove(index);
                    }
                } catch (NumberFormatException e) {
                    e.printStackTrace();
                }
            }
        }
        
        response.sendRedirect("index.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");
        HttpSession session = request.getSession();

        // 3. AGREGAR PRODUCTO AL CARRITO
        if ("agregar".equalsIgnoreCase(accion)) {
            ArrayList<Map<String, Object>> carrito = (ArrayList<Map<String, Object>>) session.getAttribute("carrito");
            if (carrito == null) {
                carrito = new ArrayList<>();
            }

            try {
                int idProducto = Integer.parseInt(request.getParameter("IdProducto"));
                String nombre = request.getParameter("NombreProducto");
                double precioBase = Double.parseDouble(request.getParameter("PrecioBase"));
                int cantidad = Integer.parseInt(request.getParameter("Cantidad"));
                int idModificacion = Integer.parseInt(request.getParameter("IdModificacion"));
                String nombreMod = request.getParameter("NombreModificacion");
                double precioExtra = Double.parseDouble(request.getParameter("PrecioExtra"));

                double precioUnitario = precioBase + precioExtra;
                double subtotal = precioUnitario * cantidad;

                Map<String, Object> item = new HashMap<>();
                item.put("idProducto", idProducto);
                item.put("nombre", nombre);
                item.put("cantidad", cantidad);
                item.put("idModificacion", idModificacion);
                item.put("nombreMod", nombreMod);
                item.put("precioUnitario", precioUnitario);
                item.put("subtotal", subtotal);

                carrito.add(item);
                session.setAttribute("carrito", carrito);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        response.sendRedirect("index.jsp");
    }
}