/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.gamejod.dao;

import com.gamejod.config.ConexionDB;
import com.gamejod.modelo.Juegocatalogo;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 *
 * @author maico
 */
public class AdminDAO {

    private Connection conectar() throws SQLException {
        Connection c = ConexionDB.getConnection();
        if (c == null) {
            throw new SQLException("Sin conexión con la base de datos");
        }
        return c;
    }

    public boolean esAdmin(String usuario) throws SQLException {
        try (Connection c = conectar();
             PreparedStatement ps = c.prepareStatement("SELECT rol FROM usuario WHERE usuario = ?")) {
            ps.setString(1, usuario);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && "admin".equals(rs.getString(1));
            }
        }
    }

    public List<Juegocatalogo> juegos(String texto) throws SQLException {
        List<Juegocatalogo> lista = new ArrayList<>();
        String sql = "SELECT id, titulo, categoria, plataforma, precio, imagen, stock, descuento, activo "
                + "FROM juego_catalogo WHERE titulo LIKE ? ORDER BY titulo";
        try (Connection c = conectar(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, "%" + (texto == null ? "" : JuegoDAO.likeSeguro(texto.trim())) + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Juegocatalogo j = new Juegocatalogo();
                    j.setId(rs.getInt("id"));
                    j.setTitulo(rs.getString("titulo"));
                    j.setCategoria(rs.getString("categoria"));
                    j.setPlataforma(rs.getString("plataforma"));
                    j.setImagen(rs.getString("imagen"));
                    j.setStock(rs.getInt("stock"));
                    j.aplicarPrecio(rs.getInt("precio"), rs.getInt("descuento"));
                    j.setActivo(rs.getBoolean("activo"));
                    lista.add(j);
                }
            }
        }
        return lista;
    }

    public void editar(int id, String titulo, int precio, int stock, String imagen) throws SQLException {
        String sql = "UPDATE juego_catalogo SET titulo = ?, precio = ?, stock = ?, "
                + "imagen = COALESCE(?, imagen) WHERE id = ?";
        try (Connection c = conectar(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, titulo);
            ps.setInt(2, precio);
            ps.setInt(3, stock);
            ps.setString(4, imagen);
            ps.setInt(5, id);
            ps.executeUpdate();
        }
    }

    public void agregar(String titulo, String categoria, String plataforma, int precio, int stock, String imagen)
            throws SQLException {
        try (Connection c = conectar()) {
            int id = 1;
            try (PreparedStatement ps = c.prepareStatement("SELECT COALESCE(MAX(id), 0) + 1 FROM juego_catalogo");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    id = rs.getInt(1);
                }
            }
            String sql = "INSERT INTO juego_catalogo (id, titulo, categoria, plataforma, precio, imagen, stock, "
                    + "proximamente, activo) VALUES (?, ?, ?, ?, ?, ?, ?, 0, 1)";
            try (PreparedStatement ps = c.prepareStatement(sql)) {
                ps.setInt(1, id);
                ps.setString(2, titulo);
                ps.setString(3, categoria);
                ps.setString(4, plataforma);
                ps.setInt(5, precio);
                ps.setString(6, imagen);
                ps.setInt(7, stock);
                ps.executeUpdate();
            }
        }
    }

    public void oferta(int id, int descuento) throws SQLException {
        cambiar("UPDATE juego_catalogo SET descuento = ? WHERE id = ?", descuento, id);
    }

    public void visible(int id, boolean visible) throws SQLException {
        cambiar("UPDATE juego_catalogo SET activo = ? WHERE id = ?", visible ? 1 : 0, id);
    }

    private void cambiar(String sql, int valor, int id) throws SQLException {
        try (Connection c = conectar(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, valor);
            ps.setInt(2, id);
            ps.executeUpdate();
        }
    }

    public Map<String, String> usuarios(String texto) throws SQLException {
        Map<String, String> mapa = new LinkedHashMap<>();
        String sql = "SELECT usuario, rol FROM usuario WHERE usuario LIKE ? ORDER BY usuario";
        try (Connection c = conectar(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, "%" + (texto == null ? "" : JuegoDAO.likeSeguro(texto.trim())) + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    mapa.put(rs.getString(1), rs.getString(2));
                }
            }
        }
        return mapa;
    }

    public void rol(String usuario, String rol) throws SQLException {
        try (Connection c = conectar();
             PreparedStatement ps = c.prepareStatement("UPDATE usuario SET rol = ? WHERE usuario = ?")) {
            ps.setString(1, rol);
            ps.setString(2, usuario);
            ps.executeUpdate();
        }
    }
}
