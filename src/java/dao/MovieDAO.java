package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Movie;
import util.DBContext;
import java.sql.Statement;

/**
 * Truy vấn dữ liệu phim từ cơ sở dữ liệu.
 */
public class MovieDAO {
    public record SearchResult(List<Movie> movies, int total, int page, int pages) {}

    public SearchResult advancedSearch(String keyword, String producer, Integer year,
            String type, String status, List<Integer> genres, int requestedPage)
            throws SQLException, ClassNotFoundException {
        StringBuilder where = new StringBuilder("WHERE IsApproved=1");
        List<Object> parameters = new ArrayList<>();
        if (!keyword.isEmpty()) {
            where.append(" AND Title COLLATE Vietnamese_CI_AI LIKE ?");
            parameters.add("%" + keyword + "%");
        }
        if (!producer.isEmpty()) {
            where.append(" AND Producer COLLATE Vietnamese_CI_AI LIKE ?");
            parameters.add("%" + producer + "%");
        }
        if (year != null) {
            where.append(" AND ReleaseYear=?");
            parameters.add(year);
        }
        if (!type.isEmpty()) {
            where.append(" AND IsSeries=?");
            parameters.add("series".equals(type));
        }
        if (!status.isEmpty()) {
            where.append(" AND ReleaseStatus=?");
            parameters.add(status);
        }
        for (Integer genre : genres) {
            where.append(" AND MovieId IN (SELECT MovieId FROM Movie_Genre WHERE GenreId=?)");
            parameters.add(genre);
        }
        try (Connection connection = DBContext.getConnection()) {
            int total;
            try (PreparedStatement count = connection.prepareStatement("SELECT COUNT(*) FROM Movie " + where)) {
                for (int i = 0; i < parameters.size(); i++) count.setObject(i + 1, parameters.get(i));
                try (ResultSet rows = count.executeQuery()) {
                    rows.next();
                    total = rows.getInt(1);
                }
            }
            int pages = (total + 11) / 12;
            int page = Math.max(1, Math.min(requestedPage, Math.max(1, pages)));
            List<Movie> movies = new ArrayList<>();
            try (PreparedStatement query = connection.prepareStatement(
                    SELECT_COLUMNS + where + " " + ORDER_NEWEST + PAGING)) {
                for (int i = 0; i < parameters.size(); i++) query.setObject(i + 1, parameters.get(i));
                query.setInt(parameters.size() + 1, (page - 1) * 12);
                query.setInt(parameters.size() + 2, 12);
                try (ResultSet rows = query.executeQuery()) {
                    while (rows.next()) movies.add(mapMovie(rows));
                }
            }
            return new SearchResult(movies, total, page, pages);
        }
    }

        private static final String SELECT_COLUMNS = "SELECT MovieId, Title, "
            + "Description, ReleaseYear, PosterUrl, Actors, IsSeries, "
            + "ViewCount, IsApproved, Producer, ReleaseStatus FROM Movie ";
    private static final String ORDER_NEWEST = "ORDER BY CreatedAt DESC, MovieId DESC ";
    private static final String PAGING = "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";

