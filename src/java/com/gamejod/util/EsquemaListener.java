/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.gamejod.util;

import com.gamejod.config.ConexionDB;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 *
 * @author maico
 */
@WebListener
public class EsquemaListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent e) {
        try (Connection c = ConexionDB.getConnection()) {
            if (c == null) {
                return;
            }
            crear(c, "usuario", "rol", "VARCHAR(10) NOT NULL DEFAULT 'cliente'");
            crear(c, "juego_catalogo", "descuento", "INT NOT NULL DEFAULT 0");
        } catch (SQLException ex) {
            System.out.println("No se pudo preparar la base de datos: " + ex.getMessage());
        }
    }

    private void crear(Connection c, String tabla, String columna, String tipo) throws SQLException {
        try (ResultSet rs = c.getMetaData().getColumns(c.getCatalog(), null, tabla, columna)) {
            if (rs.next()) {
                return;
            }
        }
        try (Statement s = c.createStatement()) {
            s.executeUpdate("ALTER TABLE " + tabla + " ADD " + columna + " " + tipo);
        }
    }
}
