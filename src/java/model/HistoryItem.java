package model;

import java.util.Date;

/**
 * Một dòng lịch sử xem: phim, tập xem gần nhất và thời điểm xem.
 */
public class HistoryItem {

    private Movie movie;
    private int episodeNumber;
    private Date watchedAt;

    public HistoryItem() {
    }

    public HistoryItem(Movie movie, int episodeNumber, Date watchedAt) {
        this.movie = movie;
        this.episodeNumber = episodeNumber;
        this.watchedAt = watchedAt;
    }

    public Movie getMovie() {
        return movie;
    }

    public void setMovie(Movie movie) {
        this.movie = movie;
    }

    public int getEpisodeNumber() {
        return episodeNumber;
    }

    public void setEpisodeNumber(int episodeNumber) {
        this.episodeNumber = episodeNumber;
    }

    public Date getWatchedAt() {
        return watchedAt;
    }

    public void setWatchedAt(Date watchedAt) {
        this.watchedAt = watchedAt;
    }
}