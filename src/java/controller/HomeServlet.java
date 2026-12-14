package controller;


import dao.MovieDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import model.Movie;

/**
 * Xử lý hiển thị trang chủ với danh sách phim.
 */
@WebServlet(name = "HomeServlet", urlPatterns = {"/home"})
public class HomeServlet extends HttpServlet {

    private final MovieDAO movieDAO = new MovieDAO();


    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        try {
            List<Movie> movies = movieDAO.getAllMovies();
            request.setAttribute("movies", movies);
            request.setAttribute("mostViewedMovies", movies.stream()
                    .sorted(java.util.Comparator.comparingLong(Movie::getViewCount).reversed()
                            .thenComparing(java.util.Comparator.comparingInt(Movie::getMovieId).reversed()))
                    .limit(7).toList());

            request.getRequestDispatcher("/home.jsp").forward(request, response);
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }
}