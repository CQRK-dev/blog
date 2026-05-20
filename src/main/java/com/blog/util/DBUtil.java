package com.blog.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * 数据库工具类。
 * 说白了就是把 MySQL 连接的脏活累活包起来，其他 DAO 类只管调 getConnection()
 * 拿到连接，用完再调 close() 还回去就行了，不用每次都自己写驱动加载和连接字符串。
 *
 * 启动时会在静态代码块里加载 JDBC 驱动，并做一次连接测试——如果连不上，直接打印
 * 错误提示，方便排查"是不是 MySQL 没启动"这类问题。
 */
public class DBUtil {

    /** MySQL 8.x 的 JDBC 驱动类名 */
    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";

    /** 数据库连接地址（本机 3306 端口，库名 blog_db） */
    private static final String URL =
            "jdbc:mysql://localhost:3306/blog_db"
            + "?useSSL=false"
            + "&serverTimezone=UTC"
            + "&allowPublicKeyRetrieval=true"
            + "&characterEncoding=utf8";

    /** 数据库用户名 */
    private static final String DB_USER = "root";

    /** 数据库密码 */
    private static final String DB_PASSWORD = "123456";

    /** 标记驱动是否加载成功 */
    private static boolean driverLoaded = false;

    /*
     * 静态代码块：类加载时执行一次。
     * 1) 加载 MySQL 驱动
     * 2) 做一次连接测试，确保数据库是可用的
     */
    static {
        try {
            Class.forName(DRIVER);
            driverLoaded = true;
            System.out.println("[DBUtil] MySQL驱动加载成功");

            // 启动时验证数据库连接
            try {
                Connection testConn = DriverManager.getConnection(URL, DB_USER, DB_PASSWORD);
                System.out.println("[DBUtil] 启动数据库连接测试成功! blog_db可正常访问");
                testConn.close();
            } catch (SQLException e) {
                System.err.println("[DBUtil] *** 启动数据库连接测试失败! ***");
                System.err.println("[DBUtil] 请确认: 1) MySQL服务已启动  2) blog_db数据库已创建  3) root/123456 正确");
                System.err.println("[DBUtil] 错误详情: " + e.getMessage());
            }
        } catch (ClassNotFoundException e) {
            driverLoaded = false;
            System.err.println("[DBUtil] MySQL驱动加载失败! mysql-connector-j 未在classpath中");
            e.printStackTrace();
        }
    }

    /**
     * 从连接池……呃不，直接创建一个新的数据库连接。
     * 每次调用都会新建一个连接，用完记得 close()。
     *
     * @return 一个可用的数据库连接
     * @throws SQLException 驱动没加载或数据库连不上时抛异常
     */
    public static Connection getConnection() throws SQLException {
        if (!driverLoaded) {
            throw new SQLException("MySQL驱动未加载，无法获取数据库连接");
        }
        try {
            Connection conn = DriverManager.getConnection(URL, DB_USER, DB_PASSWORD);
            System.out.println("[DBUtil] 数据库连接成功: " + URL);
            return conn;
        } catch (SQLException e) {
            System.err.println("[DBUtil] 数据库连接失败! URL=" + URL + " user=" + DB_USER);
            System.err.println("[DBUtil] 请确认: 1)MySQL已启动 2)blog_db数据库已创建 3)用户名密码正确");
            throw e;
        }
    }

    /**
     * 关闭数据库资源三件套：ResultSet、PreparedStatement、Connection。
     * 每个都单独 try-catch，免得其中一个关闭失败影响其他的关闭。
     */
    public static void close(Connection conn, PreparedStatement pstmt, ResultSet rs) {
        if (rs != null) {
            try {
                rs.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        if (pstmt != null) {
            try {
                pstmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    /**
     * 关闭 Connection 和 PreparedStatement（没有 ResultSet 时用这个）。
     */
    public static void close(Connection conn, PreparedStatement pstmt) {
        close(conn, pstmt, null);
    }

    /**
     * 只关闭 Connection（没有 PreparedStatement 和 ResultSet 时用这个）。
     */
    public static void close(Connection conn) {
        close(conn, null, null);
    }
}
