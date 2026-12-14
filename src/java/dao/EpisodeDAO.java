package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Episode;
import util.DBContext;

/**
 * Truy vấn dữ liệu tập phim từ cơ sở dữ liệu.
 */
public class EpisodeDAO {
    public String delete(int movieId, int episodeId)
            throws SQLException, ClassNotFoundException {
        try (Connection connection = DBContext.getConnection()) {
            connection.setAutoCommit(false);
            try {
                String url;
                int number;
                try (PreparedStatement select = connection.prepareStatement(
                        "SELECT VideoUrl, EpisodeNumber FROM Episode WITH (UPDLOCK, HOLDLOCK) WHERE MovieId=? AND EpisodeId=?")) {
                    select.setInt(1, movieId);
                    select.setInt(2, episodeId);
                    try (ResultSet rows = select.executeQuery()) {
                        if (!rows.next()) {
                            connection.rollback();
                            return null;
                        }
                        url = rows.getString(1);
                        number = rows.getInt(2);
                    }
                }
                try (PreparedStatement history = connection.prepareStatement(
                        "DELETE FROM WatchHistory WHERE MovieId=? AND EpisodeNumber=?");
                        PreparedStatement episode = connection.prepareStatement(
                        "DELETE FROM Episode WHERE MovieId=? AND EpisodeId=?")) {
                    history.setInt(1, movieId);
                    history.setInt(2, number);
                    history.executeUpdate();
                    episode.setInt(1, movieId);
                    episode.setInt(2, episodeId);
                    episode.executeUpdate();
                }
                try (PreparedStatement references = connection.prepareStatement(
                        "SELECT COUNT(*) FROM Episode WHERE VideoUrl=?")) {
                    references.setString(1, url);
                    try (ResultSet rows = references.executeQuery()) {
                        rows.next();
                        if (rows.getInt(1) > 0) {
                            url = "";
                        }
                    }
                }
                connection.commit();
                return url;
            } catch (SQLException e) {
                connection.rollback();
                throw e;
            }
        }
    }
    public void saveVideo(int movieId, int episodeNumber, String videoUrl, String title)
            throws SQLException, ClassNotFoundException {
        try (Connection connection = DBContext.getConnection()) {
            connection.setAutoCommit(false);
            try {
                String sql = "UPDATE Episode WITH (UPDLOCK, SERIALIZABLE) SET VideoUrl = ?, Title = ? "
                        + "WHERE MovieId = ? AND EpisodeNumber = ?";
                try (PreparedStatement update = connection.prepareStatement(sql)) {
                    update.setString(1, videoUrl);
                    update.setString(2, title);
                    update.setInt(3, movieId);
                    update.setInt(4, episodeNumber);
                    if (update.executeUpdate() == 0) {
                        try (PreparedStatement insert = connection.prepareStatement(
                                "INSERT INTO Episode (MovieId, EpisodeNumber, VideoUrl, Title) VALUES (?, ?, ?, ?)")) {
                            insert.setInt(1, movieId);
                            insert.setInt(2, episodeNumber);
                            insert.setString(3, videoUrl);
                            insert.setString(4, title);
                            insert.executeUpdate();
                        }
                    }
                }
                connection.commit();
            } catch (SQLException e) {
                connection.rollback();
                throw e;
            }
        }
    }


    /**
     * Lấy danh sách tập của một bộ phim, xếp theo số tập tăng dần.
     *
     * @param movieId mã phim
     * @return danh sách tập, rỗng nếu phim chưa có tập nào
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public List<Episode> getEpisodesByMovieId(int movieId)
            throws SQLException, ClassNotFoundException {
        List<Episode> list = new ArrayList<>();
        String sql = "SELECT EpisodeId, MovieId, EpisodeNumber, Title, VideoUrl "
                + "FROM Episode WHERE MovieId = ? ORDER BY EpisodeNumber";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, movieId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new Episode(
                            rs.getInt("EpisodeId"),
                            rs.getInt("MovieId"),
                            rs.getInt("EpisodeNumber"),
                            rs.getString("Title"),
                            rs.getString("VideoUrl")));
                }
            }
        }
        return list;
    }
}