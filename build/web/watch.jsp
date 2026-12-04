<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<c:if test="${empty currentEpisode}"><c:redirect url="/home"/></c:if>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Xem <c:out value="${movie.title}"/> - MovieWeb</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    </head>
    <body>
        <header class="header">
            <div class="header-inner">
                <a class="logo" href="${pageContext.request.contextPath}/home">MovieWeb</a>
                <nav class="nav">
                    <a href="${pageContext.request.contextPath}/home">Trang chủ</a>
                    <a href="${pageContext.request.contextPath}/home#phim-moi">Phim Mới</a>
                    <a href="${pageContext.request.contextPath}/home#phim-le">Phim Lẻ</a>
                    <a href="${pageContext.request.contextPath}/home#phim-bo">Phim Bộ</a>
                </nav>
                <form class="search" action="${pageContext.request.contextPath}/search" method="get">
                    <input type="text" name="keyword" placeholder="Tìm kiếm phim...">
                    <button type="submit">Tìm</button>
                </form>
                <div class="user-box">
                    <c:choose>
                        <c:when test="${not empty sessionScope.loginUser}">
                            <span class="user-name"><c:out value="${sessionScope.loginUser.fullName}"/></span>
                            <a href="${pageContext.request.contextPath}/history">Lịch sử xem</a>
                            <c:if test="${sessionScope.loginUser.role == 'ADMIN'}">
                                <a href="${pageContext.request.contextPath}/admin">Quản trị</a>
                            </c:if>
                            <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
                            <a class="btn-register" href="${pageContext.request.contextPath}/register">Đăng ký</a>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </header>

        <c:choose>
            <c:when test="${fn:startsWith(currentEpisode.videoUrl, 'http')}">
                <c:set var="videoSrc" value="${currentEpisode.videoUrl}"/>
            </c:when>
            <c:otherwise>
                <c:set var="videoSrc" value="${pageContext.request.contextPath}/${currentEpisode.videoUrl}"/>
            </c:otherwise>
        </c:choose>

        <main class="watch">
            <div class="player">
                <c:choose>
                    <c:when test="${fn:contains(currentEpisode.videoUrl, 'youtube.com/embed/')}">
                        <iframe src="<c:out value='${currentEpisode.videoUrl}'/>"
                                title="<c:out value='${movie.title}'/>"
                                allow="accelerometer; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                                allowfullscreen></iframe>
                    </c:when>
                    <c:otherwise>
                        <video controls preload="metadata"
                               poster="${pageContext.request.contextPath}/${movie.posterUrl}"
                               src="<c:out value='${videoSrc}'/>">
                            Trình duyệt của bạn không hỗ trợ phát video.
                        </video>
                    </c:otherwise>
                </c:choose>
            </div>

            <h1 class="watch-title">
                <c:out value="${movie.title}"/>
                <c:if test="${movie.series}">
                    - <c:out value="${currentEpisode.title}"/>
                </c:if>
            </h1>
            <a class="back-link"
               href="${pageContext.request.contextPath}/movie?id=${movie.movieId}">
                &laquo; Thông tin phim
            </a>

            <c:if test="${movie.series}">
                <h3 class="detail-desc-title">Danh sách tập</h3>
                <div class="episode-list">
                    <c:forEach var="ep" items="${episodes}">
                        <a class="episode-btn ${ep.episodeNumber == currentEpisode.episodeNumber ? 'active' : ''}"
                           href="${pageContext.request.contextPath}/watch?id=${movie.movieId}&ep=${ep.episodeNumber}">
                            ${ep.episodeNumber}
                        </a>
                    </c:forEach>
                </div>
            </c:if>
        </main>

        <footer class="footer">
            <p>&copy; 2026 MovieWeb - Website xem phim trực tuyến</p>
        </footer>
    </body>
</html>