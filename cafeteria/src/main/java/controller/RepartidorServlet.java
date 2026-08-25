package controller;

import DAO.RepartidorDAO;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "RepartidorServlet", urlPatterns = {"/RepartidorServlet"})
public class RepartidorServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");
        RepartidorDAO dao = new RepartidorDAO();

        if ("guardarRepartidor".equals(accion)) {
            String nombre = request.getParameter("nombre");
            String telefono = request.getParameter("telefono");
            String vehiculo = request.getParameter("vehiculo");

            boolean exito = dao.registrarRepartidor(nombre, telefono, vehiculo);

            if (exito) {
                response.sendRedirect("nuevoRepartidor.jsp?registrado=true");
            } else {
                response.sendRedirect("nuevoRepartidor.jsp?error=true");
            }
        } else if ("eliminarRepartidor".equals(accion)) {
            int idRepartidor = Integer.parseInt(request.getParameter("idRepartidor"));
            boolean exito = dao.eliminarRepartidor(idRepartidor);

            if (exito) {
                response.sendRedirect("nuevoRepartidor.jsp?eliminado=true");
            } else {
                response.sendRedirect("nuevoRepartidor.jsp?error=true");
            }
        }
    }
}