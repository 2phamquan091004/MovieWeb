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
import java.util.ArrayList;
import java.util.List;
import model.Genre;
import model.Movie;

/**
 * Xử lý thêm, sửa, xóa và duyệt phim trong khu vực quản trị.
 */
@WebServlet(name = "AdminMovieServlet", urlPatterns = {"/admin/movie"})
public class AdminMovieServlet extends HttpServlet {

    private static final int MIN_YEAR = 1900;
    private static final int MAX_TITLE_LENGTH = 200;

    private final MovieDAO movieDAO = new MovieDAO();
    private final GenreDAO genreDAO = new GenreDAO();

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        try {
            String idParam = request.getParameter("id");
            Movie movie = new Movie();
            List<Integer> selectedGenreIds = new ArrayList<>();
            if (idParam != null) {
                int movieId;
                try {
                    movieId = Integer.parseInt(idParam);
                } catch (NumberFormatException e) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }
                movie = movieDAO.getMovieById(movieId);
                if (movie == null) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }
                for (Genre g : genreDAO.getGenresByMovieId(movieId)) {
                    selectedGenreIds.add(g.getGenreId());
                }
            }
            showForm(request, response, movie, selectedGenreIds, null);
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        try {
            String action = request.getParameter("action");
            if ("delete".equals(action)) {
                int movieId = Integer.parseInt(request.getParameter("id"));
                movieDAO.deleteMovie(movieId);
                response.sendRedirect(request.getContextPath() + "/admin?msg=deleted");
                return;
            }
            if ("approve".equals(action)) {
                int movieId = Integer.parseInt(request.getParameter("id"));
                movieDAO.setApproved(movieId, true);
                response.sendRedirect(request.getContextPath() + "/admin?msg=approved");
                return;
            }
            if ("unapprove".equals(action)) {
                int movieId = Integer.parseInt(request.getParameter("id"));
                movieDAO.setApproved(movieId, false);
                response.sendRedirect(request.getContextPath() + "/admin?msg=unapproved");
                return;
            }
            save(request, response);
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }

    private void save(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ClassNotFoundException, ServletException, IOException {
        String idParam = request.getParameter("id");
        String title = clean(request.getParameter("title"));
        String description = clean(request.getParameter("description"));
        String yearText = clean(request.getParameter("releaseYear"));
        String posterUrl = clean(request.getParameter("posterUrl"));
        String actors = clean(request.getParameter("actors"));
        boolean isSeries = request.getParameter("isSeries") != null;
        String[] genreParams = request.getParameterValues("genreIds");
        List<Integer> genreIds = toIntList(genreParams);

        Movie movie = new Movie();
        movie.setTitle(title);
        movie.setDescription(description);
        movie.setPosterUrl(posterUrl);
        movie.setActors(actors);
        movie.setSeries(isSeries);

        String error = null;
        int releaseYear = 0;
        if (title.isEmpty() || title.length() > MAX_TITLE_LENGTH) {
            error = "Tên phim không được để trống và tối đa 200 ký tự.";
        } else if (posterUrl.isEmpty()) {
            error = "Vui lòng nhập đường dẫn poster, ví dụ images/ten-anh.jpg.";
        } else {
            try {
                releaseYear = Integer.parseInt(yearText);
                int maxYear = java.time.Year.now().getValue() + 2;
                if (releaseYear < MIN_YEAR || releaseYear > maxYear) {
                    error = "Năm phát hành phải từ " + MIN_YEAR + " đến " + maxYear + ".";
                }
            } catch (NumberFormatException e) {
                error = "Năm phát hành không hợp lệ.";
            }
        }
        movie.setReleaseYear(releaseYear);

        if (error != null) {
            if (idParam != null && !idParam.isEmpty()) {
                movie.setMovieId(Integer.parseInt(idParam));
            }
            showForm(request, response, movie, genreIds, error);
            return;
        }

        if (idParam == null || idParam.isEmpty()) {
            int newId = movieDAO.insert(movie);
            movieDAO.setGenres(newId, genreIds);
        } else {
            movie.setMovieId(Integer.parseInt(idParam));
            movieDAO.update(movie);
            movieDAO.setGenres(movie.getMovieId(), genreIds);
        }
        response.sendRedirect(request.getContextPath() + "/admin?msg=saved");
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response,
            Movie movie, List<Integer> selectedGenreIds, String error)
            throws SQLException, ClassNotFoundException, ServletException, IOException {
        request.setAttribute("movie", movie);
        request.setAttribute("selectedGenreIds", selectedGenreIds);
        request.setAttribute("allGenres", genreDAO.getAllGenres());
        request.setAttribute("error", error);
        request.getRequestDispatcher("/movie-form.jsp")
                .forward(request, response);
    }

    private List<Integer> toIntList(String[] values) {
        List<Integer> list = new ArrayList<>();
        if (values != null) {
            for (String value : values) {
                list.add(Integer.parseInt(value));
            }
        }
        return list;
    }

    private String clean(String value) {
        return value == null ? "" : value.trim();
    }
}