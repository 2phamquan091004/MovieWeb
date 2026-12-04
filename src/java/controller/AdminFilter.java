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
 * Chỉ cho phép tài khoản có vai trò ADMIN truy cập khu vực quản trị và kiểm tra
 * mã chống giả mạo yêu cầu (CSRF) với các thao tác POST.
 */
@WebFilter(filterName = "AdminFilter", urlPatterns = {"/admin", "/admin/*"})
public class AdminFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response,
            FilterChain chain) throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession(false);
        User user = session == null
                ? null : (User) session.getAttribute("loginUser");

// Kiểm tra thông tin tài khoản khi truy cập trang quản trị
        System.out.println("===== ADMIN FILTER =====");

        System.out.println("Username: "
                + (user == null ? "null" : user.getUsername()));

        System.out.println("Role: "
                + (user == null ? "null" : user.getRole()));

        System.out.println("URI: " + req.getRequestURI());

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        if (!"ADMIN".equals(user.getRole())) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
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
