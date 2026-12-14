package model;

/**
 * Đại diện cho một bộ phim trong cơ sở dữ liệu.
 */
public class Movie {

    private int movieId;
    private String title;
    private String producer = "";
    private String releaseStatus = "airing";

    public String getProducer() { return producer; }
    public void setProducer(String producer) { this.producer = producer; }
    public String getReleaseStatus() { return releaseStatus; }
    public void setReleaseStatus(String releaseStatus) { this.releaseStatus = releaseStatus; }
    public String getReleaseStatusLabel() {
        return switch (releaseStatus) {
            case "upcoming" -> "Chưa công chiếu";
            case "completed" -> "Đã hoàn thành";
            default -> "Đang công chiếu";
        };
    }
    private String description;
    private int releaseYear;
    private String posterUrl;
    private String actors;
    private boolean series;
    private int viewCount;
    private boolean approved;

    public boolean isApproved() {
        return approved;
    }

    public void setApproved(boolean approved) {
        this.approved = approved;
    }

    public Movie() {
    }

    public Movie(int movieId, String title, String description,
            int releaseYear, String posterUrl, String actors, boolean series) {
        this.movieId = movieId;
        this.title = title;
        this.description = description;
        this.releaseYear = releaseYear;
        this.posterUrl = posterUrl;
        this.actors = actors;
        this.series = series;
    }

    public int getMovieId() {
        return movieId;
    }

    public void setMovieId(int movieId) {
        this.movieId = movieId;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public int getReleaseYear() {
        return releaseYear;
    }

    public void setReleaseYear(int releaseYear) {
        this.releaseYear = releaseYear;
    }

    public String getPosterUrl() {
        return posterUrl;
    }

    public void setPosterUrl(String posterUrl) {
        this.posterUrl = posterUrl;
    }

    public String getActors() {
        return actors;
    }

    public void setActors(String actors) {
        this.actors = actors;
    }

    public boolean isSeries() {
        return series;
    }

    public void setSeries(boolean series) {
        this.series = series;
    }

    public int getViewCount() {
        return viewCount;
    }

    public void setViewCount(int viewCount) {
        this.viewCount = viewCount;
    }
}
