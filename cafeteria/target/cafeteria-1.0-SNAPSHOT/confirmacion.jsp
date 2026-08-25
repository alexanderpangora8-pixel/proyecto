<%@page import="Model.model"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    model cliente = (model) session.getAttribute("clienteLogueado");
    if (cliente == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Pedido Confirmado - Cafetería</title>
        <link rel="stylesheet" href="styleMenu.css">
    </head>
    <body style="text-align: center; padding: 50px;">
        <div style="background: white; max-width: 500px; margin: 0 auto; padding: 30px; border-radius: 15px; box-shadow: 0 4px 15px rgba(0,0,0,0.1);">
            <h1 style="color: #27ae60;">🎉 ¡Pedido Recibido!</h1>
            <p>Gracias por tu compra, <b><%= cliente.getNombre() %></b>.</p>
            
            <hr>
            <p>Tu pedido ha sido registrado exitosamente en nuestro sistema y ya se encuentra en preparación.</p>
            <p><b>Tiempo estimado de entrega:</b> 25 - 40 minutos</p>
            
            <div style="margin-top: 30px;">
                <a href="index.jsp" class="btn-seleccionar" style="text-decoration: none; padding: 10px 20px;">
                    ☕ Volver al Menú
                </a>
            </div>
        </div>
    </body>
</html>