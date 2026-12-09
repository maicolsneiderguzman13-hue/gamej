/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.gamejod.controller;

import com.gamejod.dao.CarritoDAO;
import com.gamejod.dao.CompraException;
import com.gamejod.dao.PedidoDAO;
import com.gamejod.modelo.Pedido;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.sql.SQLException;

/**
 * POST /PedidoController- finaliza la compra con lo que hay en el carrito
 * GET  /PedidoController?id=N- confirmacion / detalle de un pedido propio
 * GET  /PedidoController- historial de pedidos del usuario
 */
@WebServlet(name = "PedidoController", urlPatterns = {"/PedidoController"})
public class PedidoController extends HttpServlet {

    private final PedidoDAO pedidos = new PedidoDAO();
    private final CarritoDAO carrito = new CarritoDAO();

    private String usuarioEnSesion(HttpServletRequest request) {
        HttpSession s = request.getSession(false);
        Object u = (s == null) ? null : s.getAttribute("usuario");
        return u == null ? null : u.toString();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String usuario = usuarioEnSesion(request);
        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        try {
            Integer usuarioId = carrito.idUsuario(usuario);
            if (usuarioId == null) {
                response.sendRedirect("login.jsp");
                return;
            }
            int pedidoId = pedidos.crearDesdeCarrito(usuarioId);
            response.sendRedirect("PedidoController?id=" + pedidoId);
        } catch (CompraException e) {
            response.sendRedirect("CarritoController?aviso=" + URLEncoder.encode(e.getMessage(), "UTF-8"));
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect("CarritoController?aviso="
                    + URLEncoder.encode("No se pudo completar la compra. No se te cobró nada; intenta de nuevo.", "UTF-8"));
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String usuario = usuarioEnSesion(request);
        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        try {
            Integer usuarioId = carrito.idUsuario(usuario);
            if (usuarioId == null) {
                response.sendRedirect("login.jsp");
                return;
            }
            String idTexto = request.getParameter("id");
            if (idTexto != null) {
                int id;
                try {
                    id = Integer.parseInt(idTexto);
                } catch (NumberFormatException e) {
                    response.sendRedirect("PedidoController");
                    return;
                }
                Pedido p = pedidos.obtener(id, usuarioId);
                if (p == null) {
                    response.sendRedirect("PedidoController");
                    return;
                }
                request.setAttribute("pedido", p);
            } else {
                request.setAttribute("historial", pedidos.listar(usuarioId));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("errorBD", "No se pudieron cargar tus pedidos. Intenta de nuevo en un momento.");
        }
        request.getRequestDispatcher("pedido.jsp").forward(request, response);
    }
}