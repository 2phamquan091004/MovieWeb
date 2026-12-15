<%--
    Document   : home
    Created on : Oct 18, 2026, 8:10:16 AM
    Author     : COMPUTER
--%>

<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Trang chủ - MovieWeb</title>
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

        <div class="layout">
            <main>
                <c:choose>
                    <c:when test="${empty movies}">
                        <p class="empty">Chưa có phim nào.</p>
                    </c:when>
                    <c:otherwise>
                        <section class="section" id="phim-moi">
                            <div class="section-head">
                                <h2>Phim mới</h2>
                            </div>
                            <div class="movie-grid">
                                <c:forEach var="m" items="${movies}" end="6">
                                    <a class="movie-card"
                                       href="${pageContext.request.contextPath}/movie?id=${m.movieId}">
                                        <div class="poster">
                                            <img src="${pageContext.request.contextPath}/${m.posterUrl}"
                                                 alt="<c:out value='${m.title}'/>">
                                            <span class="badge">${m.series ? 'Phim bộ' : 'Phim lẻ'}</span>
                                        </div>
                                        <h3 class="movie-title"><c:out value="${m.title}"/></h3>
                                        <span class="movie-year">${m.releaseYear}</span>
                                    </a>
                                </c:forEach>
                            </div>
                        </section>

                        <section class="section" id="tat-ca-phim">
                            <div class="section-head">
                                <h2>Tất cả phim</h2>
                            </div>
                            <div class="movie-grid">
                                <c:forEach var="m" items="${movies}">

                                        <a class="movie-card"
                                           href="${pageContext.request.contextPath}/movie?id=${m.movieId}">
                                            <div class="poster">
                                                <img src="${pageContext.request.contextPath}/${m.posterUrl}"
                                                     alt="<c:out value='${m.title}'/>">
                                                <span class="badge">${m.series ? 'Phim bộ' : 'Phim lẻ'}</span>
                                            </div>
                                            <h3 class="movie-title"><c:out value="${m.title}"/></h3>
                                            <span class="movie-year">${m.releaseYear}</span>
                                        </a>

                                </c:forEach>
                            </div>
                        </section>
                    </c:otherwise>
                </c:choose>
            </main>
            <aside class="sidebar">
                <div class="sidebar-box">
                    <h3 class="side-title">Phim mới nhất</h3>
                    <ol class="top-list">
                        <c:forEach var="m" items="${movies}" end="6" varStatus="st">
                            <li>
                                <span class="rank">${st.count}</span>
                                <a href="${pageContext.request.contextPath}/movie?id=${m.movieId}"><c:out value="${m.title}"/></a>
                            </li>
                        </c:forEach>
                    </ol>
                    <c:if test="${empty movies}"><p class="empty">Chưa có phim nào.</p></c:if>
                </div>
                <div class="sidebar-box sidebar-gap" id="most-viewed">
                    <h3 class="side-title">Được xem nhiều nhất</h3>
                    <ol class="top-list">
                        <c:forEach var="m" items="${mostViewedMovies}" varStatus="st">
                            <li>
                                <span class="rank">${st.count}</span>
                                <a href="${pageContext.request.contextPath}/movie?id=${m.movieId}"><c:out value="${m.title}"/></a>
                            </li>
                        </c:forEach>
                    </ol>
                    <c:if test="${empty mostViewedMovies}"><p class="empty">Chưa có phim nào.</p></c:if>
                </div>
            </aside>
        </div>

        <footer class="footer">
            <p>&copy; 2026 MovieWeb - Website xem phim trực tuyến</p>
        </footer>
    </body>
</html>