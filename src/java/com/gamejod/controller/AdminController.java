/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.gamejod.controller;

import com.gamejod.dao.AdminDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.sql.SQLException;
import java.util.UUID;
/**
 *
 * @author maico
 */
@WebServlet(name = "AdminController", urlPatterns = {"/AdminController"})
@MultipartConfig(maxFileSize = 3 * 1024 * 1024, maxRequestSize = 4 * 1024 * 1024)
public class AdminController extends HttpServlet {

    private static final String DUENO = "maicol18";

    private final AdminDAO dao = new AdminDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!permitido(request, response)) {
            return;
        }
        HttpSession s = request.getSession();
        if (s.getAttribute("token") == null) {
            s.setAttribute("token", UUID.randomUUID().toString());
        }
        String vista = request.getParameter("vista");
        if (vista == null) {
            vista = "lista";
        }
        String q = request.getParameter("q");
        if ("admins".equals(vista) && !DUENO.equalsIgnoreCase(String.valueOf(s.getAttribute("usuario")))) {
            vista = "lista";
        }
        try {
            if ("admins".equals(vista)) {
                request.setAttribute("usuarios", dao.usuarios(q));
            }
            boolean filtrar = "lista".equals(vista) || "ocultar".equals(vista);
            request.setAttribute("juegos", dao.juegos(filtrar ? q : null));
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        request.setAttribute("vista", vista);
        request.getRequestDispatcher("admin.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        if (!permitido(request, response)) {
            return;
        }
        try {
            request.getParts();
        } catch (IllegalStateException e) {
            response.sendRedirect("AdminController?aviso=foto");
            return;
        } catch (ServletException e) {
        }
        Object token = request.getSession().getAttribute("token");
        if (token == null || !token.equals(request.getParameter("token"))) {
            response.sendError(403);
            return;
        }

        String accion = texto(request, "accion");
        String vista = "lista";
        String aviso = "ok";
        try {
            switch (accion) {
                case "editar": {
                    int id = numero(request, "id");
                    String titulo = texto(request, "titulo");
                    int precio = numero(request, "precio");
                    int stock = numero(request, "stock");
                    if (titulo.isEmpty() || titulo.length() > 100 || precio <= 0 || stock < 0) {
                        aviso = "datos";
                    } else {
                        dao.editar(id, titulo, precio, stock, guardarImagen(request));
                    }
                    break;
                }
                case "agregar": {
                    vista = "agregar";
                    String titulo = texto(request, "titulo");
                    String categoria = texto(request, "categoria");
                    String plataforma = texto(request, "plataforma");
                    int precio = numero(request, "precio");
                    int stock = numero(request, "stock");
                    if (titulo.isEmpty() || titulo.length() > 100 || categoria.isEmpty() || plataforma.isEmpty()
                            || precio <= 0 || stock < 0) {
                        aviso = "datos";
                    } else {
                        String imagen = guardarImagen(request);
                        if (imagen == null) {
                            aviso = "foto";
                        } else {
                            dao.agregar(titulo, categoria, plataforma, precio, stock, imagen);
                            vista = "lista";
                        }
                    }
                    break;
                }
                case "oferta": {
                    vista = "ofertas";
                    int descuento = numero(request, "descuento");
                    if (descuento < 0 || descuento > 90) {
                        aviso = "datos";
                    } else {
                        dao.oferta(numero(request, "id"), descuento);
                    }
                    break;
                }
                case "ocultar":
                case "mostrar":
                    vista = "ocultar";
                    dao.visible(numero(request, "id"), "mostrar".equals(accion));
                    break;
                case "daradmin":
                case "quitaradmin": {
                    vista = "admins";
                    String otro = texto(request, "usuario");
                    String yo = String.valueOf(request.getSession().getAttribute("usuario"));
                    if (!DUENO.equalsIgnoreCase(yo) || DUENO.equalsIgnoreCase(otro)) {
                        aviso = "permiso";
                    } else {
                        dao.rol(otro, "daradmin".equals(accion) ? "admin" : "cliente");
                    }
                    break;
                }
                default:
                    aviso = "datos";
            }
        } catch (NumberFormatException e) {
            aviso = "datos";
        } catch (ImagenNoValida e) {
            aviso = "foto";
        } catch (SQLException e) {
            e.printStackTrace();
            aviso = "bd";
        }
        response.sendRedirect("AdminController?vista=" + vista + "&aviso=" + aviso);
    }

    private static class ImagenNoValida extends IOException {
    }

    private static String texto(HttpServletRequest r, String nombre) {
        String v = r.getParameter(nombre);
        return v == null ? "" : v.trim();
    }

    private static int numero(HttpServletRequest r, String nombre) {
        return Integer.parseInt(texto(r, nombre));
    }

    private boolean permitido(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession s = request.getSession(false);
        Object usuario = (s == null) ? null : s.getAttribute("usuario");
        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return false;
        }
        try {
            if (dao.esAdmin(usuario.toString())) {
                return true;
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        response.sendError(403);
        return false;
    }

    private String guardarImagen(HttpServletRequest request) throws ServletException, IOException {
        Part foto = request.getPart("foto");
        if (foto == null || foto.getSize() == 0) {
            return null;
        }
        String extension;
        try (InputStream in = foto.getInputStream()) {
            int a = in.read(), b = in.read();
            if (a == 0xFF && b == 0xD8) {
                extension = ".jpg";
            } else if (a == 0x89 && b == 'P') {
                extension = ".png";
            } else {
                throw new ImagenNoValida();
            }
        }
        String ruta = "img/juego_" + System.currentTimeMillis() + extension;
        File publicada = new File(getServletContext().getRealPath("/"));
        File destino = new File(publicada, ruta);
        try (InputStream in = foto.getInputStream()) {
            Files.copy(in, destino.toPath());
        }
        File build = publicada.getParentFile();
        if (build != null && "build".equals(build.getName())) {
            File original = new File(build.getParentFile(), "web/" + ruta);
            if (original.getParentFile().isDirectory()) {
                Files.copy(destino.toPath(), original.toPath());
            }
        }
        return ruta;
    }
}