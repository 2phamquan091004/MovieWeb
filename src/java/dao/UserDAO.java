package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import model.User;
import util.DBContext;

/**
 * Truy vấn dữ liệu tài khoản người dùng từ cơ sở dữ liệu.
 */
public class UserDAO {
    public User findProfileById(int userId) throws SQLException, ClassNotFoundException {
        try (Connection connection = DBContext.getConnection();
                PreparedStatement query = connection.prepareStatement(
                        "SELECT UserId, Username, FullName, Email, Role FROM Users WHERE UserId=?")) {
            query.setInt(1, userId);
            try (ResultSet rows = query.executeQuery()) {
                if (!rows.next()) {
                    return null;
                }
                User user = new User(rows.getInt("UserId"), rows.getString("Username"),
                        null, rows.getString("FullName"), rows.getString("Email"));
                user.setRole(rows.getString("Role"));
                return user;
            }
        }
    }
    public boolean updateProfile(int userId, String username, String fullName, String email)
            throws SQLException, ClassNotFoundException {
        try (Connection connection = DBContext.getConnection();
                PreparedStatement update = connection.prepareStatement(
                        "UPDATE Users SET Username=?, FullName=?, Email=? WHERE UserId=?")) {
            update.setString(1, username);
            update.setString(2, fullName);
            update.setString(3, email);
            update.setInt(4, userId);
            return update.executeUpdate() == 1;
        }
    }

    /**
     * Tìm tài khoản theo tên người dùng hoặc email.
     *
     * @param identifier tên người dùng hoặc email
     * @return tài khoản (có cả chuỗi băm mật khẩu), hoặc null nếu không có
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public User findByLoginIdentifier(String identifier)
            throws SQLException, ClassNotFoundException {
        String sql = "SELECT UserId, Username, PasswordHash, FullName, Email, Role "
                + (identifier.contains("@") ? "FROM Users WHERE Email = ?" : "FROM Users WHERE Username = ?");
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, identifier);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User user = new User(
                            rs.getInt("UserId"),
                            rs.getString("Username"),
                            rs.getString("PasswordHash"),
                            rs.getString("FullName"),
                            rs.getString("Email"));
                    user.setRole(rs.getString("Role"));
                    return user;
                }
            }
        }
        return null;
    }

    /**
     * Đếm tổng số tài khoản.
     *
     * @return số tài khoản
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public int countUsers() throws SQLException, ClassNotFoundException {
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM Users"); ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getInt(1);
        }
    }

    /**
     * Kiểm tra tên người dùng đã tồn tại chưa.
     *
     * @param username tên người dùng
     * @return true nếu đã tồn tại
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public boolean existsByUsername(String username)
            throws SQLException, ClassNotFoundException {
        return exists("SELECT 1 FROM Users WHERE Username = ?", username);
    }

    /**
     * Kiểm tra email đã được đăng ký chưa.
     *
     * @param email địa chỉ email
     * @return true nếu đã tồn tại
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public boolean existsByEmail(String email)
            throws SQLException, ClassNotFoundException {
        return exists("SELECT 1 FROM Users WHERE Email = ?", email);
    }

    /**
     * Thêm một tài khoản mới.
     *
     * @param user tài khoản cần thêm (passwordHash đã được băm)
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public void insert(User user) throws SQLException, ClassNotFoundException {
        String sql = "INSERT INTO Users (Username, PasswordHash, FullName, Email) "
                + "VALUES (?, ?, ?, ?)";
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, user.getUsername());
            ps.setString(2, user.getPasswordHash());
            ps.setString(3, user.getFullName());
            ps.setString(4, user.getEmail());
            ps.executeUpdate();
        }
    }

    private boolean exists(String sql, String value)
            throws SQLException, ClassNotFoundException {
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, value);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }
}
