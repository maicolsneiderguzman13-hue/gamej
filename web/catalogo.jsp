<%-- 
    Document   : catalogo
    Created on : 18/11/2026, 4:25:17 p. m.
    Author     : maico
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.gamejod.modelo.Juegocatalogo"%>
<%@page import="com.gamejod.util.Html"%>
<%@page import="com.gamejod.util.Moneda"%>
<%
    @SuppressWarnings("unchecked")
    List<Juegocatalogo> juegos = (List<Juegocatalogo>) request.getAttribute("juegos");
    @SuppressWarnings("unchecked")
    List<String> categorias = (List<String>) request.getAttribute("categorias");
    @SuppressWarnings("unchecked")
    List<String> plataformas = (List<String>) request.getAttribute("plataformas");
    String q = (String) request.getAttribute("q");
    String categoriaSel = (String) request.getAttribute("categoriaSel");
    String plataformaSel = (String) request.getAttribute("plataformaSel");
    String errorBD = (String) request.getAttribute("errorBD");
    if (q == null) q = "";
    if (categoriaSel == null) categoriaSel = "";
    if (plataformaSel == null) plataformaSel = "";
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Gamejod - Catálogo</title>
<link rel="stylesheet" href="index.css">
<link rel="stylesheet" href="catalogo.css">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" />
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Press+Start+2P&display=swap" rel="stylesheet">
</head>
<body>
    <nav class="navbar-top">
        <div style="display: flex; align-items: center; flex-wrap: nowrap; gap: 20px; width: 100%;">
            <a href="index.jsp" style="flex-shrink: 0;"><img src="img/Gamjod.jpeg" alt="Gamejod" style="height: 120px; width: auto;"></a>

            <%@ include file="/WEB-INF/buscador.jspf" %>

            <div class="nav-icons">
                <% if (session.getAttribute("usuario") != null) { %>
                    <span class="btn-start" style="cursor:default;">Hola, <%= Html.esc(String.valueOf(session.getAttribute("usuario"))) %></span>
                <% } else { %>
                    <button class="btn-start" onclick="window.location.href='login.jsp'">START</button>
                <% } %>
                <div class="nav-icons-bottom">
                    <a href="CarritoController" title="Carrito" style="text-decoration:none;"><i class="bi bi-cart3 nav-icon"></i></a>
                </div>
            </div>
        </div>
    </nav>

    <main class="catalogo container-fluid px-4 mt-3">
        <h1 class="catalogo-titulo">
            <% if (!q.isEmpty()) { %>Resultados para «<%= Html.esc(q) %>»<% } else { %>Catálogo<% } %>
        </h1>

        <form class="catalogo-filtros" action="CatalogoController" method="get">
            <input type="hidden" name="q" value="<%= Html.esc(q) %>">
            <label>Categoría
                <select name="categoria">
                    <option value="">Todas</option>
                    <% if (categorias != null) for (String c : categorias) { %>
                        <option value="<%= Html.esc(c) %>" <%= categoriaSel.equals(c) ? "selected" : "" %>><%= Html.esc(c) %></option>
                    <% } %>
                </select>
            </label>
            <label>Plataforma
                <select name="plataforma">
                    <option value="">Todas</option>
                    <% if (plataformas != null) for (String p : plataformas) { %>
                        <option value="<%= Html.esc(p) %>" <%= plataformaSel.equals(p) ? "selected" : "" %>><%= Html.esc(p) %></option>
                    <% } %>
                </select>
            </label>
            <button type="submit">Filtrar</button>
            <a href="CatalogoController?q=<%= java.net.URLEncoder.encode(q, "UTF-8") %>">Quitar filtros</a>
        </form>

        <% if (errorBD != null) { %>
            <p class="catalogo-aviso catalogo-error"><%= Html.esc(errorBD) %></p>
        <% } else if (juegos == null || juegos.isEmpty()) { %>
            <p class="catalogo-aviso">No encontramos juegos con esos criterios. Prueba con otro nombre o quita los filtros.</p>
        <% } else { %>
            <p class="catalogo-aviso"><%= juegos.size() %> <%= juegos.size() == 1 ? "juego encontrado" : "juegos encontrados" %></p>
            <div class="row g-3">
                <% for (Juegocatalogo j : juegos) { %>
                    <div class="col-6 col-sm-4 col-md-3 col-lg-2">
                        <a class="juego-card" href="JuegoDetalleController?id=<%= j.getId() %>">
                            <img src="<%= Html.esc(j.getImagen()) %>" alt="<%= Html.esc(j.getTitulo()) %>">
                            <span class="juego-nombre"><%= Html.esc(j.getTitulo()) %></span>
                            <span class="juego-meta"><%= Html.esc(j.getCategoria()) %> · <%= Html.esc(j.getPlataforma()) %></span>
                            <% if (j.isProximamente()) { %>
                                <span class="juego-etiqueta">Próximamente</span>
                            <% } else if (j.getStock() <= 0) { %>
                                <span class="juego-etiqueta agotado">Agotado</span>
                            <% } else { %>
                                <% if (j.getDescuento() > 0) { %>
                                    <span style="background:#e53935;color:#fff;border-radius:4px;padding:0 6px">Oferta -<%= j.getDescuento() %>%</span>
                                    <del><%= Moneda.cop(j.getPrecioNormal()) %></del>
                                <% } %>
                                <span class="juego-precio"><%= Moneda.cop(j.getPrecio()) %></span>
                            <% } %>
                        </a>
                    </div>
                <% } %>
            </div>
        <% } %>
    </main>

    <script src="buscador.js" defer></script>
</body>
</html>
