<%-- 
    Document   : error-404
    Created on : Oct 18, 2026, 9:28:36 AM
    Author     : COMPUTER
--%>

<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Không tìm thấy trang - MovieWeb</title>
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

        <main class="error-box">
            <h1 class="error-code">404</h1>
            <h2>Không tìm thấy trang hoặc phim bạn cần</h2>
            <p>Đường dẫn có thể bị sai hoặc phim đã được gỡ.</p>
            <a class="btn-watch" href="${pageContext.request.contextPath}/home">Về trang chủ</a>
        </main>

        <footer class="footer">
            <p>&copy; 2026 MovieWeb - Website xem phim trực tuyến</p>
        </footer>
    </body>
</html>