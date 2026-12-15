package controller;

import dao.GenreDAO;
import dao.MovieDAO;
import dao.RatingDAO;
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
    private final RatingDAO ratings = new RatingDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        var session = request.getSession(false);
        model.User user = session == null ? null : (model.User) session.getAttribute("loginUser");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        String token = (String) session.getAttribute("csrfToken");
        if (token == null || !token.equals(request.getParameter("csrf"))) {
            response.sendError(403);
            return;
        }
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            int stars = Integer.parseInt(request.getParameter("stars"));
            if (stars < 1 || stars > 5) {
                response.sendError(400);
                return;
            }
            if (!ratings.vote(id, user.getUserId(), stars)) {
                response.sendError(404);
                return;
            }
            response.sendRedirect(request.getContextPath() + "/movie?id=" + id);
        } catch (NumberFormatException e) {
            response.sendError(400);
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }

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
            var rating = ratings.summary(movieId, user == null ? 0 : user.getUserId());
            request.setAttribute("voteCount", rating.count());
            request.setAttribute("averageStars", String.format(java.util.Locale.ROOT, "%.1f", rating.average()));
            request.setAttribute("myStars", rating.mine());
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
