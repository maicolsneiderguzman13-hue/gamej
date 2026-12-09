/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.gamejod.dao;

import com.gamejod.config.ConexionDB;
import com.gamejod.modelo.ItemCarrito;
import com.gamejod.modelo.Pedido;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 *
 * @author maico
 */
public class PedidoDAO {

    private Connection conectar() throws SQLException {
        Connection c = ConexionDB.getConnection();
        if (c == null) {
            throw new SQLException("Sin conexión con la base de datos");
        }
        return c;
    }

    /**
     * Convierte el carrito del usuario en un pedido. Todo ocurre en UNA transaccion:
     * o se hace todo (pedido, lineas, stock descontado, carrito vacio) o no se hace nada.
     * Devuelve el id del pedido.
     */
    public int crearDesdeCarrito(int usuarioId) throws SQLException, CompraException {
        try (Connection c = conectar()) {
            c.setAutoCommit(false);
            try {
                List<ItemCarrito> items = leerCarritoBloqueando(c, usuarioId);
                if (items.isEmpty()) {
                    throw new CompraException("Tu carrito está vacío.");
                }

                long total = 0;
                for (ItemCarrito it : items) {
                    total += it.getTotal();
                }

                int pedidoId = insertarPedido(c, usuarioId, total);
                insertarLineas(c, pedidoId, items);
                descontarStock(c, items);
                vaciarCarrito(c, usuarioId);

                c.commit();
                return pedidoId;
            } catch (SQLException | CompraException | RuntimeException e) {
                c.rollback();
                throw e;
            }
        }
    }

    /** Lee el carrito y bloquea las filas de los juegos para que nadie mas compre el mismo stock a la vez. */
    private List<ItemCarrito> leerCarritoBloqueando(Connection c, int usuarioId)
            throws SQLException, CompraException {
        String sql = "SELECT j.id, j.titulo, j.imagen, j.precio, j.stock, j.proximamente, j.activo, ci.cantidad "
                + "FROM carrito_item ci JOIN juego_catalogo j ON j.id = ci.juego_id "
                + "WHERE ci.usuario_id = ? ORDER BY j.id FOR UPDATE";
        List<ItemCarrito> items = new ArrayList<>();
        try (PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, usuarioId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String titulo = rs.getString("titulo");
                    int cantidad = rs.getInt("cantidad");
                    int stock = rs.getInt("stock");
                    if (!rs.getBoolean("activo")) {
                        throw new CompraException(titulo + " ya no está disponible. Quítalo del carrito.");
                    }
                    if (rs.getBoolean("proximamente")) {
                        throw new CompraException(titulo + " todavía no está disponible para comprar.");
                    }
                    if (stock <= 0) {
                        throw new CompraException(titulo + " se agotó. Quítalo del carrito.");
                    }
                    if (cantidad > stock) {
                        throw new CompraException("Solo quedan " + stock + " unidades de " + titulo + ".");
                    }
                    ItemCarrito it = new ItemCarrito();
                    it.setJuegoId(rs.getInt("id"));
                    it.setTitulo(titulo);
                    it.setImagen(rs.getString("imagen"));
                    it.setPrecioUnitario(rs.getInt("precio"));
                    it.setStock(stock);
                    it.setCantidad(cantidad);
                    items.add(it);
                }
            }
        }
        return items;
    }

    private int insertarPedido(Connection c, int usuarioId, long total) throws SQLException {
        try (PreparedStatement ps = c.prepareStatement(
                "INSERT INTO pedido (usuario_id, total) VALUES (?, ?)", Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, usuarioId);
            ps.setLong(2, total);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (!keys.next()) {
                    throw new SQLException("No se obtuvo el id del pedido");
                }
                return keys.getInt(1);
            }
        }
    }

    private void insertarLineas(Connection c, int pedidoId, List<ItemCarrito> items) throws SQLException {
        try (PreparedStatement ps = c.prepareStatement(
                "INSERT INTO pedido_item (pedido_id, juego_id, titulo, imagen, precio_unitario, cantidad) "
                + "VALUES (?, ?, ?, ?, ?, ?)")) {
            for (ItemCarrito it : items) {
                ps.setInt(1, pedidoId);
                ps.setInt(2, it.getJuegoId());
                ps.setString(3, it.getTitulo());
                ps.setString(4, it.getImagen());
                ps.setInt(5, it.getPrecioUnitario());
                ps.setInt(6, it.getCantidad());
                ps.addBatch();
            }
            ps.executeBatch();
        }
    }

    private void descontarStock(Connection c, List<ItemCarrito> items) throws SQLException {
        try (PreparedStatement ps = c.prepareStatement(
                "UPDATE juego_catalogo SET stock = stock - ? WHERE id = ? AND stock >= ?")) {
            for (ItemCarrito it : items) {
                ps.setInt(1, it.getCantidad());
                ps.setInt(2, it.getJuegoId());
                ps.setInt(3, it.getCantidad());
                if (ps.executeUpdate() != 1) {
                    throw new SQLException("No se pudo descontar el stock de " + it.getTitulo());
                }
            }
        }
    }

    private void vaciarCarrito(Connection c, int usuarioId) throws SQLException {
        try (PreparedStatement ps = c.prepareStatement("DELETE FROM carrito_item WHERE usuario_id = ?")) {
            ps.setInt(1, usuarioId);
            ps.executeUpdate();
        }
    }

    /** Un pedido con sus lineas, solo si pertenece a ese usuario. null si no existe o es de otro. */
    public Pedido obtener(int pedidoId, int usuarioId) throws SQLException {
        try (Connection c = conectar()) {
            Pedido p = null;
            try (PreparedStatement ps = c.prepareStatement(
                    "SELECT id, fecha, total, estado FROM pedido WHERE id = ? AND usuario_id = ?")) {
                ps.setInt(1, pedidoId);
                ps.setInt(2, usuarioId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        p = mapear(rs);
                    }
                }
            }
            if (p == null) {
                return null;
            }
            try (PreparedStatement ps = c.prepareStatement(
                    "SELECT juego_id, titulo, imagen, precio_unitario, cantidad "
                    + "FROM pedido_item WHERE pedido_id = ? ORDER BY id")) {
                ps.setInt(1, pedidoId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        ItemCarrito it = new ItemCarrito();
                        it.setJuegoId(rs.getInt("juego_id"));
                        it.setTitulo(rs.getString("titulo"));
                        it.setImagen(rs.getString("imagen"));
                        it.setPrecioUnitario(rs.getInt("precio_unitario"));
                        it.setCantidad(rs.getInt("cantidad"));
                        p.getItems().add(it);
                    }
                }
            }
            return p;
        }
    }

    /** Historial del usuario, el mas reciente primero (sin lineas). */
    public List<Pedido> listar(int usuarioId) throws SQLException {
        List<Pedido> lista = new ArrayList<>();
        try (Connection c = conectar(); PreparedStatement ps = c.prepareStatement(
                "SELECT id, fecha, total, estado FROM pedido WHERE usuario_id = ? ORDER BY id DESC")) {
            ps.setInt(1, usuarioId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        }
        return lista;
    }

    private Pedido mapear(ResultSet rs) throws SQLException {
        Pedido p = new Pedido();
        p.setId(rs.getInt("id"));
        p.setFecha(String.valueOf(rs.getTimestamp("fecha")).replaceAll("\\.\\d+$", ""));
        p.setTotal(rs.getLong("total"));
        p.setEstado(rs.getString("estado"));
        return p;
    }
}

