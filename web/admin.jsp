<%-- 
    Document   : admin
    Created on : 11/12/2026, 3:17:54 p. m.
    Author     : maico
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, java.util.Map, com.gamejod.modelo.Juegocatalogo, com.gamejod.util.Html, com.gamejod.util.Moneda"%>
<%
    List<Juegocatalogo> juegos = (List<Juegocatalogo>) request.getAttribute("juegos");
    if (juegos == null) {
        response.sendRedirect("AdminController");
        return;
    }
    String vista = (String) request.getAttribute("vista");
    String aviso = request.getParameter("aviso");
    String q = request.getParameter("q") == null ? "" : request.getParameter("q");
    String yo = String.valueOf(session.getAttribute("usuario"));
    String token = "<input type='hidden' name='token' value='" + session.getAttribute("token") + "'>";
    String menu = "ofertas".equals(vista) || "nuevo".equals(vista) ? "agregar" : "editar".equals(vista) ? "lista" : vista;
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>GameJod - Admin panel</title>
    <link rel="stylesheet" href="admin.css">
</head>
<body>
<aside class="lateral">
    <img src="img/Gamjod.jpeg" alt="GameJod">
    <a class="<%= "lista".equals(menu) ? "activo" : "" %>" href="AdminController?vista=lista">Lista de juegos</a>
    <a class="<%= "agregar".equals(menu) ? "activo" : "" %>" href="AdminController?vista=agregar">Agregar</a>
    <a class="<%= "ocultar".equals(menu) ? "activo" : "" %>" href="AdminController?vista=ocultar">Ocultar</a>
</aside>

