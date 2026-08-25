package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "EliminarPedidoServlet", urlPatterns = {"/EliminarPedidoServlet"})
public class EliminarPedidoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Limpia cualquier selección o sesión del producto si se guardó en backend
        HttpSession session = request.getSession();
        session.removeAttribute("productoCarrito");

        // Redirecciona de vuelta al index.jsp
        response.sendRedirect("index.jsp");
    }
}