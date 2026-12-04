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
                                <c:forEach var="m" items="${movies}" end="7">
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

                        <section class="section" id="phim-bo">
                            <div class="section-head">
                                <h2>Phim bộ</h2>
                            </div>
                            <div class="movie-grid">
                                <c:forEach var="m" items="${movies}">
                                    <c:if test="${m.series}">
                                        <a class="movie-card"
                                           href="${pageContext.request.contextPath}/movie?id=${m.movieId}">
                                            <div class="poster">
                                                <img src="${pageContext.request.contextPath}/${m.posterUrl}"
                                                     alt="<c:out value='${m.title}'/>">
                                                <span class="badge">Phim bộ</span>
                                            </div>
                                            <h3 class="movie-title"><c:out value="${m.title}"/></h3>
                                            <span class="movie-year">${m.releaseYear}</span>
                                        </a>
                                    </c:if>
                                </c:forEach>
                            </div>
                        </section>

                        <section class="section" id="phim-le">
                            <div class="section-head">
                                <h2>Phim lẻ</h2>
                            </div>
                            <div class="movie-grid">
                                <c:forEach var="m" items="${movies}">
                                    <c:if test="${!m.series}">
                                        <a class="movie-card"
                                           href="${pageContext.request.contextPath}/movie?id=${m.movieId}">
                                            <div class="poster">
                                                <img src="${pageContext.request.contextPath}/${m.posterUrl}"
                                                     alt="<c:out value='${m.title}'/>">
                                                <span class="badge">Phim lẻ</span>
                                            </div>
                                            <h3 class="movie-title"><c:out value="${m.title}"/></h3>
                                            <span class="movie-year">${m.releaseYear}</span>
                                        </a>
                                    </c:if>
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
                        <c:forEach var="m" items="${movies}" end="5" varStatus="st">
                            <li>
                                <span class="rank">${st.count}</span>
                                <a href="${pageContext.request.contextPath}/movie?id=${m.movieId}">
                                    <c:out value="${m.title}"/>
                                </a>
                            </li>
                        </c:forEach>
                    </ol>
                </div>
                <div class="sidebar-box sidebar-gap">
                    <h3 class="side-title">Thể loại</h3>
                    <ul class="genre-menu">
                        <c:forEach var="g" items="${allGenres}">
                            <li>
                                <a href="${pageContext.request.contextPath}/genre?id=${g.genreId}">
                                    <c:out value="${g.name}"/>
                                </a>
                            </li>
                        </c:forEach>
                    </ul>
                </div>
            </aside>
        </div>

        <footer class="footer">
            <p>&copy; 2026 MovieWeb - Website xem phim trực tuyến</p>
        </footer>
    </body>
</html>