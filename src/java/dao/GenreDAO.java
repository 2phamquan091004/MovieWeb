package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Genre;
import util.DBContext;

/**
 * Truy vấn dữ liệu thể loại từ cơ sở dữ liệu.
 */
public class GenreDAO {

    /**
     * Lấy danh sách thể loại của một bộ phim.
     *
     * @param movieId mã phim
     * @return danh sách thể loại, rỗng nếu phim chưa có thể loại
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public List<Genre> getGenresByMovieId(int movieId)
            throws SQLException, ClassNotFoundException {
        List<Genre> list = new ArrayList<>();
        String sql = "SELECT g.GenreId, g.Name, g.Category FROM Genre g "
                + "JOIN Movie_Genre mg ON g.GenreId = mg.GenreId "
                + "WHERE mg.MovieId = ? ORDER BY g.Name";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, movieId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Genre genre = new Genre(rs.getInt("GenreId"), rs.getString("Name"));
                    genre.setCategory(rs.getString("Category"));
                    list.add(genre);
                }
            }
        }
        return list;
    }
    
        /**
     * Lấy toàn bộ thể loại, xếp theo tên.
     *
     * @return danh sách thể loại
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public List<Genre> getAllGenres()
            throws SQLException, ClassNotFoundException {
        List<Genre> list = new ArrayList<>();
        String sql = "SELECT GenreId, Name, Category FROM Genre WHERE NOT (Category = 'elements' AND Name = N'Khác') ORDER BY GenreId";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Genre genre = new Genre(rs.getInt("GenreId"), rs.getString("Name"));
                genre.setCategory(rs.getString("Category"));
                list.add(genre);
            }
        }
        return list;
    }

    /**
     * Lấy một thể loại theo mã.
     *
     * @param genreId mã thể loại
     * @return thể loại tìm được, hoặc null nếu không tồn tại
     * @throws SQLException nếu truy vấn lỗi
     * @throws ClassNotFoundException nếu thiếu driver JDBC
     */
    public Genre getGenreById(int genreId)
            throws SQLException, ClassNotFoundException {
        String sql = "SELECT GenreId, Name FROM Genre WHERE GenreId = ?";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, genreId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new Genre(rs.getInt("GenreId"), rs.getString("Name"));
                }
            }
        }
        return null;
    }
}
