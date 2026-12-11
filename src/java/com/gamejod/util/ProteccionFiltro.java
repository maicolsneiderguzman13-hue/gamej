/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.gamejod.util;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URI;

/**
 *
 * @author maico
 */
@WebFilter("/*")
public class ProteccionFiltro implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        if ("POST".equals(request.getMethod()) && !mismoSitio(request)) {
            ((HttpServletResponse) res).sendError(403, "Formulario de origen no permitido");
            return;
        }
        chain.doFilter(req, res);
    }

    private boolean mismoSitio(HttpServletRequest request) {
        String origen = request.getHeader("Origin");
        if (origen == null) {
            origen = request.getHeader("Referer");
        }
        if (origen == null) {
            return false;
        }
        try {
            String sitio = URI.create(origen).getAuthority();
            return sitio != null && sitio.equalsIgnoreCase(request.getHeader("Host"));
        } catch (IllegalArgumentException e) {
            return false;
        }
    }
}
