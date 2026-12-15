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
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=genre-popup-2">
    </head>
    <body>
        <header class="header">
            <div class="header-inner">
                <a class="logo" href="${pageContext.request.contextPath}/home">MovieWeb</a>
                <jsp:include page="/WEB-INF/navigation.jsp"/>
                <form class="search" action="${pageContext.request.contextPath}/search" method="get">
                    <input type="text" name="keyword" placeholder="Tìm kiếm phim...">
                    <button type="submit">Tìm</button>
                    <a class="advanced-search-link" href="${pageContext.request.contextPath}/advanced-search">Nâng cao</a>
                </form>
                <div class="user-box">
                    <c:choose>
                        <c:when test="${not empty sessionScope.loginUser}">
                            <details class="account-menu">
    <summary title="<c:out value='${sessionScope.loginUser.username}'/>">Tài khoản: <c:out value="${sessionScope.loginUser.displayName}"/> <span class="account-arrow" aria-hidden="true">▾</span></summary>
    <nav class="account-dropdown" aria-label="Tài khoản">
        <a href="${pageContext.request.contextPath}/account/info">Thông tin tài khoản</a>
        <a href="${pageContext.request.contextPath}/account/my_film">Hộp phim</a>
        <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
    </nav>
</details>
                            <c:if test="${sessionScope.loginUser.role == 'ADMIN' or sessionScope.loginUser.role == 'STAFF'}">
                                <a class="account-button" href="${pageContext.request.contextPath}/admin">Quản trị</a>
                            </c:if>
                        </c:when>
                        <c:otherwise>
                            <a class="account-button" href="${pageContext.request.contextPath}/login">Đăng nhập</a>
                            <a class="account-button" href="${pageContext.request.contextPath}/register">Đăng ký</a>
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
                        <iframe id="youtubePlayer" src="<c:out value='${currentEpisode.videoUrl}'/>${fn:contains(currentEpisode.videoUrl, '?') ? '&amp;' : '?'}enablejsapi=1"
                                title="<c:out value='${movie.title}'/>"
                                allow="accelerometer; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                                allowfullscreen></iframe>
                    </c:when>
                    <c:otherwise>
                        <video id="moviePlayer" data-viewer="${empty sessionScope.loginUser ? 'guest' : sessionScope.loginUser.userId}" data-episode="${currentEpisode.episodeId}" controls preload="metadata"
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

        <c:if test="${movie.series && currentEpisode.episodeNumber < episodes[fn:length(episodes) - 1].episodeNumber}">
            <dialog id="nextEpisodeDialog" class="resume-dialog" aria-labelledby="nextEpisodeQuestion">
                <h2 id="nextEpisodeQuestion">Xem tập kế tiếp?</h2>
                <div class="resume-actions">
                    <button type="button" id="nextEpisodeYes">Có</button>
                    <button type="button" id="nextEpisodeNo">Không</button>
                </div>
            </dialog>
            <script src="<c:url value='/js/next-episode.js'/>" defer></script>
        </c:if>
        <dialog id="resumeDialog" class="resume-dialog" aria-labelledby="resumeQuestion">
            <p id="resumeQuestion">Trước đó bạn đã xem tới</p>
            <strong id="resumeTime" class="resume-time"></strong>
            <p>Bạn có muốn xem tiếp?</p>
            <div class="resume-actions">
                <button type="button" id="resumeContinue">Xem tiếp</button>
                <button type="button" id="resumeRestart">Từ đầu</button>
            </div>
        </dialog>
        <script src="<c:url value='/js/watch-progress.js'/>" defer></script>
        <footer class="footer">
            <p>&copy; 2026 MovieWeb - Website xem phim trực tuyến</p>
        </footer>
    </body>
</html>
