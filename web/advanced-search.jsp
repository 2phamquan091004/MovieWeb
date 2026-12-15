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

        <div class="account-page">
            <main>
                <div class="section-head">
                    <h2><c:out value="${heading}"/></h2>
                </div>
                <form class="advanced-search-form" method="get" action="<c:url value='/advanced-search'/>">
                    <div class="advanced-fields">
                        <div class="form-group"><label for="keyword">Tên phim</label><input id="keyword" name="keyword" value="<c:out value='${filters.keyword}'/>"></div>
                        <div class="form-group"><label for="producer">Nhà sản xuất</label><input id="producer" name="producer" value="<c:out value='${filters.producer}'/>"></div>
                        <div class="form-group"><label for="year">Năm phát hành</label><input id="year" name="year" type="number" min="1900" max="9999" value="<c:out value='${filters.year}'/>"></div>
                        <div class="form-group"><label for="type">Loại phim</label><select id="type" name="type">
                            <option value="">Tất cả</option>
                            <option value="single" ${filters.type == 'single' ? 'selected' : ''}>Phim lẻ</option>
                            <option value="series" ${filters.type == 'series' ? 'selected' : ''}>Phim bộ</option>
                        </select></div>
                        <div class="form-group"><label for="status">Trạng thái</label><select id="status" name="status">
                            <option value="">Tất cả</option>
                            <option value="upcoming" ${filters.status == 'upcoming' ? 'selected' : ''}>Chưa công chiếu</option>
                            <option value="airing" ${filters.status == 'airing' ? 'selected' : ''}>Đang công chiếu</option>
                            <option value="completed" ${filters.status == 'completed' ? 'selected' : ''}>Đã hoàn thành</option>
                        </select></div><div class="form-group"><label for="representation">Hình thức thể hiện</label>
<select id="representation" name="representation"><option value="">Tất cả</option>
<c:forEach var="g" items="${allGenres}"><c:if test="${g.category == 'representation'}">
<option value="${g.genreId}" ${selectedGenreIds.contains(g.genreId) ? 'selected' : ''}><c:out value="${g.name}"/></option>
</c:if></c:forEach></select></div><div class="form-group"><label for="release">Hình thức công chiếu</label>
<select id="release" name="release"><option value="">Tất cả</option>
<c:forEach var="g" items="${allGenres}"><c:if test="${g.category == 'release'}">
<option value="${g.genreId}" ${selectedGenreIds.contains(g.genreId) ? 'selected' : ''}><c:out value="${g.name}"/></option>
</c:if></c:forEach></select></div><div class="form-group"><label for="origin">Xuất xứ</label>
<select id="origin" name="origin"><option value="">Tất cả</option>
<c:forEach var="g" items="${allGenres}"><c:if test="${g.category == 'origin'}">
<option value="${g.genreId}" ${selectedGenreIds.contains(g.genreId) ? 'selected' : ''}><c:out value="${g.name}"/></option>
</c:if></c:forEach></select></div>                    </div>
                    <fieldset class="genre-box"><legend>Yếu tố phim</legend>
                        <p class="filter-hint">Kết quả phải có đủ các yếu tố đã chọn.</p>
                        <div class="genre-tags">
                        <c:forEach var="g" items="${allGenres}"><c:if test="${g.category == 'elements'}">
                            <label class="genre-tag"><input type="checkbox" name="elements" value="${g.genreId}" ${selectedGenreIds.contains(g.genreId) ? 'checked' : ''}><span><c:out value="${g.name}"/></span></label>
                        </c:if></c:forEach>
                        </div>
                    </fieldset>
                    <div class="library-actions">
                        <button type="submit" class="library-button">Tìm kiếm</button>
                        <a class="library-button" href="<c:url value='/advanced-search'/>">Xóa bộ lọc</a>
                    </div>
                </form>
                <c:if test="${not empty error}"><p class="form-error" role="alert"><c:out value="${error}"/></p></c:if>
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


        </div>

        <footer class="footer">
            <p>&copy; 2026 MovieWeb - Website xem phim trực tuyến</p>
        </footer>
    </body>
</html>