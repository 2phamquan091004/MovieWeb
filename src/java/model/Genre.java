package model;

import java.text.Normalizer;
import java.util.Locale;

/**
 * Đại diện cho một thể loại phim.
 */
public class Genre {

    private int genreId;
    private String name;
    private String category = "elements";
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public Genre() {
    }

    public Genre(int genreId, String name) {
        this.genreId = genreId;
        this.name = name;
    }

    public int getGenreId() {
        return genreId;
    }

    public void setGenreId(int genreId) {
        this.genreId = genreId;
    }

    public String getName() {
        return name;
    }

    public String getSlug() {
        String slug = Normalizer.normalize(name.toLowerCase(Locale.ROOT), Normalizer.Form.NFD)
                .replaceAll("\\p{M}+", "").replace('đ', 'd')
                .replaceAll("[^a-z0-9]+", "_").replaceAll("^_|_$", "");
        if (!"khac".equals(slug)) return slug;
        return switch (category) {
            case "representation" -> "hinh_thuc_the_hien_khac";
            case "release" -> "hinh_thuc_cong_chieu_khac";
            case "origin" -> "xuat_xu_khac";
            default -> "yeu_to_phim_khac";
        };
    }

    public void setName(String name) {
        this.name = name;
    }
}
