package dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import model.Movie;
import util.DBContext;

public class LibraryDAO {
    // 0 = absent, 1 = saved, 2 = saved and favorite.
    public int getState(int userId, int movieId) throws SQLException, ClassNotFoundException {
        try (Connection connection = DBContext.getConnection();
                PreparedStatement query = connection.prepareStatement(
                        "SELECT IsFavorite FROM MovieLibrary WHERE UserId=? AND MovieId=?")) {
            query.setInt(1, userId);
            query.setInt(2, movieId);
            try (ResultSet rows = query.executeQuery()) {
                return rows.next() ? (rows.getBoolean(1) ? 2 : 1) : 0;
            }
        }
    }

    public void toggle(int userId, int movieId, boolean favorite)
            throws SQLException, ClassNotFoundException {
        try (Connection connection = DBContext.getConnection()) {
            connection.setAutoCommit(false);
            try {
                int state = 0;
                try (PreparedStatement query = connection.prepareStatement(
                        "SELECT IsFavorite FROM MovieLibrary WITH (UPDLOCK,HOLDLOCK) WHERE UserId=? AND MovieId=?")) {
                    query.setInt(1, userId);
                    query.setInt(2, movieId);
                    try (ResultSet rows = query.executeQuery()) {
                        if (rows.next()) {
                            state = rows.getBoolean(1) ? 2 : 1;
                        }
                    }
                }
                String sql;
                if (state == 0) {
                    sql = "INSERT INTO MovieLibrary (UserId,MovieId,IsFavorite) VALUES (?,?,?)";
                } else if (favorite) {
                    sql = "UPDATE MovieLibrary SET IsFavorite=? WHERE UserId=? AND MovieId=?";
                } else {
                    sql = "DELETE FROM MovieLibrary WHERE UserId=? AND MovieId=?";
                }
                try (PreparedStatement change = connection.prepareStatement(sql)) {
                    if (state > 0 && favorite) {
                        change.setBoolean(1, state != 2);
                        change.setInt(2, userId);
                        change.setInt(3, movieId);
                    } else {
                        change.setInt(1, userId);
                        change.setInt(2, movieId);
                        if (state == 0) {
                            change.setBoolean(3, favorite);
                        }
                    }
                    change.executeUpdate();
                }
                connection.commit();
            } catch (SQLException e) {
                connection.rollback();
                throw e;
            }
        }
    }

    public List<Movie> list(int userId, boolean favoritesOnly)
            throws SQLException, ClassNotFoundException {
        List<Movie> movies = new ArrayList<>();
        String sql = "SELECT m.* FROM MovieLibrary l JOIN Movie m ON m.MovieId=l.MovieId "
                + "WHERE l.UserId=? AND m.IsApproved=1 "
                + (favoritesOnly ? "AND l.IsFavorite=1 " : "")
                + "ORDER BY l.SavedAt DESC, m.MovieId DESC";
        try (Connection connection = DBContext.getConnection();
                PreparedStatement query = connection.prepareStatement(sql)) {
            query.setInt(1, userId);
            try (ResultSet rows = query.executeQuery()) {
                while (rows.next()) {
                    movies.add(new Movie(rows.getInt("MovieId"), rows.getString("Title"),
                            rows.getString("Description"), rows.getInt("ReleaseYear"),
                            rows.getString("PosterUrl"), rows.getString("Actors"),
                            rows.getBoolean("IsSeries")));
                }
            }
        }
        return movies;
    }
}
