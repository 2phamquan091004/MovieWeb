package model;

/**
 * Đại diện cho một tài khoản người dùng.
 */
public class User {

    private int userId;
    private String username;
    private String passwordHash;
    private String fullName;
    private String email;
    private String role;
    private String accountStatus;
    private int sessionVersion;
    public String getAccountStatus() { return accountStatus; }
    public void setAccountStatus(String value) { accountStatus = value; }
    public int getSessionVersion() { return sessionVersion; }
    public void setSessionVersion(int value) { sessionVersion = value; }
    private java.sql.Timestamp createdAt;

    public java.sql.Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(java.sql.Timestamp createdAt) { this.createdAt = createdAt; }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    public User() {
    }

    public User(int userId, String username, String passwordHash,
            String fullName, String email) {
        this.userId = userId;
        this.username = username;
        this.passwordHash = passwordHash;
        this.fullName = fullName;
        this.email = email;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPasswordHash() {
        return passwordHash;
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
    }

    public String getDisplayName() {
        String name = username;
        if (name == null || name.codePointCount(0, name.length()) <= 16) {
            return name;
        }
        return name.substring(0, name.offsetByCodePoints(0, 16)) + "...";
    }

    public String getFullName() {
        return fullName;
    }

    public void setFullName(String fullName) {
        this.fullName = fullName;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }
}
