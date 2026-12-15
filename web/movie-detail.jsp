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
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=rating-1">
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
                <p class="detail-meta"><strong>Nhà sản xuất:</strong> <c:out value="${empty movie.producer ? 'Chưa cập nhật' : movie.producer}"/></p>
                <p class="detail-meta"><strong>Trạng thái:</strong> <c:out value="${movie.releaseStatusLabel}"/></p>
                <p class="detail-meta">
                    <strong>Diễn viên:</strong> <c:out value="${movie.actors}"/>
                </p>
                <div class="genre-list">
                    <c:forEach var="g" items="${genres}">
                        <a class="genre-tag"
                           href="${pageContext.request.contextPath}/genre?id=${g.slug}"><c:out value="${g.name}"/></a>
                    </c:forEach>
                </div>
                <div class="movie-detail-actions">
                <a class="btn-watch"
                   href="${pageContext.request.contextPath}/watch?id=${movie.movieId}">
                    Xem phim
                </a>
                <form class="library-actions" action="<c:url value='/library'/>" method="post">
                    <input type="hidden" name="id" value="${movie.movieId}">
                    <input type="hidden" name="csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                    <button class="library-button" name="action" value="save" aria-pressed="${saved}"><span class="save-label"><span class="save-label-size" aria-hidden="true">Đã lưu</span><span class="save-label-text">${saved ? 'Đã lưu' : 'Lưu'}</span></span><span class="save-icon ${saved ? 'is-saved' : ''}" aria-hidden="true"></span></button>
                    <button class="library-button ${favorite ? 'is-favorite' : ''}" name="action" value="favorite" aria-pressed="${favorite}">Yêu thích</button>
                </form>
                </div>
                <div class="rating-bar">
                    <span class="rating-stars" aria-hidden="true">★★★★★<span style="width:${averageStars * 20}%">★★★★★</span></span>
                    <c:choose>
                        <c:when test="${voteCount > 0}"><span><strong>${averageStars}/5</strong> · ${voteCount} lượt bình chọn</span></c:when>
                        <c:otherwise><span>Chưa có đánh giá</span></c:otherwise>
                    </c:choose>
                    <button type="button" class="library-button" aria-haspopup="dialog"
                            onclick="document.getElementById('voteDialog').showModal()">Vote</button>
                    <c:if test="${myStars > 0}"><small>Bạn đã chọn ${myStars} sao</small></c:if>
                </div>
                <dialog id="voteDialog" class="resume-dialog" aria-labelledby="voteTitle">
                    <h2 id="voteTitle">Đánh giá phim</h2>
                    <p><c:out value="${movie.title}"/></p>
                    <c:choose>
                        <c:when test="${not empty sessionScope.loginUser}">
                            <form method="post" action="<c:url value='/movie'/>" class="vote-options">
                                <input type="hidden" name="id" value="${movie.movieId}">
                                <input type="hidden" name="csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                                <c:forEach begin="1" end="5" var="star">
                                    <button type="submit" name="stars" value="${star}" aria-label="${star} sao"
                                            aria-pressed="${myStars == star}" class="${star <= myStars ? 'lit' : ''}">★</button>
                                </c:forEach>
                            </form>
                            <script>
                                const votes = document.querySelector('.vote-options');
                                function previewStars() {
                                    const current = votes.querySelector('button:hover')
                                            || votes.querySelector('button:focus-visible');
                                    votes.classList.toggle('preview', !!current);
                                    for (const star of votes.querySelectorAll('button')) {
                                        star.classList.toggle('current', star === current);
                                    }
                                }
                                for (const event of ['mouseover', 'mouseout', 'focusin', 'focusout']) {
                                    votes.addEventListener(event, previewStars);
                                }
                            </script>
                            <p>Chọn từ 1 đến 5 sao để bình chọn.</p>
                        </c:when>
                        <c:otherwise>
                            <p><a href="<c:url value='/login'/>">Đăng nhập</a> để bình chọn.</p>
                        </c:otherwise>
                    </c:choose>
                    <form method="dialog"><button class="library-button">Đóng</button></form>
                </dialog>
                <h3 class="detail-desc-title">Nội dung phim</h3>
                <p class="detail-desc"><c:out value="${movie.description}"/></p>
            </div>
        </div>

        <footer class="footer">
            <p>&copy; 2026 MovieWeb - Website xem phim trực tuyến</p>
        </footer>
    </body>
</html>
