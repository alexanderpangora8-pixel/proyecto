package controller;

import DAO.ClienteDAO;
import Model.model;
import Model.modelDireccion;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/RegistroClien")
public class Registrocliente extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Configurar codificación de caracteres para tildes y eñes
        request.setCharacterEncoding("UTF-8");

        // 1. Obtener parámetros del formulario registro.jsp
        String nombre = request.getParameter("nombre");
        String telefono = request.getParameter("telefono");
        String correo = request.getParameter("correo");

        int idZona = Integer.parseInt(request.getParameter("idZona"));
        String callePrincipal = request.getParameter("callePrincipal");
        String calleSecundaria = request.getParameter("calleSecundaria");
        String referencia = request.getParameter("referencia");

        // 2. Instanciar y llenar el Modelo de Cliente (model.java)
        model cliente = new model();
        cliente.setNombre(nombre);
        cliente.setTelefono(telefono);
        cliente.setCorreo(correo);
        cliente.setPuntosFidelidad(0); // Inicia con 0 puntos

        // 3. Instanciar y llenar el Modelo de Dirección (modelDireccion.java)
        modelDireccion direccion = new modelDireccion();
        direccion.setCallePrincipal(callePrincipal);
        direccion.setCalleSecundaria(calleSecundaria);
        direccion.setNumeroCasaDpto("S/N"); // Valor por defecto
        direccion.setReferencia(referencia);
        direccion.setEsPrincipal(true); // Al ser el registro inicial, es su dirección principal
        direccion.setIdzona(idZona);

        // 4. Guardar en Base de Datos vía DAO
        ClienteDAO dao = new ClienteDAO();
        boolean guardado = dao.registrarClienteConDireccion(cliente, direccion);

        if (guardado) {
            // REDIRECCIÓN DIRECTA A LOGIN CON PARÁMETRO DE ÉXITO
            response.sendRedirect("login.jsp?registro=exito");
        } else {
            // Si hay error, volver al registro
            response.sendRedirect("registro.jsp?error=1");
        }
    }
}