package Model;

import java.sql.Timestamp;

public class modelPedido {
    private int idPedido;
    private int idCliente;
    private int idDireccion;
    private Integer idRepartidor;
    private String codigoTicket;
    private double costoProductos;
    private double costoEnvio;
    private double montoTotal;
    private String metodoPagoEntrega;
    private String estadoPedido;
    private Timestamp fechaHora;
    private Integer idCupon;

    // Constructores
    public modelPedido() {}

    // Getters y Setters
    public int getIdPedido() { return idPedido; }
    public void setIdPedido(int idPedido) { this.idPedido = idPedido; }

    public int getIdCliente() { return idCliente; }
    public void setIdCliente(int idCliente) { this.idCliente = idCliente; }

    public int getIdDireccion() { return idDireccion; }
    public void setIdDireccion(int idDireccion) { this.idDireccion = idDireccion; }

    public Integer getIdRepartidor() { return idRepartidor; }
    public void setIdRepartidor(Integer idRepartidor) { this.idRepartidor = idRepartidor; }

    public String getCodigoTicket() { return codigoTicket; }
    public void setCodigoTicket(String codigoTicket) { this.codigoTicket = codigoTicket; }

    public double getCostoProductos() { return costoProductos; }
    public void setCostoProductos(double costoProductos) { this.costoProductos = costoProductos; }

    public double getCostoEnvio() { return costoEnvio; }
    public void setCostoEnvio(double costoEnvio) { this.costoEnvio = costoEnvio; }

    public double getMontoTotal() { return montoTotal; }
    public void setMontoTotal(double montoTotal) { this.montoTotal = montoTotal; }

    public String getMetodoPagoEntrega() { return metodoPagoEntrega; }
    public void setMetodoPagoEntrega(String metodoPagoEntrega) { this.metodoPagoEntrega = metodoPagoEntrega; }

    public String getEstadoPedido() { return estadoPedido; }
    public void setEstadoPedido(String estadoPedido) { this.estadoPedido = estadoPedido; }

    public Timestamp getFechaHora() { return fechaHora; }
    public void setFechaHora(Timestamp fechaHora) { this.fechaHora = fechaHora; }

    public Integer getIdCupon() { return idCupon; }
    public void setIdCupon(Integer idCupon) { this.idCupon = idCupon; }
}