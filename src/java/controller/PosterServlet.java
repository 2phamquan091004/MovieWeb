package controller;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

@WebServlet("/posters/*")
public class PosterServlet extends HttpServlet {
    static final Path DIRECTORY = Path.of(System.getProperty("catalina.base"), "movieweb-posters");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String name = request.getPathInfo();
        if (name == null || !name.matches("/[a-f0-9-]{36}\\.(png|webp)")) {
            response.sendError(404);
            return;
        }
        Path file = DIRECTORY.resolve(name.substring(1));
        if (!Files.isRegularFile(file)) {
            response.sendError(404);
            return;
        }
        response.setContentType(name.endsWith(".webp") ? "image/webp" : "image/png");
        response.setContentLengthLong(Files.size(file));
        Files.copy(file, response.getOutputStream());
    }
}
