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
@jakarta.servlet.annotation.MultipartConfig(fileSizeThreshold = 0, maxFileSize = 10737418240L, maxRequestSize = -1L)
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
            if ("deleteEpisode".equals(action)) {
                int movieId;
                int episodeId;
                try {
                    movieId = Integer.parseInt(request.getParameter("id"));
                    episodeId = Integer.parseInt(request.getParameter("episodeId"));
                } catch (NumberFormatException e) {
                    response.sendError(400);
                    return;
                }
                dao.EpisodeDAO episodes = new dao.EpisodeDAO();
                    String url = episodes.delete(movieId, episodeId);
                    if (url == null) {
                        response.sendError(404);
                        return;
                    }
                    if (url.matches("videos/[a-f0-9-]{36}\\.(mp4|mkv|webm)")) {
                        try {
                            java.nio.file.Files.deleteIfExists(VideoServlet.UPLOAD_DIR.resolve(url.substring(7)));
                        } catch (IOException e) {
                            log("Không xóa được file video đã gỡ: " + url, e);
                        }
                    }
                response.sendRedirect(request.getContextPath() + "/admin/movie?id=" + movieId);
                return;
            }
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
        if (idParam != null && !idParam.isEmpty()) {
            Movie existing = movieDAO.getMovieById(Integer.parseInt(idParam));
            if (existing == null) {
                response.sendError(404);
                return;
            }
            posterUrl = existing.getPosterUrl();
        }
        jakarta.servlet.http.Part poster = request.getContentType() != null
                && request.getContentType().startsWith("multipart/")
                ? request.getPart("poster") : null;
        java.awt.image.BufferedImage image = null;
        byte[] uploadedBytes = null;
        boolean webp = false;
        if (poster != null && poster.getSize() > 0) {
            try (java.io.InputStream input = poster.getInputStream()) {
                uploadedBytes = input.readAllBytes();
                webp = uploadedBytes.length >= 16
                        && new String(uploadedBytes, 0, 4, java.nio.charset.StandardCharsets.US_ASCII).equals("RIFF")
                        && new String(uploadedBytes, 8, 4, java.nio.charset.StandardCharsets.US_ASCII).equals("WEBP")
                        && new String(uploadedBytes, 12, 4, java.nio.charset.StandardCharsets.US_ASCII).matches("VP8[ LX]");
                if (!webp) {
                    image = javax.imageio.ImageIO.read(new java.io.ByteArrayInputStream(uploadedBytes));
                }
            }
        }
        List<jakarta.servlet.http.Part> videos = new ArrayList<>();
        List<String> extensions = new ArrayList<>();
        int episodeNumber = 1;
        String uploadError = null;
        if (poster != null && poster.getSize() > 5242880) {
            uploadError = "Ảnh poster tối đa 5 MB.";
        }
        if (request.getContentType() != null && request.getContentType().startsWith("multipart/")) {
            for (jakarta.servlet.http.Part part : request.getParts()) {
                if ("video".equals(part.getName()) && part.getSize() > 0) {
                    String filename = part.getSubmittedFileName();
                    int dot = filename == null ? -1 : filename.lastIndexOf('.');
                    String extension = dot < 0 ? "" : filename.substring(dot).toLowerCase(java.util.Locale.ROOT);
                    if (!java.util.Set.of(".mp4", ".mkv", ".webm").contains(extension)) {
                        uploadError = "Vui lòng chọn video MKV, MP4 hoặc WebM.";
                    }
                    videos.add(part);
                    extensions.add(extension);
                }
            }
        }
        if (!videos.isEmpty()) {
            try {
                episodeNumber = Integer.parseInt(request.getParameter("episodeNumber"));
                if (episodeNumber < 1 || (long) episodeNumber + videos.size() - 1 > Integer.MAX_VALUE) {
                    uploadError = "Số tập không hợp lệ.";
                }
            } catch (NumberFormatException e) {
                uploadError = "Số tập không hợp lệ.";
            }
        }
        String actors = clean(request.getParameter("actors"));
        boolean isSeries = videos.size() >= 2 || "true".equals(request.getParameter("isSeries")) || "on".equals(request.getParameter("isSeries"));
        String[] genreParams = request.getParameterValues("genreIds");
        List<Integer> genreIds = new ArrayList<>();
        List<Genre> availableGenres = genreDAO.getAllGenres();
        for (String category : List.of("representation", "release", "origin", "elements")) {
            String parameter = "elements".equals(category) ? "genreIds" : "genre_" + category;
            String[] values = request.getParameterValues(parameter);
            if (values == null) {
                continue;
            }
            if (!"elements".equals(category) && values.length > 1) {
                uploadError = "Mỗi nhóm hình thức và xuất xứ chỉ được chọn một mục.";
                continue;
            }
            for (String value : values) {
                Genre selected = availableGenres.stream()
                        .filter(g -> Integer.toString(g.getGenreId()).equals(value)
                                && category.equals(g.getCategory()))
                        .findFirst().orElse(null);
                if (selected == null) {
                    uploadError = "Thể loại không hợp lệ.";
                } else if (!genreIds.contains(selected.getGenreId())) {
                    genreIds.add(selected.getGenreId());
                    if ("release".equals(category) && "Phim dài tập".equals(selected.getName())) {
                        isSeries = true;
                    }
                }
            }
        }

        Movie movie = new Movie();
        movie.setTitle(title);
        movie.setDescription(description);
        movie.setPosterUrl(posterUrl);
        movie.setActors(actors);
        movie.setSeries(isSeries);
        String producer = clean(request.getParameter("producer"));
        String releaseStatus = clean(request.getParameter("releaseStatus"));
        if (releaseStatus.isEmpty()) {
            releaseStatus = "airing";
        }
        movie.setProducer(producer);
        movie.setReleaseStatus(releaseStatus);
        if (producer.length() > 200) {
            uploadError = "Tên nhà sản xuất tối đa 200 ký tự.";
        }
        if (!java.util.Set.of("upcoming", "airing", "completed").contains(releaseStatus)
                || (!isSeries && "upcoming".equals(releaseStatus))) {
            uploadError = "Trạng thái không hợp lệ. Phim lẻ chỉ chọn Đang công chiếu hoặc Đã hoàn thành.";
        }

        String error = uploadError;
        int releaseYear = 0;
        if (title.isEmpty() || title.length() > MAX_TITLE_LENGTH) {
            error = "Tên phim không được để trống và tối đa 200 ký tự.";
        } else if (poster != null && poster.getSize() > 0 && image == null && !webp) {
            error = "Ảnh không hợp lệ. Vui lòng chọn ảnh JPG, PNG hoặc WebP.";
        } else if (posterUrl.isEmpty() && image == null && !webp) {
            error = "Vui lòng chọn ảnh poster.";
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

        if (image != null || webp) {
            java.nio.file.Files.createDirectories(PosterServlet.DIRECTORY);
            String filename = java.util.UUID.randomUUID().toString() + (webp ? ".webp" : ".png");
            if (webp) {
                java.nio.file.Files.write(PosterServlet.DIRECTORY.resolve(filename), uploadedBytes);
            } else {
                javax.imageio.ImageIO.write(image, "png", PosterServlet.DIRECTORY.resolve(filename).toFile());
            }
            movie.setPosterUrl("posters/" + filename);
        }
        if (idParam == null || idParam.isEmpty()) {
            int newId = movieDAO.insert(movie);
            movieDAO.setGenres(newId, genreIds);
            movie.setMovieId(newId);
        } else {
            movie.setMovieId(Integer.parseInt(idParam));
            movieDAO.update(movie);
            movieDAO.setGenres(movie.getMovieId(), genreIds);
        }
        for (int index = 0; index < videos.size(); index++) {
            jakarta.servlet.http.Part video = videos.get(index);
            java.nio.file.Files.createDirectories(VideoServlet.UPLOAD_DIR);
            String filename = java.util.UUID.randomUUID().toString() + extensions.get(index);
            java.nio.file.Path destination = VideoServlet.UPLOAD_DIR.resolve(filename);
            try {
                try (java.io.InputStream input = video.getInputStream()) {
                    java.nio.file.Files.copy(input, destination);
                }
                String episodeTitle = video.getSubmittedFileName().replace('\\', '/');
                episodeTitle = episodeTitle.substring(episodeTitle.lastIndexOf('/') + 1);
                if (episodeTitle.length() > 200) {
                    episodeTitle = episodeTitle.substring(0, 200);
                }
                new dao.EpisodeDAO().saveVideo(movie.getMovieId(), episodeNumber + index,
                        "videos/" + filename, episodeTitle);
            } catch (IOException | SQLException | ClassNotFoundException e) {
                java.nio.file.Files.deleteIfExists(destination);
                throw e;
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin?msg=saved");
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response,
            Movie movie, List<Integer> selectedGenreIds, String error)
            throws SQLException, ClassNotFoundException, ServletException, IOException {
        request.setAttribute("episodes", new dao.EpisodeDAO().getEpisodesByMovieId(movie.getMovieId()));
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