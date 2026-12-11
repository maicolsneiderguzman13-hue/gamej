/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/UnitTests/JUnit5TestClass.java to edit this template
 */

import com.gamejod.modelo.Juegocatalogo;
import com.gamejod.servicios.UsuarioServicios;
import com.gamejod.util.Html;
import com.gamejod.util.Moneda;
import com.gamejod.util.PasswUtil;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

/**
 *
 * @author maico
 */
public class LoginTest {

    @Test
    public void laContrasenaSeGuardaCifrada() {
        String guardada = PasswUtil.hash("Clave123");
        assertNotEquals("Clave123", guardada);
        assertTrue(PasswUtil.estaCifrada(guardada));
    }

    @Test
    public void aceptaLaContrasenaCorrecta() {
        String guardada = PasswUtil.hash("Clave123");
        assertTrue(PasswUtil.verificar("Clave123", guardada));
    }

    @Test
    public void rechazaLaContrasenaIncorrecta() {
        String guardada = PasswUtil.hash("Clave123");
        assertFalse(PasswUtil.verificar("otraClave", guardada));
    }

    @Test
    public void noPermiteEntrarConCamposVacios() {
        UsuarioServicios servicios = new UsuarioServicios();
        assertEquals("Error en la autenticacion", servicios.autenticar("", ""));
    }

    @Test
    public void muestraElPrecioEnPesos() {
        assertEquals("$101.000 COL", Moneda.cop(101000));
    }

    @Test
    public void bloqueaCodigoHtml() {
        assertEquals("&lt;script&gt;", Html.esc("<script>"));
    }

    @Test
    public void laOfertaReduceElPrecio() {
        Juegocatalogo j = new Juegocatalogo();
        j.aplicarPrecio(100000, 25);
        assertEquals(75000, j.getPrecio());
        assertEquals(100000, j.getPrecioNormal());
        assertEquals(25, j.getDescuento());
    }

    @Test
    public void sinOfertaElPrecioNoCambia() {
        Juegocatalogo j = new Juegocatalogo();
        j.aplicarPrecio(90000, 0);
        assertEquals(90000, j.getPrecio());
    }
}