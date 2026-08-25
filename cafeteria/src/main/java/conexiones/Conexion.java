
package conexiones;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class Conexion {
    String url="jdbc:mysql://localhost:3306/cafeteria";
    String usuario="root";
    String password="";
    private Connection conexion;
    //metodos 
    public Connection getConexion(){
        try{
            //cargar el controlador JDBC
            Class.forName("com.mysql.cj.jdbc.Driver");
            //establecer coneccion 
            conexion=DriverManager.getConnection(url, usuario, password);
            System.out.println("Conecion Exitosa");
        }catch(ClassNotFoundException e){
            System.out.println("Error: No se pudo encontrara el Dribve JDBC");
            e.printStackTrace();
        }catch(SQLException e){
            System.out.println("Error al conectar con la base de datos");
            e.printStackTrace();
        }
        return conexion;
    }
//Metodo para cerrar la conexion
    public void CerrarConecxion(){
        try{
            if(conexion !=null && !conexion.isClosed()){
                conexion.close();
                System.out.println("Conexion cerrada");
            }
        }catch(SQLException e){
            e.printStackTrace();
        }
    }
}
