package utilidades;

import conexiones.Conexion;

public class TesConexion {
    public static void main(String[] args) {
        Conexion com=new Conexion();
        if(com.getConexion() !=null){
            System.out.println("La conexion funciona correctamente");
        }else{
            System.out.println("No es pocible conectar con la base de datos");
        }
        
    }
}
