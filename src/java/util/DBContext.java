package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Cung cấp kết nối tới cơ sở dữ liệu SQL Server.
 */
public class DBContext {

    private static final String URL = "jdbc:sqlserver://localhost:1433;"
            + "databaseName=MovieDB;encrypt=true;trustServerCertificate=true";
    private static final String USER = "sa";
    private static final String PASSWORD = "123";

    /**
     * Tạo một kết nối mới tới cơ sở dữ liệu.
     *
     * @return đối tượng Connection
     * @throws SQLException nếu không kết nối được
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public static Connection getConnection()
            throws SQLException, ClassNotFoundException {
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}