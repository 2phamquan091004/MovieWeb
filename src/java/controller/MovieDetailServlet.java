package controller;

import dao.GenreDAO;
import dao.MovieDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import model.Movie;

/**
 * Xử lý hiển thị trang chi tiết một bộ phim.
 */
@WebServlet(name = "MovieDetailServlet", urlPatterns = {"/movie"})
public class MovieDetailServlet extends HttpServlet {

    private final MovieDAO movieDAO = new MovieDAO();
    private final GenreDAO genreDAO = new GenreDAO();

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        int movieId;
        try {
            movieId = Integer.parseInt(request.getParameter("id"));
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        try {
            Movie movie = movieDAO.getApprovedMovieById(movieId);
            if (movie == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            jakarta.servlet.http.HttpSession session = request.getSession();
            if (session.getAttribute("csrfToken") == null) {
                session.setAttribute("csrfToken", java.util.UUID.randomUUID().toString());
            }
            model.User user = (model.User) session.getAttribute("loginUser");
            int libraryState = user == null ? 0 : new dao.LibraryDAO().getState(user.getUserId(), movieId);
            request.setAttribute("saved", libraryState > 0);
            request.setAttribute("favorite", libraryState == 2);
            response.setHeader("Cache-Control", "no-store");
            request.setAttribute("movie", movie);
            request.setAttribute("genres", genreDAO.getGenresByMovieId(movieId));
            request.getRequestDispatcher("/movie-detail.jsp")
                    .forward(request, response);
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }
}