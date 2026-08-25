package Model;

public class model {
    private int Idcliente;
    private String Nombre;
    private String Telefono;
    private String Correo;
    private int PuntosFidelidad;
    private String Rol; // Campo para el control de acceso

    public int getIdcliente() {
        return Idcliente;
    }

    public void setIdcliente(int Idcliente) {
        this.Idcliente = Idcliente;
    }

    public String getNombre() {
        return Nombre;
    }

    public void setNombre(String Nombre) {
        this.Nombre = Nombre;
    }

    public String getTelefono() {
        return Telefono;
    }

    public void setTelefono(String Telefono) {
        this.Telefono = Telefono;
    }

    public String getCorreo() {
        return Correo;
    }

    public void setCorreo(String Correo) {
        this.Correo = Correo;
    }

    public int getPuntosFidelidad() {
        return PuntosFidelidad;
    }

    public void setPuntosFidelidad(int PuntosFidelidad) {
        this.PuntosFidelidad = PuntosFidelidad;
    }

    // Métodos para el nuevo campo Rol
    public String getRol() {
        return Rol;
    }

    public void setRol(String Rol) {
        this.Rol = Rol;
    }
}
