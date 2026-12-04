package model;

/**
 * Đại diện cho một tập phim (phim lẻ có đúng một tập).
 */
public class Episode {

    private int episodeId;
    private int movieId;
    private int episodeNumber;
    private String title;
    private String videoUrl;

    public Episode() {
    }

    public Episode(int episodeId, int movieId, int episodeNumber,
            String title, String videoUrl) {
        this.episodeId = episodeId;
        this.movieId = movieId;
        this.episodeNumber = episodeNumber;
        this.title = title;
        this.videoUrl = videoUrl;
    }

    public int getEpisodeId() {
        return episodeId;
    }

    public void setEpisodeId(int episodeId) {
        this.episodeId = episodeId;
    }

    public int getMovieId() {
        return movieId;
    }

    public void setMovieId(int movieId) {
        this.movieId = movieId;
    }

    public int getEpisodeNumber() {
        return episodeNumber;
    }

    public void setEpisodeNumber(int episodeNumber) {
        this.episodeNumber = episodeNumber;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getVideoUrl() {
        return videoUrl;
    }

    public void setVideoUrl(String videoUrl) {
        this.videoUrl = videoUrl;
    }
}