<%-- 
    Document   : index
    Created on : 21/08/2026, 9:06:31 p. m.
    Author     : maico
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.gamejod.util.Html, com.gamejod.util.Moneda"%>
<%@page import="com.gamejod.dao.AdminDAO, com.gamejod.dao.JuegoDAO, com.gamejod.modelo.Juegocatalogo"%>
<%@page import="java.util.ArrayList, java.util.List, java.util.Map, java.util.LinkedHashMap"%>
<%
    Map<Integer, Juegocatalogo> porId = new LinkedHashMap<>();
    boolean esAdmin = false;
    boolean falloBD = false;
    try {
        for (Juegocatalogo j : new JuegoDAO().listar(null, null, null)) {
            porId.put(j.getId(), j);
        }
        if (session.getAttribute("usuario") != null) {
            esAdmin = new AdminDAO().esAdmin(String.valueOf(session.getAttribute("usuario")));
        }
    } catch (java.sql.SQLException e) {
        falloBD = true;
    }
    String[] secciones = {"vistos recientemente", "Basados en tus intereses", "Pura Accion", "Nuevos"};
    int[][] ids = {{1, 2, 3, 4}, {5, 6, 7, 8}, {9, 10, 11, 12, 13}};
    List<List<Juegocatalogo>> filas = new ArrayList<>();
    Map<Integer, Juegocatalogo> resto = new LinkedHashMap<>(porId);
    for (int[] grupo : ids) {
        List<Juegocatalogo> fila = new ArrayList<>();
        for (int id : grupo) {
            if (porId.containsKey(id)) {
                fila.add(porId.get(id));
                resto.remove(id);
            }
        }
        filas.add(fila);
    }
    filas.add(new ArrayList<>(resto.values()));
