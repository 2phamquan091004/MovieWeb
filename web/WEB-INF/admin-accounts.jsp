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
        <title>${staffPage ? 'Thêm staff' : 'Quản lí tài khoản'} - MovieWeb</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
        <style>
            .account-deleted td:nth-child(-n+5) { text-decoration: line-through; color: var(--text-muted); }
            .admin-table td:last-child { white-space: nowrap; }
            .staff-form { display:grid; grid-template-columns:repeat(auto-fit,minmax(min(100%,260px),1fr)); gap:16px; align-items:end; padding:20px; margin:16px 0 28px; background:var(--bg-card); border-radius:8px }
            .staff-form .form-group { margin:0 }
            .staff-form .btn-add { border:0; cursor:pointer; font-size:15px }
            .admin h2 { margin-bottom:14px; font-size:21px }
            .actions-menu { width:fit-content }
            .actions-menu summary { cursor:pointer; color:var(--accent) }
            .actions-menu button { display:block; width:100%; text-align:left; margin-top:6px; cursor:pointer }
            .actions-menu button:hover { border-color:var(--accent) }
            .actions-menu[open] { padding:8px; background:var(--bg); border-radius:6px }
        </style>
    </head>
    <body>
        <header class="header">
            <div class="header-inner">
                <a class="logo" href="${pageContext.request.contextPath}/home">MovieWeb</a>
                <nav class="nav">
                    <a href="${pageContext.request.contextPath}/home">Trang chủ</a>

                </nav>
                <div class="user-box">
                    <a class="account-button" href="${pageContext.request.contextPath}/admin">Quản trị</a>
                    <details class="account-menu">
    <summary title="<c:out value='${sessionScope.loginUser.username}'/>">Tài khoản: <c:out value="${sessionScope.loginUser.displayName}"/> <span class="account-arrow" aria-hidden="true">▾</span></summary>
    <nav class="account-dropdown" aria-label="Tài khoản">
        <a href="${pageContext.request.contextPath}/account/info">Thông tin tài khoản</a>
        <a href="${pageContext.request.contextPath}/account/my_film">Hộp phim</a>
        <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
    </nav>
