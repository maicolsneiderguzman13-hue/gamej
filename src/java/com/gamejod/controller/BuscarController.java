/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.gamejod.controller;

import com.gamejod.dao.JuegoDAO;
import com.gamejod.modelo.Juegocatalogo;
import com.gamejod.util.JsonUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.List;

/**
 * Sugerencias de la barra de busqueda.
 * GET /BuscarController?q=texto  ->  [{"id":1,"titulo":"Cuphead","imagen":"img/cuphead.jpg"}, ...]
 */
@WebServlet(name = "BuscarController", urlPatterns = {"/BuscarController"})
public class BuscarController extends HttpServlet {

    private static final int MAX_SUGERENCIAS = 6;
    private static final int MAX_LARGO_TEXTO = 60;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");

        String q = request.getParameter("q");
        q = (q == null) ? "" : q.trim();
        if (q.length() > MAX_LARGO_TEXTO) {
            q = q.substring(0, MAX_LARGO_TEXTO);
        }

        PrintWriter out = response.getWriter();
        if (q.isEmpty()) {
            out.print("[]");
            return;
        }

        try {
            List<Juegocatalogo> juegos = new JuegoDAO().sugerir(q, MAX_SUGERENCIAS);
            StringBuilder sb = new StringBuilder("[");
            for (int i = 0; i < juegos.size(); i++) {
                Juegocatalogo j = juegos.get(i);
                if (i > 0) {
                    sb.append(',');
                }
                sb.append("{\"id\":").append(j.getId())
                        .append(",\"titulo\":").append(JsonUtil.texto(j.getTitulo()))
                        .append(",\"imagen\":").append(JsonUtil.texto(j.getImagen()))
                        .append('}');
            }
            out.print(sb.append(']'));
        } catch (SQLException e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("[]");
        }
    }
}

