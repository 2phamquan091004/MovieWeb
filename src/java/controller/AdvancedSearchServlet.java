package controller;

import dao.GenreDAO;
import dao.MovieDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.*;
import model.Genre;

@WebServlet("/advanced-search")
public class AdvancedSearchServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            List<Genre> available = new GenreDAO().getAllGenres();
            request.setAttribute("allGenres", available);
            Map<String, String> filters = new LinkedHashMap<>();
            for (String name : List.of("keyword", "producer", "year", "type", "status",
                    "representation", "release", "origin")) {
                filters.put(name, Objects.toString(request.getParameter(name), "").trim());
            }
            List<Integer> selected = new ArrayList<>();
            request.setAttribute("filters", filters);
            request.setAttribute("selectedGenreIds", selected);
            request.setAttribute("heading", "Tìm kiếm nâng cao");
            try {
                String type = filters.get("type");
                String status = filters.get("status");
                if (!Set.of("", "single", "series").contains(type)
                        || !Set.of("", "upcoming", "airing", "completed").contains(status)) {
                    throw new IllegalArgumentException();
                }
                Integer year = filters.get("year").isEmpty() ? null : Integer.valueOf(filters.get("year"));
                if (year != null && (year < 1900 || year > 9999)) throw new IllegalArgumentException();
                for (String category : List.of("representation", "release", "origin")) {
                    if (!filters.get(category).isEmpty()) {
                        selected.add(validGenre(filters.get(category), category, available));
                    }
                }
                String[] elements = request.getParameterValues("elements");
                if (elements != null) {
                    for (String value : elements) {
                        int id = validGenre(value, "elements", available);
                        if (!selected.contains(id)) selected.add(id);
                    }
                }
                int page = 1;
                try { page = Integer.parseInt(request.getParameter("page")); }
                catch (NumberFormatException ignored) {}
                MovieDAO.SearchResult result = new MovieDAO().advancedSearch(
                        filters.get("keyword"), filters.get("producer"), year, type, status, selected, page);
                request.setAttribute("movies", result.movies());
                request.setAttribute("total", result.total());
                request.setAttribute("currentPage", result.page());
                request.setAttribute("totalPages", result.pages());
                StringBuilder url = new StringBuilder(request.getContextPath() + "/advanced-search?");
                for (var entry : filters.entrySet()) {
                    url.append(entry.getKey()).append("=").append(
                            URLEncoder.encode(entry.getValue(), StandardCharsets.UTF_8)).append("&");
                }
                for (Genre genre : available) {
                    if ("elements".equals(genre.getCategory()) && selected.contains(genre.getGenreId())) {
                        url.append("elements=").append(genre.getGenreId()).append("&");
                    }
                }
                request.setAttribute("baseUrl", url.append("page=").toString());
            } catch (IllegalArgumentException e) {
                response.setStatus(400);
                request.setAttribute("error", "Bộ lọc không hợp lệ. Vui lòng kiểm tra năm và thể loại.");
                request.setAttribute("total", 0);
            }
            request.getRequestDispatcher("/advanced-search.jsp").forward(request, response);
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }

    private int validGenre(String value, String category, List<Genre> available) {
        int id = Integer.parseInt(value);
        if (available.stream().noneMatch(g -> g.getGenreId() == id && category.equals(g.getCategory()))) {
            throw new IllegalArgumentException();
        }
        return id;
    }
}
