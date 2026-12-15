<%-- 
    Document   : history
    Created on : Oct 18, 2026, 12:59:22 PM
    Author     : COMPUTER
--%>

<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:if test="${empty sessionScope.loginUser}"><c:redirect url="/login"/></c:if>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Lịch sử xem - MovieWeb</title>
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

        <main class="history">
            <div class="section-head">
                <h2>Lịch sử xem</h2>
            </div>

            <c:choose>
                <c:when test="${empty historyList}">
                    <p class="empty">Bạn chưa xem phim nào.</p>
                </c:when>
                <c:otherwise>
                    <div class="movie-grid">
                        <c:forEach var="item" items="${historyList}">
                            <a class="movie-card"
                               href="${pageContext.request.contextPath}/watch?id=${item.movie.movieId}&ep=${item.episodeNumber}">
                                <div class="poster">
                                    <img src="${pageContext.request.contextPath}/${item.movie.posterUrl}"
                                         alt="<c:out value='${item.movie.title}'/>">
                                    <span class="badge">
                                        <c:choose>
                                            <c:when test="${item.movie.series}">Tập ${item.episodeNumber}</c:when>
                                            <c:otherwise>Phim lẻ</c:otherwise>
                                        </c:choose>
                                    </span>
                                </div>
                                <h3 class="movie-title"><c:out value="${item.movie.title}"/></h3>
                                <span class="movie-year">
                                    Xem lúc <fmt:formatDate value="${item.watchedAt}" pattern="dd/MM/yyyy HH:mm"/>
                                </span>
                            </a>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </main>

        <footer class="footer">
            <p>&copy; 2026 MovieWeb - Website xem phim trực tuyến</p>
        </footer>
    </body>
</html>