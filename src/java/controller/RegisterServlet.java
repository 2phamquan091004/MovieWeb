package controller;

import dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.regex.Pattern;
import model.User;
import util.PasswordUtil;

/**
 * Xử lý đăng ký tài khoản mới.
 */
@WebServlet(name = "RegisterServlet", urlPatterns = {"/register", "/admin/staff"})
public class RegisterServlet extends HttpServlet {

    private static final Pattern USERNAME_PATTERN
            = Pattern.compile("^[A-Za-z0-9_]{4,50}$");
    private static final Pattern EMAIL_PATTERN
            = Pattern.compile("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$");
    private static final int MIN_PASSWORD_LENGTH = 6;
    private static final int MAX_PASSWORD_LENGTH = 100;
    private static final int MAX_TEXT_LENGTH = 100;

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        if ("/admin/staff".equals(request.getServletPath())) {
            try {
                request.setAttribute("staffPage", true);
                request.setAttribute("accounts", userDAO.listAccounts(true));
                request.getRequestDispatcher("/WEB-INF/admin-accounts.jsp").forward(request, response);
            } catch (SQLException | ClassNotFoundException e) {
                throw new ServletException(e);
            }
        } else {
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        boolean staff = "/admin/staff".equals(request.getServletPath());
        String username = clean(request.getParameter("username"));
        String fullName = staff ? null : clean(request.getParameter("fullName"));
        String email = staff ? null : clean(request.getParameter("email"));
        String password = nullToEmpty(request.getParameter("password"));
        String confirm = staff ? null : nullToEmpty(request.getParameter("confirmPassword"));
        try {
            String error = validate(username, fullName, email, password, confirm, staff);
            if (error != null) {
                request.setAttribute("error", error);
                request.setAttribute("username", username);
                request.setAttribute("fullName", fullName);
                request.setAttribute("email", email);
                doGet(request, response);
                return;
            }
            User user = new User();
            user.setUsername(username);
            user.setFullName(fullName);
            user.setEmail(email);
            user.setPasswordHash(PasswordUtil.hash(password));
            userDAO.insert(user, staff);
            response.sendRedirect(request.getContextPath() + (staff ? "/admin/staff?msg=created" : "/register?success=1"));
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }

    private String validate(String username, String fullName, String email,
            String password, String confirm, boolean staff)
            throws SQLException, ClassNotFoundException {
        if (!USERNAME_PATTERN.matcher(username).matches()) {
            return "Tên người dùng gồm 4-50 ký tự: chữ cái không dấu, số hoặc dấu gạch dưới.";
        }
        if (!staff) {
            if (fullName.isEmpty() || fullName.codePointCount(0, fullName.length()) > 50) {
                return "Họ tên không được để trống và tối đa 50 ký tự.";
            }
            if (email.length() > MAX_TEXT_LENGTH
                    || !EMAIL_PATTERN.matcher(email).matches()) {
                return "Email không hợp lệ.";
            }
        }
        if (password.length() < MIN_PASSWORD_LENGTH
                || password.length() > MAX_PASSWORD_LENGTH) {
            return "Mật khẩu phải từ 6 đến 100 ký tự.";
        }
        if (!staff && !password.equals(confirm)) {
            return "Mật khẩu nhập lại không khớp.";
        }
        String emailStatus = staff ? null : userDAO.getAccountStatusByEmail(email);
        if ("DISABLED".equals(emailStatus)) {
            return "Gmail này đã bị vô hiệu hóa, không được phép đăng kí.";
        }
        if (userDAO.existsByUsername(username)) {
            return "Tên người dùng đã được sử dụng.";
        }
        if (emailStatus != null) {
            return "Email đã được đăng ký.";
        }
        return null;
    }

    private String clean(String value) {
        return value == null ? "" : value.trim();
    }

    private String nullToEmpty(String value) {
        return value == null ? "" : value;
    }
}