</details>
                </div>
            </div>
        </header>
        <main class="admin">
            <div class="admin-head">
                <h1>${staffPage ? 'Thêm staff' : 'Quản lí tài khoản'}</h1>
                <a class="account-button" href="${pageContext.request.contextPath}/admin">Quay lại quản trị</a>
            </div>
            <c:set var="isAdmin" value="${sessionScope.loginUser.role == 'ADMIN'}"/>
            <c:if test="${not empty error}"><p class="form-error" role="alert"><c:out value="${error}"/></p></c:if>
            <c:if test="${param.msg == 'changePassword'}"><p class="form-success" role="status">Đã đổi mật khẩu staff.</p></c:if>
            <c:if test="${param.msg == 'invalidPassword'}"><p class="form-error" role="alert">Mật khẩu phải từ 6 đến 100 ký tự.</p></c:if>
            <c:if test="${param.msg == 'created'}"><p class="form-success" role="status">Đã tạo tài khoản staff.</p></c:if>
            <c:if test="${param.msg == 'disable'}"><p class="form-success" role="status">Đã vô hiệu hóa tài khoản.</p></c:if>
            <c:if test="${param.msg == 'delete'}"><p class="form-success" role="status">Đã xóa tài khoản.</p></c:if>
            <c:if test="${param.msg == 'stop'}"><p class="form-success" role="status">Đã dừng tài khoản.</p></c:if>
            <c:if test="${param.msg == 'resume'}"><p class="form-success" role="status">Đã kích hoạt lại tài khoản.</p></c:if>
            <c:if test="${param.msg == 'ban'}"><p class="form-success" role="status">Đã cấm tài khoản.</p></c:if>
            <c:if test="${param.msg == 'unban'}"><p class="form-success" role="status">Đã hủy cấm tài khoản.</p></c:if>
            <c:if test="${param.msg == 'missing'}"><p class="form-error" role="alert">Tài khoản không tồn tại hoặc trạng thái đã thay đổi.</p></c:if>
            <c:if test="${staffPage}">
                <form class="staff-form" action="${pageContext.request.contextPath}/admin/staff" method="post">
                    <input type="hidden" name="csrf" value="${sessionScope.csrfToken}">
                    <div class="form-group">
                        <label for="username">Tên người dùng</label>
                        <input id="username" name="username" required pattern="[A-Za-z0-9_]{4,50}" title="4–50 chữ cái không dấu, số hoặc dấu gạch dưới" value="<c:out value='${username}'/>">
                    </div>
                    <div class="form-group">
                        <label for="password">Mật khẩu</label>
                        <input type="text" id="password" name="password" autocomplete="off" spellcheck="false" autocapitalize="none" required minlength="6" maxlength="100">
                    </div>
                    <button class="btn-add" type="submit">Tạo tài khoản staff</button>
                </form>
                <h2>Danh sách staff</h2>
            </c:if>
            <div class="table-wrap">
                <table class="admin-table">
                    <thead>
                        <tr><th>ID</th><th>Tên người dùng</th><c:if test="${not staffPage}"><th>Gmail đăng ký</th></c:if><th>Ngày tạo</th><th>Role</th><th>Trạng thái</th><th>Thao tác</th></tr>
                    </thead>
                    <tbody>
                        <c:if test="${staffPage and empty accounts}"><tr><td colspan="6">Chưa có tài khoản staff.</td></tr></c:if>
                        <c:forEach var="account" items="${accounts}">
                            <tr class="${account.accountStatus == 'DELETED' ? 'account-deleted' : ''}">
                                <td>${account.userId}</td>
                                <td><c:out value="${account.username}"/></td>
                                <c:if test="${not staffPage}"><td><c:out value="${account.email}" default="—"/></td></c:if>
                                <td><fmt:formatDate value="${account.createdAt}" pattern="dd/MM/yyyy HH:mm"/></td>
                                <td><c:out value="${account.role}"/></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${account.accountStatus == 'DELETED'}"><span style="color:var(--text-muted)">Đã xóa</span></c:when>
                                        <c:when test="${account.accountStatus == 'BANNED'}"><span style="color:var(--accent)">${account.role == 'STAFF' ? 'Đã dừng tài khoản' : 'Bị cấm'}</span></c:when>
                                        <c:when test="${account.accountStatus == 'DISABLED'}"><span style="color:#ff6262">Đã vô hiệu hóa</span></c:when>
                                        <c:otherwise><span class="status-approved">Đang hoạt động</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${account.accountStatus == 'DELETED'}">—</c:when>
                                        <c:when test="${account.userId == sessionScope.loginUser.userId}">
                                            <span class="status-approved">Đang đăng nhập</span>
                                        </c:when>
                                        <c:when test="${account.accountStatus == 'DISABLED' or (not isAdmin and (account.role != 'USER' or account.accountStatus != 'ACTIVE'))}">—</c:when>
                                        <c:otherwise>
                                            <details class="actions-menu" name="accountActions">
                                                <summary class="btn-small">Thao tác ▾</summary>
                                                <c:if test="${isAdmin and account.role == 'STAFF'}">
                                                    <button type="button" class="btn-small" data-staff-id="${account.userId}" data-name="<c:out value='${account.username}'/>" aria-haspopup="dialog">Đổi mật khẩu</button>
                                                </c:if>
                                                <form method="post" action="${pageContext.request.contextPath}/admin/account_manager">
                                                    <input type="hidden" name="csrf" value="${sessionScope.csrfToken}">
                                                    <input type="hidden" name="from" value="${staffPage ? 'staff' : 'accounts'}">
                                                    <input type="hidden" name="id" value="${account.userId}">
                                                    <c:choose>
                                                        <c:when test="${account.role == 'STAFF'}">
                                                            <button type="submit" class="btn-small" name="action" value="${account.accountStatus == 'BANNED' ? 'resume' : 'stop'}">${account.accountStatus == 'BANNED' ? 'Kích hoạt lại' : 'Dừng'}</button>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <button type="submit" class="btn-small" name="action" value="${account.accountStatus == 'BANNED' ? 'unban' : 'ban'}">${account.accountStatus == 'BANNED' ? 'Hủy cấm' : 'Cấm'}</button>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </form>
                                                <c:if test="${isAdmin}">
                                                    <c:if test="${account.role != 'STAFF' and not empty account.email}">
                                                        <button type="button" class="btn-small btn-danger" data-action="disable" data-account-id="${account.userId}" data-name="<c:out value='${account.username}'/>">Vô hiệu hóa</button>
                                                    </c:if>
                                                    <button type="button" class="btn-small btn-danger" data-action="delete" data-role="${account.role}" data-account-id="${account.userId}" data-name="<c:out value='${account.username}'/>">Xóa</button>
                                                </c:if>
                                            </details>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </main>
        <c:if test="${isAdmin}">
        <dialog id="staffPassword" class="resume-dialog" aria-labelledby="passwordTitle">
            <h2 id="passwordTitle" style="overflow-wrap:anywhere">Đổi mật khẩu cho <span id="staffName"></span></h2>
            <form method="post" action="${pageContext.request.contextPath}/admin/account_manager">
                <input type="hidden" name="csrf" value="${sessionScope.csrfToken}">
                <input type="hidden" name="id" id="staffId">
                <input type="hidden" name="from" value="${staffPage ? 'staff' : 'accounts'}">
                <input type="hidden" name="action" value="changePassword">
                <div class="form-group" style="margin-top:20px;text-align:left">
                    <label for="newPassword">Mật khẩu mới (6–100 ký tự)</label>
                    <input id="newPassword" name="newPassword" type="text" required minlength="6" maxlength="100"
                           autocomplete="off" spellcheck="false" autocapitalize="none" autofocus>
                </div>
                <p style="color:var(--text-muted)">Staff sẽ cần đăng nhập lại bằng mật khẩu mới.</p>
                <div class="resume-actions">
                    <button type="button" id="cancelPassword">Hủy</button>
                    <button type="submit" style="background:var(--accent);color:#111;font-weight:bold">Lưu mật khẩu</button>
                </div>
            </form>
        </dialog>
        <dialog id="deleteAccount" class="resume-dialog" aria-labelledby="deleteTitle" aria-describedby="deleteWarning">
            <h2 id="deleteTitle" style="overflow-wrap:anywhere"></h2>
            <p id="deleteWarning" style="margin-top:14px;color:var(--text-muted)"></p>
            <form class="resume-actions" method="post" action="${pageContext.request.contextPath}/admin/account_manager">
                <input type="hidden" name="csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                <input type="hidden" name="id" id="deleteId">
                <input type="hidden" name="from" value="${staffPage ? 'staff' : 'accounts'}">
                <input type="hidden" name="action" id="confirmAction">
                <button type="button" id="cancelDelete" autofocus>Hủy</button>
                <button type="submit" style="background:#c62c3b;color:white;font-weight:bold">Xóa</button>
            </form>
        </dialog>
        <script>
            const passwordDialog = document.getElementById('staffPassword');
            document.querySelectorAll('[data-staff-id]').forEach(button => {
                button.addEventListener('click', () => {
                    document.getElementById('staffId').value = button.dataset.staffId;
                    document.getElementById('staffName').textContent = button.dataset.name;
                    passwordDialog.showModal();
                });
            });
            document.getElementById('cancelPassword').addEventListener('click', () => passwordDialog.close());
            passwordDialog.addEventListener('close', () => {
                document.getElementById('staffId').value = '';
                document.getElementById('newPassword').value = '';
            });
            const dialog = document.getElementById('deleteAccount');
            const deleteId = document.getElementById('deleteId');
            document.querySelectorAll('[data-account-id]').forEach(button => {
                button.addEventListener('click', () => {
                    deleteId.value = button.dataset.accountId;
                    const disable = button.dataset.action === 'disable';
                    document.getElementById('confirmAction').value = button.dataset.action;
                    document.getElementById('deleteTitle').textContent = button.textContent + ' tài khoản ' + button.dataset.name + '?';
                    document.getElementById('deleteWarning').textContent = disable
                        ? 'Tài khoản sẽ bị khóa vĩnh viễn. Email này không thể dùng để đăng ký lại.'
                        : button.dataset.role === 'STAFF' ? 'Tài khoản staff đã xóa không thể khôi phục.'
                        : 'Tài khoản không thể khôi phục. Email có thể dùng để đăng ký tài khoản mới.';
                    dialog.querySelector('[type="submit"]').textContent = button.textContent;
                    dialog.showModal();
                });
            });
            document.getElementById('cancelDelete').addEventListener('click', () => dialog.close());
            dialog.addEventListener('close', () => { deleteId.value = ''; });
            dialog.querySelector('form').addEventListener('submit', event => {
                if (!dialog.open || !deleteId.value) event.preventDefault();
                else event.currentTarget.querySelector('[type="submit"]').disabled = true;
            });
        </script>
        </c:if>
        <script>
            window.addEventListener('pageshow', event => {
                if (event.persisted) location.reload();
            });
        </script>
    </body>
</html>
