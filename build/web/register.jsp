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
                    <label for="username">Tên đăng nhập</label>
                    <input type="text" id="username" name="username" maxlength="30"
                           value="<c:out value='${username}'/>" required>
                </div>
                <div class="form-group">
                    <label for="fullName">Họ và tên</label>
                    <input type="text" id="fullName" name="fullName" maxlength="100"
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
                <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
            </p>
        </main>

        <footer class="footer">
            <p>&copy; 2026 MovieWeb - Website xem phim trực tuyến</p>
        </footer>
    </body>
</html>