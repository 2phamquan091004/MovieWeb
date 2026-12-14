package controller;

import dao.GenreDAO;
import dao.MovieDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.List;
import model.Genre;
import model.Movie;

/**
 * Xử lý hiển thị danh sách phim có phân trang cho tìm kiếm và lọc thể loại.
 */
@WebServlet(name = "MovieListServlet", urlPatterns = {"/search", "/genre"})
public class MovieListServlet extends HttpServlet {

    private static final int PAGE_SIZE = 6;

    private final MovieDAO movieDAO = new MovieDAO();
    private final GenreDAO genreDAO = new GenreDAO();

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        int page = parsePage(request.getParameter("page"));
        try {
            if ("/genre".equals(request.getServletPath())) {
                handleGenre(request, response, page);
            } else {
                handleSearch(request, response, page);
            }
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }

    private void handleSearch(HttpServletRequest request,
            HttpServletResponse response, int page) throws SQLException,
            ClassNotFoundException, ServletException, IOException {
        String keyword = request.getParameter("keyword");
        keyword = keyword == null ? "" : keyword.trim();
        int total = movieDAO.countSearch(keyword);
        int totalPages = calcTotalPages(total);
        int currentPage = clampPage(page, totalPages);
        List<Movie> movies = movieDAO.searchMovies(keyword, currentPage, PAGE_SIZE);
        String heading = keyword.isEmpty()
                ? "Tất cả phim" : "Kết quả tìm kiếm: " + keyword;
        String baseUrl = request.getContextPath() + "/search?keyword="
                + URLEncoder.encode(keyword, StandardCharsets.UTF_8) + "&page=";
        show(request, response, movies, heading, baseUrl,
                total, currentPage, totalPages);
    }

    private void handleGenre(HttpServletRequest request,
            HttpServletResponse response, int page) throws SQLException,
            ClassNotFoundException, ServletException, IOException {
        String type = request.getParameter("type");
        if (type != null) {
            String url = request.getContextPath() + "/genre?type=" + type + "&page=";
            if ("new".equals(type)) {
                List<Movie> newest = movieDAO.getAllMovies().stream().limit(7).toList();
                show(request, response, newest, "Phim mới", url, newest.size(), 1, 1);
            } else if ("single".equals(type) || "series".equals(type)) {
                MovieDAO.SearchResult result = movieDAO.advancedSearch(
                        "", "", null, type, "", List.of(), page);
                show(request, response, result.movies(), "single".equals(type) ? "Phim lẻ" : "Phim bộ",
                        url, result.total(), result.page(), result.pages());
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
            return;
        }
        String key = request.getParameter("id");
        List<Genre> genres = genreDAO.getAllGenres();
        Genre genre = genres.stream()
                .filter(g -> g.getSlug().equals(key) || Integer.toString(g.getGenreId()).equals(key))
                .findFirst().orElse(null);
        if (genre == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        String url = request.getContextPath() + "/genre?id=" + genre.getSlug();
        if (!genre.getSlug().equals(key)) {
            response.sendRedirect(url + (page > 1 ? "&page=" + page : ""));
            return;
        }
        request.setAttribute("allGenres", genres);
        int genreId = genre.getGenreId();
        int total = movieDAO.countByGenre(genreId);
        int totalPages = calcTotalPages(total);
        int currentPage = clampPage(page, totalPages);
        List<Movie> movies = movieDAO.getMoviesByGenre(genreId, currentPage, PAGE_SIZE);
        String baseUrl = url + "&page=";
        show(request, response, movies, "Thể loại: " + genre.getName(), baseUrl,
                total, currentPage, totalPages);
    }

    private void show(HttpServletRequest request, HttpServletResponse response,
            List<Movie> movies, String heading, String baseUrl, int total,
            int currentPage, int totalPages) throws SQLException,
            ClassNotFoundException, ServletException, IOException {
        request.setAttribute("movies", movies);
        request.setAttribute("heading", heading);
        request.setAttribute("baseUrl", baseUrl);
        request.setAttribute("total", total);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("catalog", "/genre".equals(request.getServletPath()));
        if (request.getAttribute("allGenres") == null) {
            request.setAttribute("allGenres", genreDAO.getAllGenres());
        }
        request.getRequestDispatcher("/movie-list.jsp").forward(request, response);
    }

    private int parsePage(String param) {
        try {
            int page = Integer.parseInt(param);
            return page < 1 ? 1 : page;
        } catch (NumberFormatException e) {
            return 1;
        }
    }

    private int calcTotalPages(int total) {
        return (total + PAGE_SIZE - 1) / PAGE_SIZE;
    }

    private int clampPage(int page, int totalPages) {
        if (totalPages == 0) {
            return 1;
        }
        return Math.min(page, totalPages);
    }
}
