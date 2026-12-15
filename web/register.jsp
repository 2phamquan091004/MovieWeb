<%-- 
    Document   : register
    Created on : Oct 18, 2026, 10:03:01 AM
    Author     : COMPUTER
--%>

<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Đăng ký - MovieWeb</title>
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

        <main class="auth-box">
            <h1>Đăng ký tài khoản</h1>

            <c:if test="${param.success == '1'}">
                <div class="form-success">
                    Đăng ký thành công. Bạn có thể đăng nhập ngay bây giờ.
                </div>
            </c:if>
            <c:if test="${not empty error}">
                <div class="form-error"><c:out value="${error}"/></div>
            </c:if>

            <form action="${pageContext.request.contextPath}/register" method="post">
                <div class="form-group">
                    <label for="username">Tên người dùng</label>
                    <input type="text" id="username" name="username" maxlength="50"
                           value="<c:out value='${username}'/>" required>
                </div>
                <div class="form-group">
                    <label for="fullName">Họ và tên</label>
                    <input type="text" id="fullName" name="fullName" maxlength="50"
                           value="<c:out value='${fullName}'/>" required>
                </div>
                <div class="form-group">
                    <label for="email">Email</label>
                    <input type="email" id="email" name="email" maxlength="100"
                           value="<c:out value='${email}'/>" required>
                </div>
                <div class="form-group">
                    <label for="password">Mật khẩu</label>
                    <input type="password" id="password" name="password"
                           maxlength="100" required>
                </div>
                <div class="form-group">
                    <label for="confirmPassword">Nhập lại mật khẩu</label>
                    <input type="password" id="confirmPassword" name="confirmPassword"
                           maxlength="100" required>
                </div>
                <button type="submit" class="btn-submit">Đăng ký</button>
            </form>

            <p class="form-note">
                Đã có tài khoản?
                <a class="account-button" href="${pageContext.request.contextPath}/login">Đăng nhập</a>
            </p>
        </main>

        <footer class="footer">
            <p>&copy; 2026 MovieWeb - Website xem phim trực tuyến</p>
        </footer>
    </body>
</html>