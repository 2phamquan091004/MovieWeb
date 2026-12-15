<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title><c:out value="${heading}"/> - MovieWeb</title>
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

        <div class="${catalog ? 'account-page' : 'layout'}">
            <main>
                <div class="section-head">
                    <h2><c:out value="${heading}"/></h2>
                </div>
                <p class="result-count">${total} phim</p>

                <c:choose>
                    <c:when test="${empty movies}">
                        <p class="empty">Không tìm thấy phim nào.</p>
                    </c:when>
                    <c:otherwise>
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
                    </c:otherwise>
                </c:choose>

                <c:if test="${totalPages > 1}">
                    <div class="pagination">
                        <c:if test="${currentPage > 1}">
                            <a href="<c:out value='${baseUrl}${currentPage - 1}'/>">&laquo;</a>
                        </c:if>
                        <c:forEach var="p" begin="1" end="${totalPages}">
                            <a class="${p == currentPage ? 'active' : ''}"
                               href="<c:out value='${baseUrl}${p}'/>">${p}</a>
                        </c:forEach>
                        <c:if test="${currentPage < totalPages}">
                            <a href="<c:out value='${baseUrl}${currentPage + 1}'/>">&raquo;</a>
                        </c:if>
                    </div>
                </c:if>
            </main>

            <c:if test="${not catalog}"><aside class="sidebar">
                <div class="sidebar-box">
                    <h3 class="side-title">Thể loại</h3>
                    <ul class="genre-menu">
                        <c:forEach var="g" items="${allGenres}">
                            <li>
                                <a href="${pageContext.request.contextPath}/genre?id=${g.slug}">
                                    <c:out value="${g.name}"/>
                                </a>
                            </li>
                        </c:forEach>
                    </ul>
                </div>
            </aside></c:if>
        </div>

        <footer class="footer">
            <p>&copy; 2026 MovieWeb - Website xem phim trực tuyến</p>
        </footer>
    </body>
</html>