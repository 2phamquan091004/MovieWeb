package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Phát video từ thư mục ngoài project, hỗ trợ tua (HTTP Range).
 */
@WebServlet(name = "VideoServlet", urlPatterns = {"/videos/*"})
public class VideoServlet extends HttpServlet {

    static final Path UPLOAD_DIR = Path.of(System.getProperty("catalina.base"), "movieweb-videos");
    private static final Path VIDEO_DIR
            = Paths.get("C:/MovieVideos").toAbsolutePath().normalize();
    private static final Pattern NAME_PATTERN
            = Pattern.compile("^/[A-Za-z0-9._-]+\\.(mp4|mkv|webm)$");
    private static final Pattern RANGE_PATTERN
            = Pattern.compile("^bytes=(\\d{0,18})-(\\d{0,18})$");
    private static final int BUFFER_SIZE = 64 * 1024;

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        String name = request.getPathInfo();
        if (name == null || !NAME_PATTERN.matcher(name).matches()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        Path file = VIDEO_DIR.resolve(name.substring(1)).normalize();
        if (!Files.isRegularFile(file)) {
            file = UPLOAD_DIR.resolve(name.substring(1)).normalize();
        }
        if (!Files.isRegularFile(file)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        long length = Files.size(file);
        String rangeHeader = request.getHeader("Range");
        long[] range = parseRange(rangeHeader, length);
        if (range == null) {
            response.setHeader("Content-Range", "bytes */" + length);
            response.sendError(
                    HttpServletResponse.SC_REQUESTED_RANGE_NOT_SATISFIABLE);
            return;
        }
        long start = range[0];
        long end = range[1];
        response.setContentType(name.endsWith(".webm") ? "video/webm" : name.endsWith(".mkv") ? "video/x-matroska" : "video/mp4");
        response.setHeader("Accept-Ranges", "bytes");
        if (rangeHeader != null) {
            response.setStatus(HttpServletResponse.SC_PARTIAL_CONTENT);
            response.setHeader("Content-Range",
                    "bytes " + start + "-" + end + "/" + length);
        }
        response.setContentLengthLong(end - start + 1);
        stream(file, start, end - start + 1, response.getOutputStream());
    }

    /**
     * Đọc tiêu đề Range của trình duyệt.
     *
     * @param header giá trị tiêu đề Range, có thể null
     * @param length kích thước file
     * @return mảng {vị trí đầu, vị trí cuối}, hoặc null nếu Range không hợp lệ
     */
    private long[] parseRange(String header, long length) {
        if (header == null) {
            return new long[]{0, length - 1};
        }
        Matcher matcher = RANGE_PATTERN.matcher(header.trim());
        if (!matcher.matches()) {
            return null;
        }
        String startText = matcher.group(1);
        String endText = matcher.group(2);
        if (startText.isEmpty() && endText.isEmpty()) {
            return null;
        }
        long start;
        long end = length - 1;
        if (startText.isEmpty()) {
            start = Math.max(0, length - Long.parseLong(endText));
        } else {
            start = Long.parseLong(startText);
            if (!endText.isEmpty()) {
                end = Math.min(Long.parseLong(endText), length - 1);
            }
        }
        if (start >= length || start > end) {
            return null;
        }
        return new long[]{start, end};
    }

    /**
     * Gửi một đoạn của file cho trình duyệt. Lỗi ghi do trình duyệt ngắt
     * kết nối (ví dụ khi người xem tua video) được bỏ qua.
     *
     * @param file đường dẫn file video
     * @param start vị trí byte bắt đầu
     * @param count số byte cần gửi
     * @param out luồng ghi phản hồi
     */
    private void stream(Path file, long start, long count, OutputStream out) {
        byte[] buffer = new byte[BUFFER_SIZE];
        long remaining = count;
        try (InputStream in = Files.newInputStream(file)) {
            in.skipNBytes(start);
            while (remaining > 0) {
                int read = in.read(buffer, 0, (int) Math.min(buffer.length, remaining));
                if (read == -1) {
                    break;
                }
                out.write(buffer, 0, read);
                remaining -= read;
            }
        } catch (IOException e) {
            return;
        }
    }
}