<div class="contenido">
    <header class="barra">
        <h1>¡HELLO <%= Html.esc(yo.toUpperCase()) %>!</h1>
        <% if ("lista".equals(vista) || "ocultar".equals(vista) || "admins".equals(vista)) { %>
        <form class="buscar" method="get" action="AdminController">
            <input type="hidden" name="vista" value="<%= vista %>">
            <input type="text" name="q" value="<%= Html.esc(q) %>" placeholder="Buscar...">
            <button type="submit" aria-label="Buscar">&#128269;</button>
        </form>
        <% } else { %><span class="buscar"></span><% } %>
        <details class="puntos">
            <summary aria-label="Opciones">&#8942;</summary>
            <div>
                <a href="index.jsp">Regresar al inicio</a>
                <% if ("maicol18".equalsIgnoreCase(yo)) { %>
                <a href="AdminController?vista=admins">Dar admin a desarrolladores</a>
                <% } %>
                <a class="salir" href="LogoutController">Salir del admin panel</a>
            </div>
        </details>
    </header>

    <% if ("ok".equals(aviso)) { %><p class="bien">Cambios guardados.</p><% } %>
    <% if ("datos".equals(aviso)) { %><p class="mal">Revisa los datos: nombre obligatorio, precio mayor que 0, stock 0 o más y descuento entre 0 y 90.</p><% } %>
    <% if ("foto".equals(aviso)) { %><p class="mal">Sube una imagen JPG o PNG de menos de 3 MB.</p><% } %>
    <% if ("permiso".equals(aviso)) { %><p class="mal">Solo maicol puede cambiar permisos, y el suyo no se quita.</p><% } %>
    <% if ("bd".equals(aviso)) { %><p class="mal">La base de datos rechazó el cambio. Mira el error en la consola de Tomcat.</p><% } %>

    <section class="caja">
    <% if (!q.isEmpty() && juegos.isEmpty() && ("lista".equals(vista) || "ocultar".equals(vista))) { %>
        <p class="nota">No se encontraron videojuegos con "<%= Html.esc(q) %>".</p>
    <% } %>
    <% if ("lista".equals(vista)) { %>
        <h2>LISTA DE VIDEOJUEGOS</h2>
        <% for (Juegocatalogo j : juegos) { %>
        <div class="fila">
            <div class="juego">
                <img src="<%= Html.esc(j.getImagen()) %>" alt="">
                <p><%= Html.esc(j.getTitulo()) %> <a href="AdminController?vista=editar&amp;id=<%= j.getId() %>" title="Editar">&#9998;</a></p>
                <% if (!j.isActivo()) { %><span class="etiqueta gris">Oculto</span><% } %>
            </div>
            <div class="datos">
                <a class="lapiz" href="AdminController?vista=editar&amp;id=<%= j.getId() %>" title="Editar">&#9998;</a>
                <% if (j.getDescuento() > 0) { %>
                    <del><%= Moneda.cop(j.getPrecioNormal()) %></del>
                    <span class="etiqueta">Oferta -<%= j.getDescuento() %>%</span>
                <% } %>
                <strong><%= Moneda.cop(j.getPrecio()) %></strong>
                <span>&#128722; Stock: <%= j.getStock() %></span>
                <% if (j.getStock() == 0) { %><span class="etiqueta">Agotado</span><% } %>
            </div>
        </div>
        <% } %>

    <% } else if ("editar".equals(vista)) { %>
        <h2>Editar videojuego</h2>
        <% for (Juegocatalogo j : juegos) {
               if (!String.valueOf(j.getId()).equals(request.getParameter("id"))) { continue; } %>
        <form class="formulario" method="post" action="AdminController" enctype="multipart/form-data">
            <%= token %>
            <input type="hidden" name="accion" value="editar">
            <input type="hidden" name="id" value="<%= j.getId() %>">
            <img src="<%= Html.esc(j.getImagen()) %>" alt="">
            <label>Nombre <input type="text" name="titulo" maxlength="100" value="<%= Html.esc(j.getTitulo()) %>" required></label>
            <label>Precio sin descuento <input type="number" name="precio" min="1" value="<%= j.getPrecioNormal() %>" required></label>
            <label>Stock <input type="number" name="stock" min="0" value="<%= j.getStock() %>" required></label>
            <label>Cambiar imagen (opcional) <input type="file" name="foto" accept=".jpg,.jpeg,.png"></label>
            <button type="submit">Guardar</button>
        </form>
        <% } %>

    <% } else if ("agregar".equals(vista)) { %>
        <h2>Agregar</h2>
        <div class="opcion"><span>+ Agregar videojuego</span>
            <span><a href="AdminController?vista=nuevo" title="Nuevo videojuego">+</a>
                  <a href="AdminController?vista=lista" title="Ver videojuegos">&#128269;</a></span></div>
        <div class="opcion"><span>+ Agregar oferta</span>
            <span><a href="AdminController?vista=ofertas" title="Nueva oferta">+</a>
                  <a href="AdminController?vista=ofertas#actuales" title="Ver ofertas">&#128269;</a></span></div>

    <% } else if ("nuevo".equals(vista)) { %>
        <h2>Nuevo videojuego</h2>
        <form class="formulario" method="post" action="AdminController" enctype="multipart/form-data">
            <%= token %>
            <input type="hidden" name="accion" value="agregar">
            <label>Nombre <input type="text" name="titulo" maxlength="100" required></label>
            <label>Categoría
                <select name="categoria">
                    <option>Accion</option><option>Aventura</option><option>RPG</option>
                    <option>Terror</option><option>Deportes</option><option>Indie</option>
                </select></label>
            <label>Plataforma <input type="text" name="plataforma" maxlength="50" value="PS5" required></label>
            <label>Precio <input type="number" name="precio" min="1" required></label>
            <label>Stock <input type="number" name="stock" min="0" required></label>
            <label>Imagen <input type="file" name="foto" accept=".jpg,.jpeg,.png" required></label>
            <button type="submit">Agregar</button>
        </form>

    <% } else if ("ofertas".equals(vista)) { %>
        <h2>Agregar oferta</h2>
        <form class="formulario" method="post" action="AdminController">
            <%= token %>
            <input type="hidden" name="accion" value="oferta">
            <label>Videojuego
                <select name="id">
                <% for (Juegocatalogo j : juegos) { %>
                    <option value="<%= j.getId() %>"><%= Html.esc(j.getTitulo()) %> (<%= Moneda.cop(j.getPrecioNormal()) %>)</option>
                <% } %>
                </select></label>
            <label>Descuento (%) <input type="number" name="descuento" min="1" max="90" required></label>
            <button type="submit">Poner oferta</button>
        </form>
        <h3 id="actuales">Ofertas actuales</h3>
        <% for (Juegocatalogo j : juegos) {
               if (j.getDescuento() == 0) { continue; } %>
        <form class="opcion" method="post" action="AdminController">
            <%= token %>
            <input type="hidden" name="accion" value="oferta">
            <input type="hidden" name="id" value="<%= j.getId() %>">
            <input type="hidden" name="descuento" value="0">
            <span><%= Html.esc(j.getTitulo()) %>: <del><%= Moneda.cop(j.getPrecioNormal()) %></del> <%= Moneda.cop(j.getPrecio()) %> (-<%= j.getDescuento() %>%)</span>
            <button type="submit">Quitar oferta</button>
        </form>
        <% } %>

    <% } else if ("ocultar".equals(vista)) { %>
        <h2>Ocultar</h2>
        <% for (Juegocatalogo j : juegos) { %>
        <div class="fila">
            <div class="juego">
                <img src="<%= Html.esc(j.getImagen()) %>" alt="">
                <p><%= Html.esc(j.getTitulo()) %> <a href="AdminController?vista=editar&amp;id=<%= j.getId() %>" title="Editar">&#9998;</a></p>
                <% if (!j.isActivo()) { %><span class="etiqueta gris">Oculto</span><% } %>
            </div>
            <div class="datos">
                <form method="post" action="AdminController">
                    <%= token %><input type="hidden" name="id" value="<%= j.getId() %>">
                    <button class="plano" name="accion" value="ocultar" <%= j.isActivo() ? "" : "disabled" %>>Ocultar videojuego &#128065;</button>
                    <button class="plano" name="accion" value="mostrar" <%= j.isActivo() ? "disabled" : "" %>>Agregar de nuevo &#128257;</button>
                </form>
            </div>
        </div>
        <% } %>

    <% } else if ("admins".equals(vista)) { %>
        <h2>Dar admin a desarrolladores</h2>
        <p class="nota">La persona debe registrarse primero en la tienda.</p>
        <% Map<String, String> usuarios = (Map<String, String>) request.getAttribute("usuarios");
           for (Map.Entry<String, String> u : usuarios.entrySet()) {
               boolean admin = "admin".equals(u.getValue()); %>
        <form class="opcion" method="post" action="AdminController">
            <%= token %>
            <input type="hidden" name="usuario" value="<%= Html.esc(u.getKey()) %>">
            <span><%= Html.esc(u.getKey()) %> <% if (admin) { %><span class="etiqueta">admin</span><% } %></span>
            <% if (u.getKey().equalsIgnoreCase(yo)) { %>
                <span>(tú)</span>
            <% } else if (admin) { %>
                <button name="accion" value="quitaradmin">Quitar admin</button>
            <% } else { %>
                <button name="accion" value="daradmin">Dar admin</button>
            <% } %>
        </form>
        <% } %>
    <% } %>
    </section>
</div>
</body>
</html>