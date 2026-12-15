package controller;

import dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import model.User;
import util.PasswordUtil;

/**
 * Xử lý đăng nhập.
 */
@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("loginUser") != null) {
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String username = request.getParameter("username");
        username = username == null ? "" : username.trim();
        String password = request.getParameter("password");
        password = password == null ? "" : password;
        try {
            User user = userDAO.findByLoginIdentifier(username);
            if (user == null
                    || !PasswordUtil.verify(password, user.getPasswordHash())) {
                request.setAttribute("error",
                        "Tên người dùng/email hoặc mật khẩu không đúng.");
                request.setAttribute("username", username);
                request.getRequestDispatcher("/login.jsp")
                        .forward(request, response);
                return;
            }
            if (!"ACTIVE".equals(user.getAccountStatus())) {
                String message = "Tài khoản đã bị vô hiệu hóa.";
                if ("BANNED".equals(user.getAccountStatus())) {
                    message = "STAFF".equals(user.getRole())
                            ? "Tài khoản staff này đã bị dừng quyền hạn" : "Tài khoản đang bị cấm hoạt động.";
                }
                request.setAttribute("error", message);
                request.setAttribute("username", username);
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                return;
            }
            HttpSession session = request.getSession();
            request.changeSessionId();
            user.setPasswordHash(null);
            session.setAttribute("loginUser", user);
            response.sendRedirect(request.getContextPath() + "/home");
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }
}
