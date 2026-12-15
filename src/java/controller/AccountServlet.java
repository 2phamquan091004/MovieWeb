package controller;

import dao.LibraryDAO;
import dao.MovieDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import model.User;

@WebServlet(urlPatterns = {"/account", "/account/info", "/account/my_film", "/library"})
public class AccountServlet extends HttpServlet {
    private final LibraryDAO library = new LibraryDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User user = session == null ? null : (User) session.getAttribute("loginUser");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);
        try {
            if (session.getAttribute("csrfToken") == null) {
                session.setAttribute("csrfToken", java.util.UUID.randomUUID().toString());
            }
            if ("/account/info".equals(request.getServletPath())) {
                request.getRequestDispatcher("/account-info.jsp").forward(request, response);
                return;
            }
            request.setAttribute("savedMovies", library.list(user.getUserId(), false));
            request.setAttribute("favoriteMovies", library.list(user.getUserId(), true));
            request.setAttribute("historyList", new dao.HistoryDAO().getHistory(user.getUserId()));

            request.getRequestDispatcher("/account.jsp").forward(request, response);
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User user = session == null ? null : (User) session.getAttribute("loginUser");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        String token = (String) session.getAttribute("csrfToken");
        if (token == null || !token.equals(request.getParameter("csrf"))) {
            response.sendError(403);
            return;
        }
        if ("/account/info".equals(request.getServletPath())) {
            if ("deleteSelf".equals(request.getParameter("action"))) {
                try {
                    if (!"USER".equals(user.getRole()) || !new dao.UserDAO().deleteSelf(user.getUserId())) {
                        response.sendError(403);
                        return;
                    }
                    session.invalidate();
                    response.sendRedirect(request.getContextPath() + "/login?deleted=1");
                } catch (SQLException | ClassNotFoundException e) {
                    throw new ServletException(e);
                }
                return;
            }
            updateProfile(request, response, user);
            return;
        }
        String action = request.getParameter("action");
        if (!"save".equals(action) && !"favorite".equals(action)) {
            response.sendError(400);
            return;
        }
        int movieId;
        try {
            movieId = Integer.parseInt(request.getParameter("id"));
        } catch (NumberFormatException e) {
            response.sendError(400);
            return;
        }
        try {
            if (new MovieDAO().getApprovedMovieById(movieId) == null) {
                response.sendError(404);
                return;
            }
            library.toggle(user.getUserId(), movieId, "favorite".equals(action));
            response.sendRedirect(request.getContextPath() + "/movie?id=" + movieId);
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }
    private void updateProfile(HttpServletRequest request, HttpServletResponse response, User user)
            throws IOException, ServletException {
        response.setContentType("text/plain;charset=UTF-8");
        String username = java.util.Objects.toString(request.getParameter("username"), "").trim();
        if (!username.matches("[A-Za-z0-9_]{4,50}")) {
            response.setStatus(400);
            response.getWriter().write("Tên người dùng không hợp lệ.");
            return;
        }
        String fullName = user.getFullName();
        String email = user.getEmail();
        if (!"STAFF".equals(user.getRole())) {
            fullName = java.util.Objects.toString(request.getParameter("fullName"), "").trim();
            email = java.util.Objects.toString(request.getParameter("email"), "").trim();
            if (fullName.isEmpty()
                || fullName.codePointCount(0, fullName.length()) > 50
                || email.length() > 100 || !email.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+")) {
                response.setStatus(400);
                response.getWriter().write("Kiểm tra họ tên (tối đa 50 ký tự) và email.");
                return;
            }
        }
        try {
            if (!new dao.UserDAO().updateProfile(user.getUserId(), username, fullName, email)) {
                response.sendError(404);
                return;
            }
            user.setUsername(username);
            user.setFullName(fullName);
            user.setEmail(email);
            response.getWriter().write("Đã lưu thông tin.");
        } catch (SQLException e) {
            if (e.getErrorCode() == 2601 || e.getErrorCode() == 2627) {
                response.setStatus(409);
                response.getWriter().write("Tên người dùng hoặc email đã được sử dụng.");
                return;
            }
            throw new ServletException(e);
        } catch (ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }}
