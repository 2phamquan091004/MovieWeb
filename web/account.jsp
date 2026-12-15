<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:if test="${empty sessionScope.loginUser}"><c:redirect url="/login"/></c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Hộp phim - MovieWeb</title>
<link rel="stylesheet" href="<c:url value='/css/style.css?v=genre-popup-2'/>">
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
<main class="account-page">
<section id="saved" class="section"><h2>Tủ phim</h2><c:if test="${empty savedMovies}"><p class="empty">Chưa có phim trong mục này.</p></c:if><div class="movie-grid"><c:forEach var="movie" items="${savedMovies}"><a class="movie-card" href="${pageContext.request.contextPath}/movie?id=${movie.movieId}">
<div class="poster"><img src="${pageContext.request.contextPath}/<c:out value='${movie.posterUrl}'/>" alt="<c:out value='${movie.title}'/>"></div>
<h3 class="movie-title"><c:out value="${movie.title}"/></h3>
<span class="movie-year">${movie.releaseYear}</span>
</a>
</c:forEach></div></section><section id="favorites" class="section"><h2>Phim yêu thích</h2><c:if test="${empty favoriteMovies}"><p class="empty">Chưa có phim trong mục này.</p></c:if><div class="movie-grid"><c:forEach var="movie" items="${favoriteMovies}"><a class="movie-card" href="${pageContext.request.contextPath}/movie?id=${movie.movieId}">
<div class="poster"><img src="${pageContext.request.contextPath}/<c:out value='${movie.posterUrl}'/>" alt="<c:out value='${movie.title}'/>"></div>
<h3 class="movie-title"><c:out value="${movie.title}"/></h3>
<span class="movie-year">${movie.releaseYear}</span>
</a>
</c:forEach></div></section><section id="history" class="section">
    <h2>Lịch sử xem</h2>
    <c:if test="${empty historyList}">
        <p class="empty">Bạn chưa xem phim nào.</p>
    </c:if>
    <div class="movie-grid">
        <c:forEach var="item" items="${historyList}">
            <a class="movie-card" href="${pageContext.request.contextPath}/watch?id=${item.movie.movieId}&amp;ep=${item.episodeNumber}">
                <div class="poster">
                    <img src="${pageContext.request.contextPath}/<c:out value='${item.movie.posterUrl}'/>"
                         alt="<c:out value='${item.movie.title}'/>">
                    <span class="badge">Tập ${item.episodeNumber}</span>
                </div>
                <h3 class="movie-title"><c:out value="${item.movie.title}"/></h3>
                <span class="movie-year">Xem lúc <fmt:formatDate value="${item.watchedAt}" pattern="dd/MM/yyyy HH:mm"/></span>
            </a>
        </c:forEach>
    </div>
</section>
</main><script>
window.addEventListener('pageshow', event => {
    if (event.persisted) window.location.reload();
});
</script>
</body></html>