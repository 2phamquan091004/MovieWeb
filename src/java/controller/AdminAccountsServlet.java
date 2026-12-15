package controller;

import dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import model.User;
import util.PasswordUtil;

@WebServlet({"/admin/account_manager", "/admin/accounts"})
public class AdminAccountsServlet extends HttpServlet {
    private final UserDAO users = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setHeader("Cache-Control", "no-store");
        if ("/admin/accounts".equals(request.getServletPath())) {
            response.sendRedirect(request.getContextPath() + "/admin/account_manager");
            return;
        }
        try {
            request.setAttribute("accounts", users.listAccounts(false));
            request.getRequestDispatcher("/WEB-INF/admin-accounts.jsp").forward(request, response);
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User admin = (User) request.getSession().getAttribute("loginUser");
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            String action = request.getParameter("action");
            if (id <= 0 || !java.util.List.of("delete", "ban", "unban", "stop", "resume", "disable", "changePassword").contains(
                    java.util.Objects.toString(action, ""))) {
                response.sendError(400);
                return;
            }
            if (id == admin.getUserId() || (!"ADMIN".equals(admin.getRole()) && !"ban".equals(action))) {
                response.sendError(403);
                return;
            }
            String page = "staff".equals(request.getParameter("from")) && "ADMIN".equals(admin.getRole())
                    ? "/admin/staff" : "/admin/account_manager";
            boolean changed;
            if ("changePassword".equals(action)) {
                String password = request.getParameter("newPassword");
                if (password == null || password.length() < 6 || password.length() > 100) {
                    response.sendRedirect(request.getContextPath() + page + "?msg=invalidPassword");
                    return;
                }
                changed = users.changeStaffPassword(id, admin.getUserId(), PasswordUtil.hash(password));
            } else {
                changed = users.moderate(id, admin.getUserId(), action);
            }
            response.sendRedirect(request.getContextPath() + page + "?msg="
                    + (changed ? action : "missing"));
        } catch (NumberFormatException e) {
            response.sendError(400);
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }
}
