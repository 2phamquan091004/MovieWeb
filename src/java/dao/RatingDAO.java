package dao;

import java.sql.SQLException;
import util.DBContext;

public class RatingDAO {
    public record Summary(int count, double average, int mine) {}

    public Summary summary(int movieId, int userId) throws SQLException, ClassNotFoundException {
        String sql = "SELECT COUNT(*), AVG(CAST(Stars AS float)), "
                + "MAX(CASE WHEN UserId = ? THEN Stars END) FROM dbo.MovieRating WHERE MovieId = ?";
        try (var connection = DBContext.getConnection();
             var query = connection.prepareStatement(sql)) {
            query.setInt(1, userId);
            query.setInt(2, movieId);
            try (var rows = query.executeQuery()) {
                rows.next();
                return new Summary(rows.getInt(1), rows.getDouble(2), rows.getInt(3));
            }
        }
    }

    public boolean vote(int movieId, int userId, int stars) throws SQLException, ClassNotFoundException {
        String sql = "MERGE dbo.MovieRating WITH (HOLDLOCK) AS r "
                + "USING (SELECT MovieId, ? AS UserId FROM dbo.Movie WHERE MovieId=? AND IsApproved=1) AS m "
                + "ON r.MovieId=m.MovieId AND r.UserId=m.UserId "
                + "WHEN MATCHED THEN UPDATE SET Stars=? "
                + "WHEN NOT MATCHED THEN INSERT (MovieId,UserId,Stars) VALUES (m.MovieId,m.UserId,?);";
        try (var connection = DBContext.getConnection();
             var query = connection.prepareStatement(sql)) {
            query.setInt(1, userId);
            query.setInt(2, movieId);
            query.setInt(3, stars);
            query.setInt(4, stars);
            return query.executeUpdate() == 1;
        }
    }
}
