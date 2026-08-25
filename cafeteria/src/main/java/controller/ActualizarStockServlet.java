package controller;

import conexiones.Conexion;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "ActualizarStockServlet", urlPatterns = {"/ActualizarStockServlet"})
public class ActualizarStockServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        try {
            int idProducto = Integer.parseInt(request.getParameter("idProducto"));
            int nuevoStock = Integer.parseInt(request.getParameter("nuevoStock"));

            // Si el stock es mayor a 0, la disponibilidad pasa a ser 1 (Activo).
            // Si el stock es 0, pasa a ser 0 (Inactivo/Agotado).
            int nuevoEstadoDisponible = (nuevoStock > 0) ? 1 : 0;

            Conexion conClass = new Conexion();
            try (Connection con = conClass.getConexion();
                 PreparedStatement ps = con.prepareStatement(
                         "UPDATE productos SET stock = ?, disponible = ? WHERE id_producto = ?")) {
                
                ps.setInt(1, nuevoStock);
                ps.setInt(2, nuevoEstadoDisponible);
                ps.setInt(3, idProducto);
                
                ps.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // Redirigir de vuelta al menu/index para refrescar
        response.sendRedirect("index.jsp");
    }
}