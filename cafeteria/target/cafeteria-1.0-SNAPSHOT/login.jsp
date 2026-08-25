<%@page import="DAO.ClienteDAO" %>
<%@page import="Model.model" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if("POST".equalsIgnoreCase(request.getMethod())){
        String correo = request.getParameter("Correo");
        String telefono = request.getParameter("Telefono");

        ClienteDAO dao = new ClienteDAO();
        model cliente = dao.loginCliente(correo, telefono);

        if(cliente != null){
            // 1. Guardar el objeto cliente completo en la sesión
            session.setAttribute("clienteLogueado", cliente);
            
            // 2. Guardar el rol explícitamente en la sesión
            String rol = cliente.getRol();
            session.setAttribute("rolUsuario", rol);

            // 3. Redirección condicional según el rol
            if("ADMIN".equalsIgnoreCase(rol) || "BARISTA".equalsIgnoreCase(rol)){
                response.sendRedirect("adminPedidos.jsp");
            } else {
                response.sendRedirect("index.jsp");
            }
            return;
        }else{
            %>
            <script>
                alert("Correo o teléfono incorrecto. Intenta de nuevo.");
            </script>
            <%
        }
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Iniciar Sesión - Cafetería</title>
        <link rel="stylesheet" href="style.css">
    </head>
    <body>
        <h1>Iniciar Sesión</h1>
        <p>Ingresa tus datos para realizar tu pedido a domicilio</p>

        <div>
            <form method="POST">
                <input type="hidden" name="accion" value="login">
                
                <div>
                    <label>Correo Electrónico</label>
                    <input type="email" name="Correo" class="form-control" placeholder="ejemplo@correo.com" required>
                </div>

                <div>
                    <label>Teléfono / WhatsApp</label>
                    <input type="tel" name="Telefono" class="form-control" placeholder="0991234567" required>
                </div>

                <button type="submit">Ingresar y Pedir</button>
            </form>

            <br>
            <p>¿Aún no tienes una cuenta? <a href="registro.jsp">Regístrate aquí</a></p>
        </div>
    </body>
</html>