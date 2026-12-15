package controller;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.UUID;
import model.User;

/**
 * Kiểm tra quyền quản trị, phiên đăng nhập và
 * mã chống giả mạo yêu cầu (CSRF) với các thao tác POST.
 */
@WebFilter(filterName = "AdminFilter", urlPatterns = "/*")
public class AdminFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response,
            FilterChain chain) throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        req.setCharacterEncoding("UTF-8");
        String path = req.getServletPath();
        if (path.startsWith("/css/") || path.startsWith("/images/") || path.startsWith("/js/")
                || path.equals("/posters") || path.equals("/videos")) {
            chain.doFilter(request, response);
            return;
        }
        HttpSession session = req.getSession(false);
        User user = session == null
                ? null : (User) session.getAttribute("loginUser");

        if (user != null) {
            try {
                User current = new dao.UserDAO().findProfileById(user.getUserId());
                if (current == null || current.getSessionVersion() != user.getSessionVersion()) {
                    session.invalidate();
                    resp.sendRedirect(req.getContextPath() + "/login");
                    return;
                }
                user = current;
                session.setAttribute("loginUser", user);
            } catch (java.sql.SQLException | ClassNotFoundException e) {
                throw new ServletException(e);
            }
        }
        if (!path.equals("/admin") && !path.startsWith("/admin/")) {
            chain.doFilter(request, response);
            return;
        }
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        resp.setHeader("Cache-Control", "no-store");
        if (!"ADMIN".equals(user.getRole()) && !"STAFF".equals(user.getRole())) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        if ("/admin/staff".equals(path) && !"ADMIN".equals(user.getRole())) {
            resp.sendError(403);
            return;
        }
        String token = (String) session.getAttribute("csrfToken");
        if (token == null) {
            token = UUID.randomUUID().toString();
            session.setAttribute("csrfToken", token);
        }
        if ("POST".equalsIgnoreCase(req.getMethod())
                && !token.equals(req.getParameter("csrf"))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        chain.doFilter(request, response);
    }
}
