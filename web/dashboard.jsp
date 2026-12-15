<%-- 
    Document   : dashboard
    Created on : Nov 4, 2026, 8:34:16 AM
    Author     : COMPUTER
--%>

<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Quản trị - MovieWeb</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=dashboard3">
    </head>
    <body>
        <header class="header">
            <div class="header-inner">
                <a class="logo" href="${pageContext.request.contextPath}/home">MovieWeb</a>
                <nav class="nav">
                    <a href="${pageContext.request.contextPath}/home">Trang chủ</a>

                </nav>
                <div class="user-box">
                    <details class="account-menu">
    <summary title="<c:out value='${sessionScope.loginUser.username}'/>">Tài khoản: <c:out value="${sessionScope.loginUser.displayName}"/> <span class="account-arrow" aria-hidden="true">▾</span></summary>
    <nav class="account-dropdown" aria-label="Tài khoản">
        <a href="${pageContext.request.contextPath}/account/info">Thông tin tài khoản</a>
        <a href="${pageContext.request.contextPath}/account/my_film">Hộp phim</a>
        <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
    </nav>
</details>
                    <a class="account-button" href="${pageContext.request.contextPath}/admin">Quản trị</a>
                </div>
            </div>
        </header>

        <main class="admin">
            <div class="admin-head dashboard-head">
                <div class="dashboard-title">
                    <h1>Quản trị</h1>
                    <a class="btn-add" href="${pageContext.request.contextPath}/admin/movie">+ Thêm phim</a>
                </div>
                <div class="admin-actions">
                    <c:if test="${sessionScope.loginUser.role == 'ADMIN'}">
                        <a class="btn-add" href="${pageContext.request.contextPath}/admin/staff">Thêm staff</a>
                    </c:if>
                    <a class="btn-add" href="${pageContext.request.contextPath}/admin/account_manager">Quản lí tài khoản</a>
                </div>
            </div>

            <c:if test="${param.msg == 'saved'}">
                <div class="form-success">Đã lưu phim.</div>
            </c:if>
            <c:if test="${param.msg == 'deleted'}">
                <div class="form-success">Đã xóa phim.</div>
            </c:if>
            <c:if test="${param.msg == 'approved'}">
                <div class="form-success">Đã duyệt phim.</div>
            </c:if>
            <c:if test="${param.msg == 'unapproved'}">
                <div class="form-success">Đã ẩn phim khỏi trang chủ.</div>
            </c:if>
            <div class="stat-grid">
                <div class="stat-card">
                    <div class="stat-label">Tổng số phim</div>
                    <div class="stat-value"><fmt:formatNumber value="${totalMovies}"/></div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Tổng lượt xem</div>
                    <div class="stat-value"><fmt:formatNumber value="${totalViews}"/></div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Tài khoản</div>
                    <div class="stat-value"><fmt:formatNumber value="${totalUsers}"/></div>
                </div>
            </div>

            <div class="table-wrap">
                <table class="admin-table">
                    <thead>
                        <tr>
                            <th>#</th>
                            <th>Poster</th>
                            <th>Tên phim</th>
                            <th>Loại</th>
                            <th>Năm</th>
                            <th>Lượt xem</th>
                            <th>Trạng thái</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="m" items="${movies}" varStatus="st">
                            <tr>
                                <td>${st.count}</td>
                                <td>
                                    <img class="thumb"
                                         src="${pageContext.request.contextPath}/${m.posterUrl}" alt="">
                                </td>
                                <td><c:out value="${m.title}"/></td>
                                <td>${m.series ? 'Phim bộ' : 'Phim lẻ'}</td>
                                <td>${m.releaseYear}</td>
                                <td><fmt:formatNumber value="${m.viewCount}"/></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${m.approved}">
                                            <span class="status-approved">Đã duyệt</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="status-pending">Chờ duyệt</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <div class="admin-actions">
                                        <a class="btn-small"
                                           href="${pageContext.request.contextPath}/admin/movie?id=${m.movieId}">Sửa</a>
                                        <c:if test="${sessionScope.loginUser.role == 'ADMIN'}">
                                        <form class="inline-form"
                                              action="${pageContext.request.contextPath}/admin/movie"
                                              method="post"
                                              onsubmit="return confirm('Xóa phim này? Thao tác không thể hoàn tác.');">
                                            <input type="hidden" name="csrf" value="${sessionScope.csrfToken}">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="id" value="${m.movieId}">
                                            <button type="submit" class="btn-small btn-danger">Xóa</button>
                                        </form>
                                        </c:if>
                                            <form class="inline-form"
                                                  action="${pageContext.request.contextPath}/admin/movie"
                                                  method="post">
                                                <input type="hidden" name="csrf" value="${sessionScope.csrfToken}">
                                                <input type="hidden" name="action" value="${m.approved ? 'unapprove' : 'approve'}">
                                                <input type="hidden" name="id" value="${m.movieId}">
                                                <button type="submit" class="btn-small">${m.approved ? 'Ẩn' : 'Duyệt'}</button>
                                            </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </main>

        <footer class="footer">
            <p>&copy; 2026 MovieWeb - Website xem phim trực tuyến</p>
        </footer>
    </body>
</html>