    /**
     * Lấy toàn bộ phim, phim mới thêm xếp trước.
     *
     * @return danh sách phim
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
        public List<Movie> getAllMovies()
            throws SQLException, ClassNotFoundException {
        List<Movie> list = new ArrayList<>();
        String sql = SELECT_COLUMNS + "WHERE IsApproved = 1 " + ORDER_NEWEST;
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapMovie(rs));
            }
        }
        return list;
    }

    /**
     * Lấy một bộ phim theo mã.
     *
     * @param movieId mã phim
     * @return phim tìm được, hoặc null nếu không tồn tại
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public Movie getMovieById(int movieId)
            throws SQLException, ClassNotFoundException {
        String sql = SELECT_COLUMNS + "WHERE MovieId = ?";
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, movieId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapMovie(rs);
                }
            }
        }
        return null;
    }

    /**
     * Tìm phim theo tên (không phân biệt hoa thường và dấu), có phân trang.
     *
     * @param keyword từ khóa, rỗng nghĩa là lấy tất cả
     * @param page số trang, bắt đầu từ 1
     * @param pageSize số phim mỗi trang
     * @return danh sách phim của trang đó
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
  public List<Movie> searchMovies(String keyword, int page, int pageSize)
            throws SQLException, ClassNotFoundException {
        List<Movie> list = new ArrayList<>();
        String sql = SELECT_COLUMNS
                + "WHERE Title COLLATE Vietnamese_CI_AI LIKE ? AND IsApproved = 1 "
                + ORDER_NEWEST + PAGING;
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + keyword + "%");
            ps.setInt(2, (page - 1) * pageSize);
            ps.setInt(3, pageSize);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapMovie(rs));
                }
            }
        }
        return list;
    }

    /**
     * Đếm số phim khớp từ khóa tìm kiếm.
     *
     * @param keyword từ khóa, rỗng nghĩa là đếm tất cả
     * @return số phim khớp
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public int countSearch(String keyword)
            throws SQLException, ClassNotFoundException {
        String sql = "SELECT COUNT(*) FROM Movie "
                + "WHERE Title COLLATE Vietnamese_CI_AI LIKE ? AND IsApproved = 1";
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + keyword + "%");
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getInt(1);
            }
        }
    }

    /**
     * Lấy phim theo thể loại, có phân trang.
     *
     * @param genreId mã thể loại
     * @param page số trang, bắt đầu từ 1
     * @param pageSize số phim mỗi trang
     * @return danh sách phim của trang đó
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
        public List<Movie> getMoviesByGenre(int genreId, int page, int pageSize)
            throws SQLException, ClassNotFoundException {
        List<Movie> list = new ArrayList<>();
        String sql = SELECT_COLUMNS
                + "WHERE MovieId IN "
                + "(SELECT MovieId FROM Movie_Genre WHERE GenreId = ?) "
                + "AND IsApproved = 1 " + ORDER_NEWEST + PAGING;
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, genreId);
            ps.setInt(2, (page - 1) * pageSize);
            ps.setInt(3, pageSize);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapMovie(rs));
                }
            }
        }
        return list;
    }

    public int countByGenre(int genreId)
            throws SQLException, ClassNotFoundException {
        String sql = "SELECT COUNT(*) FROM Movie_Genre mg "
                + "JOIN Movie m ON m.MovieId = mg.MovieId "
                + "WHERE mg.GenreId = ? AND m.IsApproved = 1";
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, genreId);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getInt(1);
            }
        }
    }

        private Movie mapMovie(ResultSet rs) throws SQLException {
        Movie movie = new Movie(
                rs.getInt("MovieId"),
                rs.getString("Title"),
                rs.getString("Description"),
                rs.getInt("ReleaseYear"),
                rs.getString("PosterUrl"),
                rs.getString("Actors"),
                rs.getBoolean("IsSeries"));
        movie.setViewCount(rs.getInt("ViewCount"));
        movie.setApproved(rs.getBoolean("IsApproved"));
        movie.setProducer(rs.getString("Producer"));
        movie.setReleaseStatus(rs.getString("ReleaseStatus"));
        return movie;
    }

    /**
     * Tăng lượt xem của một phim thêm 1.
     *
     * @param movieId mã phim
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public void incrementViewCount(int movieId)
            throws SQLException, ClassNotFoundException {
        String sql = "UPDATE Movie SET ViewCount = ViewCount + 1 WHERE MovieId = ?";
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, movieId);
            ps.executeUpdate();
        }
    }

    /**
     * Đếm tổng số phim.
     *
     * @return số phim
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public int countMovies() throws SQLException, ClassNotFoundException {
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM Movie"); ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getInt(1);
        }
    }

    /**
     * Tính tổng lượt xem của tất cả phim.
     *
     * @return tổng lượt xem
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public long getTotalViews() throws SQLException, ClassNotFoundException {
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(
                "SELECT COALESCE(SUM(CAST(ViewCount AS BIGINT)), 0) FROM Movie"); ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getLong(1);
        }
    }

    /**
     * Lấy toàn bộ phim, phim nhiều lượt xem nhất xếp trước.
     *
     * @return danh sách phim
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public List<Movie> getAllMoviesByViews()
            throws SQLException, ClassNotFoundException {
        List<Movie> list = new ArrayList<>();
        String sql = SELECT_COLUMNS + "ORDER BY ViewCount DESC, MovieId";
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapMovie(rs));
            }
        }
        return list;
    }
        /**
     * Lấy một phim đã duyệt theo mã, dùng cho các trang công khai.
     *
     * @param movieId mã phim
     * @return phim tìm được nếu đã duyệt, null nếu không có hoặc chưa duyệt
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public Movie getApprovedMovieById(int movieId)
            throws SQLException, ClassNotFoundException {
        String sql = SELECT_COLUMNS + "WHERE MovieId = ? AND IsApproved = 1";
        try (Connection conn = DBContext.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, movieId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapMovie(rs);
                }
            }
        }
        return null;
    }

     /**
     * Đặt trạng thái duyệt cho một phim.
     *
     * @param movieId mã phim
     * @param approved true để duyệt, false để ẩn khỏi trang công khai
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public void setApproved(int movieId, boolean approved)
            throws SQLException, ClassNotFoundException {
        String sql = "UPDATE Movie SET IsApproved = ? WHERE MovieId = ?";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, approved);
            ps.setInt(2, movieId);
            ps.executeUpdate();
        }
    }

    /**
     * Lưu thông tin phim và thể loại trong cùng giao dịch.
     * Phim mới có movieId bằng 0 cho đến khi giao dịch thành công.
     */
    public int save(Movie movie, List<Integer> genreIds)
            throws SQLException, ClassNotFoundException {
        try (Connection conn = DBContext.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int movieId = movie.getMovieId();
                if (movieId == 0) {
                    movieId = insert(conn, movie);
                } else {
                    update(conn, movie);
                }
                setGenres(conn, movieId, genreIds);
                conn.commit();
                return movieId;
            } catch (SQLException | RuntimeException e) {
                rollback(conn, e);
                throw e;
            }
        }
    }

    private int insert(Connection conn, Movie movie) throws SQLException {
        String sql = "INSERT INTO Movie (Title, Description, ReleaseYear, "
                + "PosterUrl, Actors, IsSeries, Producer, ReleaseStatus) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql,
                        Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, movie.getTitle());
            ps.setString(2, movie.getDescription());
            ps.setInt(3, movie.getReleaseYear());
            ps.setString(4, movie.getPosterUrl());
            ps.setString(5, movie.getActors());
            ps.setBoolean(6, movie.isSeries());
            ps.setString(7, movie.getProducer());
            ps.setString(8, movie.getReleaseStatus());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (!rs.next()) {
                    throw new SQLException("Không lấy được mã phim vừa thêm.");
                }
                return rs.getInt(1);
            }
        }
    }

    private void update(Connection conn, Movie movie) throws SQLException {
        String sql = "UPDATE Movie SET Title = ?, Description = ?, "
                + "ReleaseYear = ?, PosterUrl = ?, Actors = ?, IsSeries = ?, Producer = ?, ReleaseStatus = ? "
                + "WHERE MovieId = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, movie.getTitle());
            ps.setString(2, movie.getDescription());
            ps.setInt(3, movie.getReleaseYear());
            ps.setString(4, movie.getPosterUrl());
            ps.setString(5, movie.getActors());
            ps.setBoolean(6, movie.isSeries());
            ps.setString(7, movie.getProducer());
            ps.setString(8, movie.getReleaseStatus());
            ps.setInt(9, movie.getMovieId());
            if (ps.executeUpdate() != 1) {
                throw new SQLException("Không tìm thấy phim cần cập nhật.");
            }
        }
    }

    private void setGenres(Connection conn, int movieId, List<Integer> genreIds)
            throws SQLException {
        deleteByMovieId(conn, "Movie_Genre", movieId);
        String sql = "INSERT INTO Movie_Genre (MovieId, GenreId) VALUES (?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int genreId : genreIds) {
                ps.setInt(1, movieId);
                ps.setInt(2, genreId);
                ps.addBatch();
            }
            if (!genreIds.isEmpty()) {
                ps.executeBatch();
            }
        }
    }

    private void deleteByMovieId(Connection conn, String table, int movieId)
            throws SQLException {
        String sql = "DELETE FROM " + table + " WHERE MovieId = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, movieId);
            ps.executeUpdate();
        }
    }

    /** Xóa phim và dữ liệu liên quan trong cùng giao dịch. */
    public void deleteMovie(int movieId) throws SQLException, ClassNotFoundException {
        try (Connection conn = DBContext.getConnection()) {
            conn.setAutoCommit(false);
            try {
                deleteByMovieId(conn, "WatchHistory", movieId);
                deleteByMovieId(conn, "Episode", movieId);
                deleteByMovieId(conn, "Movie_Genre", movieId);
                deleteByMovieId(conn, "Movie", movieId);
                conn.commit();
            } catch (SQLException | RuntimeException e) {
                rollback(conn, e);
                throw e;
            }
        }
    }

    private void rollback(Connection conn, Exception cause) {
        try {
            conn.rollback();
        } catch (SQLException rollbackError) {
            cause.addSuppressed(rollbackError);
        }
    }
}
