package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.HistoryItem;
import model.Movie;
import util.DBContext;

/**
 * Truy vấn và ghi lịch sử xem phim của người dùng.
 */
public class HistoryDAO {

    /**
     * Ghi lại lần xem gần nhất: cập nhật nếu đã có, chưa có thì thêm mới.
     *
     * @param userId mã người dùng
     * @param movieId mã phim
     * @param episodeNumber số tập đang xem
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public void saveWatch(int userId, int movieId, int episodeNumber)
            throws SQLException, ClassNotFoundException {
        String updateSql = "UPDATE WatchHistory SET EpisodeNumber = ?, "
                + "WatchedAt = GETDATE() WHERE UserId = ? AND MovieId = ?";
        String insertSql = "INSERT INTO WatchHistory (UserId, MovieId, "
                + "EpisodeNumber) VALUES (?, ?, ?)";
        try (Connection conn = DBContext.getConnection()) {
            int updated;
            try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setInt(1, episodeNumber);
                ps.setInt(2, userId);
                ps.setInt(3, movieId);
                updated = ps.executeUpdate();
            }
            if (updated == 0) {
                try (PreparedStatement ps = conn.prepareStatement(insertSql)) {
                    ps.setInt(1, userId);
                    ps.setInt(2, movieId);
                    ps.setInt(3, episodeNumber);
                    ps.executeUpdate();
                }
            }
        }
    }

    /**
     * Lấy tối đa 50 phim xem gần nhất của một người dùng.
     *
     * @param userId mã người dùng
     * @return danh sách lịch sử, phim xem gần nhất xếp trước
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public List<HistoryItem> getHistory(int userId)
            throws SQLException, ClassNotFoundException {
        List<HistoryItem> list = new ArrayList<>();
        String sql = "SELECT TOP 50 m.MovieId, m.Title, m.Description, "
                + "m.ReleaseYear, m.PosterUrl, m.Actors, m.IsSeries, "
                + "h.EpisodeNumber, h.WatchedAt "
                + "FROM WatchHistory h JOIN Movie m ON m.MovieId = h.MovieId "
                + "WHERE h.UserId = ? ORDER BY h.WatchedAt DESC";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Movie movie = new Movie(
                            rs.getInt("MovieId"),
                            rs.getString("Title"),
                            rs.getString("Description"),
                            rs.getInt("ReleaseYear"),
                            rs.getString("PosterUrl"),
                            rs.getString("Actors"),
                            rs.getBoolean("IsSeries"));
                    list.add(new HistoryItem(movie,
                            rs.getInt("EpisodeNumber"),
                            rs.getTimestamp("WatchedAt")));
                }
            }
        }
        return list;
    }
}