%>
<!DOCTYPE html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Gamejod</title>
<link rel="stylesheet" href="index.css">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" />
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Press+Start+2P&display=swap" rel="stylesheet">
</head>
<body>
    <nav class="navbar-top">
        <div style="display: flex; align-items: center; flex-wrap: nowrap; gap: 20px; width: 100%;">
            <img src="img/Gamjod.jpeg" style="height: 200px; width: auto; flex-shrink: 0;">

        <%@ include file="/WEB-INF/buscador.jspf" %>

         <div class="nav-icons">
            <% if (session.getAttribute("usuario") != null) { %>
                <span class="btn-start" style="cursor:default;">Hola, <%= Html.esc(String.valueOf(session.getAttribute("usuario"))) %></span>
            <% } else { %>
                <button class="btn-start" onclick="window.location.href='login.jsp'">START</button>
            <% } %>
            <% if (esAdmin) { %>
                <a href="AdminController" style="color:#fff;text-align:center;text-decoration:none;">
                    <i class="bi bi-controller" style="font-size:32px;display:block;"></i><span class="nav-icon-label">Admin panel</span>
                </a>
            <% } %>
            <div class="nav-icons-bottom">
             <div class="text-center perfil-wrap" tabindex="0">
                <i class="bi bi-person nav-icon" style="display:block;"></i>
                   <span class="nav-icon-label">perfil</span>
                <div class="perfil-menu">
                    <% if (session.getAttribute("usuario") != null) { %>
                        <div class="perfil-item"><i class="bi bi-person-circle"></i> <%= Html.esc(String.valueOf(session.getAttribute("usuario"))) %></div>
                        <a class="perfil-item" href="login.jsp"><i class="bi bi-plus-lg"></i> Añadir cuenta</a>
                        <a class="perfil-link" href="PedidoController"><i class="bi bi-clock-history"></i> Historial de pedidos</a>
                        <a class="perfil-salir" href="LogoutController">Salir</a>
                    <% } else { %>
                        <a class="perfil-item" href="login.jsp"><i class="bi bi-box-arrow-in-right"></i> Iniciar sesión</a>
                        <a class="perfil-item" href="registro.jsp"><i class="bi bi-person-plus"></i> Crear cuenta</a>
                    <% } %>
                </div>
             </div>
                <div class="text-center">
                      <i class="bi bi-star nav-icon" style="display:block;"></i>
                      <span class="nav-icon-label">favoritos</span>
                </div>
                <a href="CarritoController" title="Carrito" style="text-decoration:none;"><i class="bi bi-cart3 nav-icon"></i></a>
                <i class="bi bi-gear nav-icon"></i>
            </div>
            </div>
        </div>
    </nav>

    <nav class="nav-menu">
        <div class="container-fluid d-flex aling-items-center py-0" style="width: 100%;">
            <div class="dropdown flex-fill text-center">
                 <a class="nav-link dropdown-toggle w-100 py-2" href="#" data-bs-toggle="dropdown">categorias</a>
                 <ul class="dropdown-menu">
                    <li> <a class="dropdown-item" href="CatalogoController?categoria=Accion">accion</a></li>
                    <li> <a class="dropdown-item" href="CatalogoController?categoria=Aventura">aventura</a></li>
                    <li> <a class="dropdown-item" href="CatalogoController?categoria=RPG">RPG</a></li>
                    <li> <a class="dropdown-item" href="CatalogoController?categoria=Terror">terror</a></li>
                    <li> <a class="dropdown-item" href="CatalogoController?categoria=Deportes">deportes</a></li>
                    <li> <a class="dropdown-item" href="CatalogoController?categoria=Indie">indie</a></li>
                 </ul>
            </div>

            <a class="nav-link flex-fill text-center py-2" href="CatalogoController?ofertas=1">ofertas</a>
            <a class="nav-link flex-fill text-center py-2" href="#">vender</a>

            <div class="dropdown flex-fill text-center">
                <a class="nav-link dropdown-toggle w-100 py-2" href="#" data-bs-toggle="dropdown">comunidad</a>
                <ul class="dropdown-menu">
                    <li> <a class="dropdown-item" href="#">foros</a></li>
                    <li> <a class="dropdown-item" href="#">reseñas</a></li>
                    <li> <a class="dropdown-item" href="#">eventos</a></li>
                </ul>
            </div>
        </div>
    </nav>

    <main class="conteiner-fluid px4 mt-3">
        <% if (falloBD) { %><p class="text-center text-white">No se pudieron cargar los juegos.</p><% } %>
        <% for (int s = 0; s < filas.size(); s++) {
               if (filas.get(s).isEmpty()) { continue; } %>
        <h2 class="selection-tittle"><%= secciones[s] %></h2>
        <div class="game-row">
            <div class="row g-3 justify-content-center">
                <% for (Juegocatalogo juego : filas.get(s)) { %>
                <div class="col-6 col-sm-4 col-md-3 col-lg-2">
                    <a class="game-card" href="JuegoDetalleController?id=<%= juego.getId() %>" style="display:block;text-decoration:none;color:inherit;">
                        <img src="<%= Html.esc(juego.getImagen()) %>" alt="<%= Html.esc(juego.getTitulo()) %>">
                        <p class="game-tittle"><%= Html.esc(juego.getTitulo()) %>
                            <% if (juego.isProximamente()) { %><span class="badge-soon">Proximamente</span>
                            <% } else if (juego.getStock() <= 0) { %><span class="badge-soon">Agotado</span><% } %>
                        </p>
                        <% if (!juego.isProximamente()) { %>
                        <p class="game-tittle">
                            <% if (juego.getDescuento() > 0) { %>
                                <span style="background:#e53935;color:#fff;border-radius:4px;padding:0 6px">Oferta -<%= juego.getDescuento() %>%</span>
                                <del><%= Moneda.cop(juego.getPrecioNormal()) %></del>
                            <% } %>
                            <%= Moneda.cop(juego.getPrecio()) %>
                        </p>
                        <% } %>
                    </a>
                </div>
                <% } %>
            </div>
        </div>
        <% } %>
    </main>
    <footer>
        <div class="conteiner-fluid">
            <div class="row aling-items-start text-start gx-4">
                <div class="col-12 col-md-12">
                    <p class="mb-1 fw-bold" style="font-size: .9rem;">Contactanos:</p>
                    <p class="mb-0" style="font-size:.85rem;">(1011) 1098 7656 0814</p>
                    <p class="mb-0" style="font-size:.85rem;">GamejodCommunity@gmail.com</p>
                </div>
                <div class="col-12 col-md-4 text-center">
                    <p class="mas-info-toggle" data-bs-toggle="collapse" data-bs-target="#masInfo">Mas informacion <i class="bi bi-chevron-up"></i></p>
                </div>
                <div class="collapse-show" id="masInfo">
                    <a href="#" class="footer-link d-block mb-1">Terminos y condiciones</a>
                </div>
                <div class="footer-brand mb-3">
                    <p>Gamejod</p>
                    <p style="font-size: .7rem;">Juego seguro, compra facil</p>
                </div>
            </div>
        </div>
    </footer>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

    <script src="buscador.js" defer></script>
</body>
</html>