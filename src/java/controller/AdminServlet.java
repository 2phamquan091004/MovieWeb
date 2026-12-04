package controller;

import dao.MovieDAO;
import dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

/**
 * Hiển thị trang tổng quan quản trị: thống kê và danh sách phim.
 */
@WebServlet(name = "AdminServlet", urlPatterns = {"/admin/*"})
public class AdminServlet extends HttpServlet {

    private final MovieDAO movieDAO = new MovieDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        System.out.println("===== ADMIN SERVLET CALLED =====");

        try {
            request.setAttribute("totalMovies", movieDAO.countMovies());
            request.setAttribute("totalUsers", userDAO.countUsers());
            request.setAttribute("totalViews", movieDAO.getTotalViews());
            request.setAttribute("movies", movieDAO.getAllMoviesByViews());

            request.getRequestDispatcher("/dashboard.jsp")
        .forward(request, response);

        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }
}
