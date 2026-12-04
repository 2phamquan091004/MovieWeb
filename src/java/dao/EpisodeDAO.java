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