<%-- 
    Document   : Pedido
    Created on : 19/11/2026, 3:48:31 p. m.
    Author     : maico
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, com.gamejod.modelo.ItemCarrito, com.gamejod.modelo.Pedido, com.gamejod.util.Html, com.gamejod.util.Moneda"%>
<%
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    Pedido pedido = (Pedido) request.getAttribute("pedido");
    @SuppressWarnings("unchecked")
    List<Pedido> historial = (List<Pedido>) request.getAttribute("historial");
    String errorBD = (String) request.getAttribute("errorBD");
    if (pedido == null && historial == null && errorBD == null) {
        response.sendRedirect("PedidoController");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>GameJod - Pedido</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Chewy&family=Open+Sans:wght@400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="carrito.css">
</head>
<body>
<main class="car-panel">
    <a class="car-volver" href="index.jsp">&larr; Volver al inicio</a>

    <% if (errorBD != null) { %>
        <h1 class="car-titulo">Mis pedidos</h1>
        <p class="car-aviso car-error"><%= Html.esc(errorBD) %></p>

    <% } else if (pedido != null) { %>
        <h1 class="car-titulo">¡Compra confirmada!</h1>
        <p class="car-aviso">Pedido #<%= pedido.getId() %> · <%= Html.esc(pedido.getFecha()) %></p>

        <div class="car-cabecera">
            <span>Producto</span>
            <span>Cantidad</span>
            <span>Total</span>
        </div>
        <% for (ItemCarrito it : pedido.getItems()) { %>
        <div class="car-fila">
            <div class="car-producto">
                <img class="car-img" src="<%= Html.esc(it.getImagen()) %>" alt="<%= Html.esc(it.getTitulo()) %>">
                <span class="car-nombre"><%= Html.esc(it.getTitulo()) %></span>
            </div>
            <div class="car-cantidad"><span class="car-num"><%= it.getCantidad() %></span></div>
            <div class="car-precio"><%= Moneda.cop(it.getTotal()) %></div>
        </div>
        <% } %>
        <div class="car-pie">
            <span class="car-total">Total: <%= Moneda.cop(pedido.getTotal()) %></span>
            <a class="car-boton" href="PedidoController">Mis pedidos</a>
        </div>

    <% } else { %>
        <h1 class="car-titulo">Mis pedidos</h1>
        <% if (historial.isEmpty()) { %>
            <div class="car-vacio">
                <p>Todavía no has comprado nada</p>
                <a class="car-boton" href="index.jsp">Ver juegos</a>
            </div>
        <% } else { %>
            <% for (Pedido p : historial) { %>
            <div class="car-fila">
                <div class="car-producto"><span class="car-nombre">Pedido #<%= p.getId() %></span></div>
                <div class="car-cantidad"><span><%= Html.esc(p.getFecha()) %></span></div>
                <div class="car-precio">
                    <a class="car-boton" href="PedidoController?id=<%= p.getId() %>"><%= Moneda.cop(p.getTotal()) %></a>
                </div>
            </div>
            <% } %>
        <% } %>
    <% } %>
</main>
</body>
</html>