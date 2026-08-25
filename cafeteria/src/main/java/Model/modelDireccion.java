
package Model;

public class modelDireccion {
    private int IdDireccion;
    private int Idcliente;
    private String CallePrincipal;
    private String CalleSecundaria;
    private String NumeroCasaDpto;
    private String Referencia;
    private boolean esPrincipal;
    private int Idzona;

    public int getIdDireccion() {
        return IdDireccion;
    }

    public void setIdDireccion(int IdDireccion) {
        this.IdDireccion = IdDireccion;
    }

    public int getIdcliente() {
        return Idcliente;
    }

    public void setIdcliente(int Idcliente) {
        this.Idcliente = Idcliente;
    }

    public String getCallePrincipal() {
        return CallePrincipal;
    }

    public void setCallePrincipal(String CallePrincipal) {
        this.CallePrincipal = CallePrincipal;
    }

    public String getCalleSecundaria() {
        return CalleSecundaria;
    }

    public void setCalleSecundaria(String CalleSecundaria) {
        this.CalleSecundaria = CalleSecundaria;
    }

    public String getNumeroCasaDpto() {
        return NumeroCasaDpto;
    }

    public void setNumeroCasaDpto(String NumeroCasaDpto) {
        this.NumeroCasaDpto = NumeroCasaDpto;
    }

    public String getReferencia() {
        return Referencia;
    }

    public void setReferencia(String Referencia) {
        this.Referencia = Referencia;
    }

    public boolean isEsPrincipal() {
        return esPrincipal;
    }

    public void setEsPrincipal(boolean esPrincipal) {
        this.esPrincipal = esPrincipal;
    }

    public int getIdzona() {
        return Idzona;
    }

    public void setIdzona(int Idzona) {
        this.Idzona = Idzona;
    }
}
