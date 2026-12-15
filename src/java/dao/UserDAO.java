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
    public java.util.List<User> listAccounts(boolean staffOnly) throws SQLException, ClassNotFoundException {
        var accounts = new java.util.ArrayList<User>();
        String sql = "SELECT UserId, Username, Email, CreatedAt, Role, AccountStatus FROM dbo.Users "
                + (staffOnly ? "WHERE Role='STAFF' AND AccountStatus<>'DELETED' " : "") + "ORDER BY UserId";
        try (Connection connection = DBContext.getConnection();
             PreparedStatement query = connection.prepareStatement(sql);
             ResultSet rows = query.executeQuery()) {
            while (rows.next()) {
                User account = new User();
                account.setUserId(rows.getInt("UserId"));
                account.setUsername(rows.getString("Username"));
                account.setEmail(rows.getString("Email"));
                account.setCreatedAt(rows.getTimestamp("CreatedAt"));
                account.setRole(rows.getString("Role"));
                account.setAccountStatus(rows.getString("AccountStatus"));
                accounts.add(account);
            }
        }
        return accounts;
    }

    public boolean changeStaffPassword(int targetId, int adminId, String hash)
            throws SQLException, ClassNotFoundException {
        String sql = "UPDATE dbo.Users SET PasswordHash=?, SessionVersion=SessionVersion+1 "
                + "WHERE UserId=? AND Role='STAFF' AND AccountStatus IN ('ACTIVE','BANNED') "
                + "AND EXISTS (SELECT 1 FROM dbo.Users WHERE UserId=? AND Role='ADMIN' AND AccountStatus='ACTIVE')";
        try (Connection connection = DBContext.getConnection();
             PreparedStatement query = connection.prepareStatement(sql)) {
            query.setString(1, hash);
            query.setInt(2, targetId);
            query.setInt(3, adminId);
            return query.executeUpdate() == 1;
        }
    }

    public boolean moderate(int targetId, int adminId, String action) throws SQLException, ClassNotFoundException {
        if (targetId == adminId) return false;
        String next = switch (action) {
            case "ban", "stop" -> "BANNED";
            case "unban", "resume" -> "ACTIVE";
            case "disable" -> "DISABLED";
            case "delete" -> "DELETED";
            default -> throw new IllegalArgumentException();
        };
        String allowedStatus = switch (action) {
            case "stop" -> "target.Role='STAFF' AND target.AccountStatus='ACTIVE'";
            case "resume" -> "target.Role='STAFF' AND target.AccountStatus='BANNED'";
            case "ban" -> "target.Role<>'STAFF' AND target.AccountStatus='ACTIVE'";
            case "unban" -> "target.Role<>'STAFF' AND target.AccountStatus='BANNED'";
            default -> "target.AccountStatus IN ('ACTIVE','BANNED')";
        };
        String sql = "UPDATE target SET AccountStatus=?, SessionVersion=target.SessionVersion+1 "
                + "FROM dbo.Users target JOIN dbo.Users actor ON actor.UserId=? "
                + "WHERE target.UserId=? AND " + allowedStatus
                + ("disable".equals(action) ? " AND target.Role<>'STAFF' AND target.Email IS NOT NULL" : "")
                + " AND actor.AccountStatus='ACTIVE' AND (actor.Role='ADMIN'"
                + ("ban".equals(action) ? " OR (actor.Role='STAFF' AND target.Role='USER')" : "") + ")";
        try (Connection connection = DBContext.getConnection();
             PreparedStatement query = connection.prepareStatement(sql)) {
            query.setString(1, next);
            query.setInt(2, adminId);
            query.setInt(3, targetId);
            return query.executeUpdate() == 1;
        }
    }

    public boolean deleteSelf(int userId) throws SQLException, ClassNotFoundException {
        String sql = "UPDATE dbo.Users SET AccountStatus='DELETED', SessionVersion=SessionVersion+1 "
                + "WHERE UserId=? AND Role='USER' AND AccountStatus='ACTIVE'";
        try (Connection connection = DBContext.getConnection();
             PreparedStatement query = connection.prepareStatement(sql)) {
            query.setInt(1, userId);
            return query.executeUpdate() == 1;
        }
    }

    public User findProfileById(int userId) throws SQLException, ClassNotFoundException {
        try (Connection connection = DBContext.getConnection();
                PreparedStatement query = connection.prepareStatement(
                        "SELECT UserId, Username, FullName, Email, Role, SessionVersion FROM Users WHERE UserId=? AND AccountStatus='ACTIVE'")) {
            query.setInt(1, userId);
            try (ResultSet rows = query.executeQuery()) {
                if (!rows.next()) {
                    return null;
                }
                User user = new User(rows.getInt("UserId"), rows.getString("Username"),
                        null, rows.getString("FullName"), rows.getString("Email"));
                user.setRole(rows.getString("Role"));
                user.setSessionVersion(rows.getInt("SessionVersion"));
                return user;
            }
        }
    }
    public boolean updateProfile(int userId, String username, String fullName, String email)
            throws SQLException, ClassNotFoundException {
        try (Connection connection = DBContext.getConnection();
                PreparedStatement update = connection.prepareStatement(
                        "UPDATE Users SET Username=?, FullName=?, Email=? WHERE UserId=? AND AccountStatus='ACTIVE'")) {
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
        String sql = "SELECT UserId, Username, PasswordHash, FullName, Email, Role, AccountStatus, SessionVersion "
                + (identifier.contains("@") ? "FROM Users WHERE AccountStatus<>'DELETED' AND Email = ?" : "FROM Users WHERE AccountStatus<>'DELETED' AND Username = ?");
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
                    user.setSessionVersion(rs.getInt("SessionVersion"));
                    user.setAccountStatus(rs.getString("AccountStatus"));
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
        return exists("SELECT 1 FROM Users WHERE AccountStatus<>'DELETED' AND Username = ?", username);
    }

    /**
     * Tra cứu trạng thái tài khoản khi đăng ký bằng email.
     *
     * @param email địa chỉ email
     * @return trạng thái tài khoản hoặc null nếu email có thể đăng ký
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public String getAccountStatusByEmail(String email)
            throws SQLException, ClassNotFoundException {
        String sql = "SELECT AccountStatus FROM Users WHERE AccountStatus <> 'DELETED' AND Email = ?";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getString("AccountStatus") : null;
            }
        }
    }

    /**
     * Thêm một tài khoản mới.
     *
     * @param user tài khoản cần thêm (passwordHash đã được băm)
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public void insert(User user, boolean staff) throws SQLException, ClassNotFoundException {
        String sql = "INSERT INTO Users (Username, PasswordHash, FullName, Email, Role) "
                + "VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, user.getUsername());
            ps.setString(2, user.getPasswordHash());
            ps.setString(3, user.getFullName());
            ps.setString(4, user.getEmail());
            ps.setString(5, staff ? "STAFF" : "USER");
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
