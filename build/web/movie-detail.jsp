<%-- 
    Document   : movie-detail
    Created on : Oct 18, 2026, 8:28:12 AM
    Author     : COMPUTER
--%>

<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:if test="${empty movie}"><c:redirect url="/home"/></c:if>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title><c:out value="${movie.title}"/> - MovieWeb</title>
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

        <div class="detail">
            <div class="detail-poster">
                <img src="${pageContext.request.contextPath}/${movie.posterUrl}"
                     alt="<c:out value='${movie.title}'/>">
            </div>
            <div class="detail-info">
                <h1 class="detail-title"><c:out value="${movie.title}"/></h1>
                <p class="detail-meta">
                    <strong>Năm phát hành:</strong> ${movie.releaseYear}
                </p>
                <p class="detail-meta">
                    <strong>Loại phim:</strong> ${movie.series ? 'Phim bộ' : 'Phim lẻ'}
                </p>
                <p class="detail-meta">
                    <strong>Diễn viên:</strong> <c:out value="${movie.actors}"/>
                </p>
                <div class="genre-list">
                    <c:forEach var="g" items="${genres}">
                        <a class="genre-tag"
                           href="${pageContext.request.contextPath}/genre?id=${g.genreId}"><c:out value="${g.name}"/></a>
                    </c:forEach>
                </div>
                <a class="btn-watch"
                   href="${pageContext.request.contextPath}/watch?id=${movie.movieId}">
                    Xem phim
                </a>
                <h3 class="detail-desc-title">Nội dung phim</h3>
                <p class="detail-desc"><c:out value="${movie.description}"/></p>
            </div>
        </div>

        <footer class="footer">
            <p>&copy; 2026 MovieWeb - Website xem phim trực tuyến</p>
        </footer>
    </body>
</html>