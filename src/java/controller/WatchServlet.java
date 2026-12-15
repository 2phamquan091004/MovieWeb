package controller;

import dao.EpisodeDAO;
import dao.HistoryDAO;
import dao.MovieDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import model.Episode;
import model.Movie;
import model.User;
import java.util.HashSet;
import java.util.Set;

/**
 * Xử lý hiển thị trang xem phim, chọn tập và ghi lịch sử xem.
 */
@WebServlet(name = "WatchServlet", urlPatterns = {"/watch"})
public class WatchServlet extends HttpServlet {

    private final MovieDAO movieDAO = new MovieDAO();
    private final EpisodeDAO episodeDAO = new EpisodeDAO();
    private final HistoryDAO historyDAO = new HistoryDAO();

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
            List<Episode> episodes = episodeDAO.getEpisodesByMovieId(movieId);
            if (movie == null || episodes.isEmpty()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            Episode current = findEpisode(episodes, request.getParameter("ep"));
            if (current == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            saveHistory(request, movieId, current.getEpisodeNumber());
            countView(request, movieId);
            request.setAttribute("movie", movie);
            request.setAttribute("episodes", episodes);
            request.setAttribute("currentEpisode", current);
            request.getRequestDispatcher("/watch.jsp").forward(request, response);

        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }

    private void saveHistory(HttpServletRequest request, int movieId,
            int episodeNumber) throws ClassNotFoundException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loginUser") == null) {
            return;
        }
        User user = (User) session.getAttribute("loginUser");
        try {
            historyDAO.saveWatch(user.getUserId(), movieId, episodeNumber);
        } catch (SQLException e) {
            log("Không lưu được lịch sử xem", e);
        }
    }

    /**
     * Tìm tập cần phát trong danh sách tập.
     *
     * @param episodes danh sách tập của phim (không rỗng)
     * @param epParam giá trị tham số ep, có thể null
     * @return tập tìm được, tập đầu nếu epParam null, null nếu không hợp lệ
     */
    private Episode findEpisode(List<Episode> episodes, String epParam) {
        if (epParam == null) {
            return episodes.get(0);
        }
        try {
            int epNumber = Integer.parseInt(epParam);
            for (Episode episode : episodes) {
                if (episode.getEpisodeNumber() == epNumber) {
                    return episode;
                }
            }
        } catch (NumberFormatException e) {
            return null;
        }
        return null;
    }

    private void countView(HttpServletRequest request, int movieId)
            throws SQLException, ClassNotFoundException {
        HttpSession session = request.getSession();
        @SuppressWarnings("unchecked")
        Set<Integer> viewed = (Set<Integer>) session.getAttribute("viewedMovies");
        if (viewed == null) {
            viewed = new HashSet<>();
            session.setAttribute("viewedMovies", viewed);
        }
        if (viewed.add(movieId)) {
            movieDAO.incrementViewCount(movieId);
        }
    }
}
