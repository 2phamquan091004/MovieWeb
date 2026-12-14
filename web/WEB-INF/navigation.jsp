<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<nav class="nav catalog-nav" aria-label="Danh mục phim">
    <a href="${pageContext.request.contextPath}/home">Trang chủ</a>
    <a href="${pageContext.request.contextPath}/genre?type=new">Phim mới</a>
    <a href="${pageContext.request.contextPath}/genre?type=single">Phim lẻ</a>
    <a href="${pageContext.request.contextPath}/genre?type=series">Phim bộ</a>
    <button type="button" class="genre-picker" aria-haspopup="dialog" aria-controls="genreDialog" aria-expanded="false"><span aria-hidden="true">▶</span> Thể loại phim</button>
    <dialog id="genreDialog" class="genre-panel genre-box" aria-labelledby="genreHeading">
        <div class="genre-heading">
            <h2 id="genreHeading">Thể loại phim</h2>
            <button type="button" aria-label="Đóng" autofocus>×</button>
        </div>
            <c:set var="menuGenres" value="${requestScope.allGenres}"/>
            <c:if test="${empty menuGenres}">
                <jsp:useBean id="navigationDAO" class="dao.GenreDAO"/>
                <c:catch var="genreError"><c:set var="menuGenres" value="${navigationDAO.allGenres}"/></c:catch>
            </c:if>
            <c:if test="${empty menuGenres}">Chưa có thể loại.</c:if>
            <c:forTokens items="representation,release,origin,elements" delims="," var="group">
                <c:if test="${not empty menuGenres}">
                    <div class="genre-row">
                        <strong class="genre-label">${group == 'representation' ? 'Hình thức thể hiện' : group == 'release' ? 'Hình thức công chiếu' : group == 'origin' ? 'Xuất xứ' : 'Yếu tố phim'}</strong>
                        <div class="genre-tags">
                            <c:forEach items="${menuGenres}" var="g">
                                <c:if test="${g.category == group}">
                                    <a class="genre-tag" href="${pageContext.request.contextPath}/genre?id=${g.slug}"><span><c:out value="${g.name}"/></span></a>
                                </c:if>
                            </c:forEach>
                        </div>
                    </div>
                </c:if>
            </c:forTokens>
    </dialog>
</nav>
<script>
(() => {
    const dialog = document.getElementById('genreDialog');
    const trigger = document.querySelector('.genre-picker');
    function positionPopup() {
        if (!dialog.open) return;
        const rect = trigger.getBoundingClientRect();
        const top = rect.bottom + 10;
        const rightLimit = document.documentElement.clientWidth - dialog.offsetWidth - 12;
        dialog.style.left = Math.max(12, Math.min(rect.left, rightLimit)) + 'px';
        dialog.style.top = top + 'px';
        dialog.style.maxHeight = Math.max(0, window.innerHeight - top - 12) + 'px';
    }
    function closePopup() {
        dialog.close();
        trigger.setAttribute('aria-expanded', 'false');
    }
    trigger.addEventListener('click', () => {
        if (dialog.open) return closePopup();
        dialog.show();
        positionPopup();
        trigger.setAttribute('aria-expanded', 'true');
    });
    document.addEventListener('click', event => {
        if (!dialog.open || trigger.contains(event.target)) return;
        if (!dialog.contains(event.target) || event.target.closest('a, button')) closePopup();
    }, true);
    document.addEventListener('keydown', event => {
        if (dialog.open && event.key === 'Escape') {
            closePopup();
            trigger.focus();
        }
    });
    document.addEventListener('focusin', event => {
        if (dialog.open && !dialog.contains(event.target) && event.target !== trigger) closePopup();
    });
    window.addEventListener('resize', positionPopup);
    window.addEventListener('pagehide', closePopup);
})();
</script>