<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:if test="${empty sessionScope.loginUser}"><c:redirect url="/login"/></c:if>
    <!DOCTYPE html>
    <html lang="vi">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <title>Thông tin tài khoản - MovieWeb</title>
            <link rel="stylesheet" href="<c:url value='/css/style.css?v=profile-actions1'/>">
    </head>
    <body class="profile-page">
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
        <main class="account-page">
            <h1>Thông tin tài khoản</h1>
            <form id="profileForm" class="profile-form" action="<c:url value='/account/info'/>" method="post">
                <input type="hidden" name="csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                <div class="form-group"><label for="username">Tên người dùng</label>
                    <input id="username" name="username" required minlength="4" maxlength="50" pattern="[A-Za-z0-9_]{4,50}" value="<c:out value='${sessionScope.loginUser.username}'/>"></div>
                <c:if test="${sessionScope.loginUser.role != 'STAFF'}">
                <div class="form-group"><label for="fullName">Họ tên</label>
                    <input id="fullName" name="fullName" required maxlength="50" value="<c:out value='${sessionScope.loginUser.fullName}'/>"></div>
                <div class="form-group"><label for="email">Email</label>
                    <input id="email" name="email" type="email" required maxlength="100" value="<c:out value='${sessionScope.loginUser.email}'/>"></div>
                </c:if>
                <button class="library-button profile-action" type="submit">Lưu thông tin</button>
                <p id="profileStatus" role="status"></p>
            </form>
            <c:if test="${sessionScope.loginUser.role == 'USER'}">
                <button type="button" class="library-button profile-action btn-danger"
                        onclick="document.getElementById('deleteSelfDialog').showModal()">Xóa tài khoản</button>
                <dialog id="deleteSelfDialog" class="resume-dialog" aria-labelledby="deleteSelfTitle">
                    <h2 id="deleteSelfTitle">Xóa tài khoản của bạn?</h2>
                    <p style="margin-top:14px">Bạn sẽ bị đăng xuất và không thể khôi phục tài khoản. Bạn có thể đăng ký tài khoản mới bằng email này.</p>
                    <form class="resume-actions" method="post" action="<c:url value='/account/info'/>" onsubmit="leaving = true">
                        <input type="hidden" name="csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                        <input type="hidden" name="action" value="deleteSelf">
                        <button type="button" autofocus onclick="this.closest('dialog').close()">Hủy</button>
                        <button type="submit" style="background:#c62c3b;color:white">Xóa tài khoản</button>
                    </form>
                </dialog>
            </c:if>
            <dialog id="leaveDialog" class="leave-dialog">
                <p>Bạn có muốn lưu thông tin đã thay đổi ?</p>
                <div class="library-actions">
                    <button id="saveAndLeave" class="library-button" type="button">Có</button>
                    <button id="discardAndLeave" class="library-button" type="button">Không</button>
                </div>
            </dialog>
        </main><script>
            const profile = document.getElementById('profileForm');
            const fields = ['username', 'fullName', 'email'].map(name => profile.elements[name]).filter(Boolean);
            const snapshot = () => JSON.stringify(fields.map(field => field.value));
            let original = snapshot();
            let leaving = false;
            let saving = false;
            let destination = null;
            const dialog = document.getElementById('leaveDialog');
            const status = document.getElementById('profileStatus');
            const dirty = () => snapshot() !== original;
            async function saveProfile() {
                if (saving || !profile.reportValidity())
                    return false;
                saving = true;
                status.textContent = 'Đang lưu...';
                try {
                    const response = await fetch(profile.action, {
                        method: 'POST', body: new URLSearchParams(new FormData(profile)),
                        redirect: 'error'
                    });
                    const message = await response.text();
                    if (!response.ok) {
                        status.textContent = response.status === 400 || response.status === 409
                                ? message : 'Không lưu được. Vui lòng thử lại.';
                        return false;
                    }
                    original = snapshot();
                    status.textContent = message;
                    const summary = document.querySelector('.account-menu summary');
                    const username = fields[0].value.trim();
                    summary.title = username;
                    summary.firstChild.textContent = 'Tài khoản: ' + (Array.from(username).length > 16 ? Array.from(username).slice(0, 16).join('') + '...' : username) + ' ';
                    return true;
                } catch (error) {
                    status.textContent = 'Không lưu được. Kiểm tra kết nối hoặc đăng nhập lại.';
                    return false;
                } finally {
                    saving = false;
                }
            }
            profile.addEventListener('submit', async event => {
                event.preventDefault();
                await saveProfile();
            });
            function leave() {
                leaving = true;
                window.location.assign(destination);
            }
            document.addEventListener('click', event => {
                const link = event.target.closest('a[href]');
                if (!link || !dirty() || link.target === '_blank' || event.ctrlKey || event.metaKey || event.shiftKey)
                    return;
                const url = new URL(link.href);
                if (url.origin !== location.origin)
                    return;
                event.preventDefault();
                destination = link.href;
                dialog.showModal();
            });
            document.addEventListener('submit', event => {
                if (event.target === profile || !dirty())
                    return;
                if (event.target.method.toLowerCase() !== 'get')
                    return;
                event.preventDefault();
                const url = new URL(event.target.action);
                url.search = new URLSearchParams(new FormData(event.target)).toString();
                destination = url.href;
                dialog.showModal();
            });
            document.getElementById('saveAndLeave').addEventListener('click', async () => {
                dialog.close();
                if (await saveProfile())
                    leave();
            });
            document.getElementById('discardAndLeave').addEventListener('click', () => {
                if (saving)
                    return;
                dialog.close();
                leave();
            });
            window.addEventListener('pageshow', event => {
                if (event.persisted) {
                    leaving = true;
                    window.location.reload();
                    return;
                }
                profile.reset();
                original = snapshot();
            });
            window.addEventListener('beforeunload', event => {
                if (dirty() && !leaving) {
                    event.preventDefault();
                    event.returnValue = '';
                }
            });
        </script>
    </body></html>
