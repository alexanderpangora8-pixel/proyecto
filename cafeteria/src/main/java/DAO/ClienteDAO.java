package DAO;

import Model.model;
import Model.modelDireccion;
import conexiones.Conexion;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class ClienteDAO {

    public model loginCliente(String correo, String telefono) {
        Conexion conClass = new Conexion();
        Connection conexion = conClass.getConexion();
        PreparedStatement ps = null;
        ResultSet rs = null;
        model cliente = null;

        String sql = "SELECT * FROM clientes WHERE correo = ? AND telefono = ?";

        try {
            ps = conexion.prepareStatement(sql);
            ps.setString(1, correo);
            ps.setString(2, telefono);
            rs = ps.executeQuery();

            if (rs.next()) {
                cliente = new model();
                cliente.setIdcliente(rs.getInt("id_cliente"));
                cliente.setNombre(rs.getString("nombre"));
                cliente.setTelefono(rs.getString("telefono"));
                cliente.setCorreo(rs.getString("correo"));
                cliente.setPuntosFidelidad(rs.getInt("puntos_fidelidad"));
                cliente.setRol(rs.getString("rol")); // <-- Se mapea el rol desde la BD
            }
        } catch (SQLException e) {
            System.out.println("Error en loginCliente: " + e.getMessage());
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                conClass.CerrarConecxion();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return cliente;
    }

    public boolean registrarClienteConDireccion(model cliente, modelDireccion direccion) {
        Conexion conClass = new Conexion();
        Connection conexion = conClass.getConexion();
        PreparedStatement psCliente = null;
        PreparedStatement psDireccion = null;
        ResultSet rs = null;
        boolean exito = false;

        // Se agrega el campo 'rol' al INSERT del cliente (por defecto 'CLIENTE' si viene nulo)
        String sqlCliente = "INSERT INTO clientes (nombre, telefono, correo, puntos_fidelidad, rol) VALUES (?, ?, ?, ?, ?)";
        String sqlDireccion = "INSERT INTO direcciones_cliente (id_cliente, calle_principal, calle_secundaria, numero_casa_dpto, referencia, es_principal, id_zona) VALUES (?, ?, ?, ?, ?, ?, ?)";

        if (conexion == null) return false;

        try {
            conexion.setAutoCommit(false);

            psCliente = conexion.prepareStatement(sqlCliente, Statement.RETURN_GENERATED_KEYS);
            psCliente.setString(1, cliente.getNombre());
            psCliente.setString(2, cliente.getTelefono());
            psCliente.setString(3, cliente.getCorreo());
            psCliente.setInt(4, cliente.getPuntosFidelidad());
            
            // Asigna el rol recibido o 'CLIENTE' por defecto
            String rolInsert = (cliente.getRol() != null && !cliente.getRol().isEmpty()) ? cliente.getRol() : "CLIENTE";
            psCliente.setString(5, rolInsert);

            if (psCliente.executeUpdate() > 0) {
                rs = psCliente.getGeneratedKeys();
                if (rs.next()) {
                    int idGenerado = rs.getInt(1);

                    psDireccion = conexion.prepareStatement(sqlDireccion);
                    psDireccion.setInt(1, idGenerado);
                    psDireccion.setString(2, direccion.getCallePrincipal());
                    psDireccion.setString(3, direccion.getCalleSecundaria());
                    psDireccion.setString(4, direccion.getNumeroCasaDpto());
                    psDireccion.setString(5, direccion.getReferencia());
                    psDireccion.setBoolean(6, direccion.isEsPrincipal());
                    psDireccion.setInt(7, direccion.getIdzona());

                    psDireccion.executeUpdate();

                    conexion.commit();
                    exito = true;
                }
            } else {
                conexion.rollback();
            }

        } catch (SQLException e) {
            try { if (conexion != null) conexion.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (psCliente != null) psCliente.close();
                if (psDireccion != null) psDireccion.close();
                conClass.CerrarConecxion();
            } catch (SQLException e) { e.printStackTrace(); }
        }

        return exito;
    }
}