<%@page import="DAO.ClienteDAO" %>
<%@page import="Model.model" %>
<%@page import="Model.modelDireccion" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if("POST".equalsIgnoreCase(request.getMethod())){
        model c = new model();
        c.setNombre(request.getParameter("Nombre"));
        c.setTelefono(request.getParameter("Telefono"));
        c.setCorreo(request.getParameter("Correo"));
        c.setPuntosFidelidad(0);

        modelDireccion d = new modelDireccion();
        d.setIdzona(Integer.parseInt(request.getParameter("IdZona")));
        d.setCallePrincipal(request.getParameter("CallePrincipal"));
        d.setCalleSecundaria(request.getParameter("CalleSecundaria"));
        d.setNumeroCasaDpto(request.getParameter("NumeroCasaDpto"));
        d.setReferencia(request.getParameter("Referencia"));
        d.setEsPrincipal(true);

        ClienteDAO dao = new ClienteDAO();
        
        if(dao.registrarClienteConDireccion(c, d)){

            session.setAttribute("clienteLogueado", c);
            response.sendRedirect("index.jsp");
        }else{
            %>
            <script>
                alert("Error al registrar el cliente");
            </script>
            <%
        }
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Registro de Cliente - Cafetería</title>
        <link rel="stylesheet" href="style.css">
    </head>
    <body>
        <h1>Registro de Cliente</h1>
        <div>
            <!-- EL ACTION APUNTA DIRECTAMENTE AL SERVLET -->
            <form action="RegistroClien" method="POST">
                
                <h3>Datos Personales</h3>
                <div>
                    <label>Nombre Completo</label>
                    <input type="text" name="nombre" class="form-control" required>
                </div>
                <div>
                    <label>Teléfono / WhatsApp</label>
                    <input type="tel" name="telefono" class="form-control" required>
                </div>
                <div>
                    <label>Correo Electrónico</label>
                    <input type="email" name="correo" class="form-control" required>
                </div>

                <h3>Dirección de Residencia</h3>
                <div>
                    <label>Zona / Sector</label>
                    <select name="idZona" class="form-control" required>
                        <option value="">-- Selecciona una zona --</option>
                        <option value="1">Sector Norte</option>
                        <option value="2">Sector Centro</option>
                        <option value="3">Sector Sur</option>
                    </select>
                </div>
                <div>
                    <label>Calle Principal</label>
                    <input type="text" name="callePrincipal" class="form-control" required>
                </div>
                <div>
                    <label>Calle Secundaria (Opcional)</label>
                    <input type="text" name="calleSecundaria" class="form-control">
                </div>
                <div>
                    <label>Referencia de la vivienda</label>
                    <textarea name="referencia" class="form-control" required></textarea>
                </div>

                <br>
                <button type="submit">Registrarme e Iniciar Sesión</button>
                <p>¿Ya tienes una cuenta? <a href="login.jsp">Inicia sesión aquí</a></p>
            </form>
        </div>
    </body>
</html>