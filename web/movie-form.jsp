<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${movie.movieId > 0 ? 'Chỉnh sửa phim' : 'Thêm phim'} - MovieWeb</title>
    <link rel="stylesheet" href="<c:url value='/css/style.css'/>">
</head>
<body>
    <main class="admin">
        <div class="admin-head">
            <h1>${movie.movieId > 0 ? 'Chỉnh sửa phim' : 'Thêm phim'}</h1>
            <a href="<c:url value='/admin'/>">Quay lại quản trị</a>
        </div>
        <c:if test="${not empty error}">
            <div class="form-error" role="alert"><c:out value="${error}"/></div>
        </c:if>
        <form class="movie-edit-form" enctype="multipart/form-data" method="post" action="<c:url value='/admin/movie'/>">
            <input type="hidden" name="csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
            <c:if test="${movie.movieId > 0}">
                <input type="hidden" name="id" value="${movie.movieId}">
            </c:if>
            <div class="form-group">
                <label for="title">Tên phim</label>
                <input id="title" name="title" required maxlength="200" value="<c:out value='${movie.title}'/>">
            </div>
            <div class="form-group">
                <label for="description">Mô tả</label>
                <textarea id="description" name="description" rows="4"><c:out value="${movie.description}"/></textarea>
            </div>
            <div class="form-group">
                <label for="releaseYear">Năm phát hành</label>
                <input id="releaseYear" name="releaseYear" type="number" min="1900" required
                       value="${movie.releaseYear > 0 ? movie.releaseYear : ''}">
            </div>
            <div class="form-group">
                <c:if test="${not empty movie.posterUrl}">
                    <c:set var="posterLink" value="${pageContext.request.contextPath}/${movie.posterUrl}"/>
                    <c:if test="${fn:startsWith(movie.posterUrl, 'https://') or fn:startsWith(movie.posterUrl, 'http://')}">
                        <c:set var="posterLink" value="${movie.posterUrl}"/>
                    </c:if>
                    <p>Poster hiện tại</p>
                    <img src="<c:out value='${posterLink}'/>" alt="Poster hiện tại"
                         style="display:block;max-width:180px;max-height:260px;object-fit:contain;margin-bottom:12px">
                </c:if>
                <label for="poster">Chọn ảnh poster mới</label>
                <div class="poster-upload-row">
                    <input id="poster" name="poster" type="file" accept="image/jpeg,image/png,image/webp">
                    <details class="poster-info">
                        <summary aria-label="Thông tin về ảnh poster">ⓘ</summary>
                        <p>Chọn ảnh JPG, PNG hoặc WebP, tối đa 5 MB. Khi sửa phim, để trống để giữ ảnh hiện tại.</p>
                    </details>
                </div>
            </div>
            <div class="form-group">
                <label for="actors">Diễn viên</label>
                <input id="actors" name="actors" value="<c:out value='${movie.actors}'/>">
            </div>
            <div class="form-group">
                <label for="isSeries">Hình thức công chiếu</label>
                <div class="poster-upload-row">
                <select id="isSeries" name="isSeries" aria-describedby="seriesHint">
                    <option value="false" ${not movie.series ? 'selected' : ''}>Phim lẻ</option>
                    <option value="true" ${movie.series ? 'selected' : ''}>Phim bộ</option>
                </select>
                <input type="hidden" id="lockedSeries" name="isSeries" value="true" disabled>
                                <details class="poster-info" id="seriesInfo" hidden>
                    <summary aria-label="Thông tin về hình thức công chiếu">ⓘ</summary>
                    <p id="seriesHint"></p>
                </details>
                </div>
            </div>
            <div class="form-group">
                <label for="producer">Nhà sản xuất</label>
                <input id="producer" name="producer" maxlength="200" value="<c:out value='${movie.producer}'/>">
            </div>
            <div class="form-group">
                <label for="releaseStatus">Trạng thái</label>
                <select id="releaseStatus" name="releaseStatus" required>
                    <option value="upcoming" ${movie.releaseStatus == 'upcoming' ? 'selected' : ''}>Chưa công chiếu</option>
                    <option value="airing" ${movie.releaseStatus == 'airing' ? 'selected' : ''}>Đang công chiếu</option>
                    <option value="completed" ${movie.releaseStatus == 'completed' ? 'selected' : ''}>Đã hoàn thành</option>
                </select>
            </div>
            <div class="form-group">
                <c:if test="${not empty episodes}">
                    <p>Video đã lưu</p>
                    <ul>
                        <c:forEach var="episode" items="${episodes}">
                            <c:set var="videoLink" value="${pageContext.request.contextPath}/${episode.videoUrl}"/>
                            <c:if test="${fn:startsWith(episode.videoUrl, 'https://') or fn:startsWith(episode.videoUrl, 'http://')}">
                                <c:set var="videoLink" value="${episode.videoUrl}"/>
                            </c:if>
                            <li style="margin-bottom:12px">
                                Tập ${episode.episodeNumber}
                                <c:if test="${not empty episode.title}"> — <c:out value="${episode.title}"/></c:if>
                                <a href="<c:out value='${videoLink}'/>" target="_blank" rel="noopener">Mở video</a>
                                <button type="submit" form="episodeForm${episode.episodeId}" name="action" value="deleteEpisode"
                                        onclick="return confirm('Xóa video của tập này?');">Xóa video</button>
                                <small style="display:block;overflow-wrap:anywhere"><c:out value="${episode.videoUrl}"/></small>
                            </li>
                        </c:forEach>
                    </ul>
                </c:if>
                <label for="video">Chọn file phim mới</label>
                <div class="poster-upload-row">
                    <input id="video" name="video" type="file" multiple accept=".mkv,.mp4,.webm">
                    <details class="poster-info">
                        <summary aria-label="Thông tin về file phim">ⓘ</summary>
                        <p>MKV, MP4 hoặc WebM, tối đa 10 GB mỗi file. Để trống để giữ video hiện tại. Khả năng phát MKV phụ thuộc trình duyệt và codec.</p>
                    </details>
                </div>
                <label for="episodeNumber">Số tập bắt đầu</label>
                <div class="poster-upload-row">
                    <input id="episodeNumber" name="episodeNumber" type="number" min="1" value="1">
                    <details class="poster-info">
                        <summary aria-label="Thông tin về số tập">ⓘ</summary>
                        <p>Phim lẻ dùng tập 1. Chọn số tập đã có để thay video của tập đó.</p>
                    </details>
                </div>
            </div>
            <div id="selectedVideos"></div>
            <fieldset class="genre-box"><legend>Thể loại</legend>
                <div class="genre-row">
                    <span class="genre-label">Hình thức thể hiện</span>
                    <div class="genre-tags">
                    <c:forEach var="genre" items="${allGenres}">
                        <c:if test="${genre.category == 'representation'}">
                            <label class="genre-tag">
                                <input type="radio" name="genre_representation" value="${genre.genreId}"
                                       ${selectedGenreIds.contains(genre.genreId) ? 'checked' : ''}>
                                <span><c:out value="${genre.name}"/></span>
                            </label>
                        </c:if>
                    </c:forEach>
                    </div>
                </div>                <div class="genre-row">
                    <span class="genre-label">Hình thức công chiếu</span>
                    <div class="genre-tags">
                    <c:forEach var="genre" items="${allGenres}">
                        <c:if test="${genre.category == 'release'}">
                            <label class="genre-tag">
                                <input type="radio" name="genre_release" value="${genre.genreId}" data-series="${genre.name == 'Phim dài tập'}"
                                       ${selectedGenreIds.contains(genre.genreId) ? 'checked' : ''}>
                                <span><c:out value="${genre.name}"/></span>
                            </label>
                        </c:if>
                    </c:forEach>
                    </div>
                </div>                <div class="genre-row">
                    <span class="genre-label">Xuất xứ</span>
                    <div class="genre-tags">
                    <c:forEach var="genre" items="${allGenres}">
                        <c:if test="${genre.category == 'origin'}">
                            <label class="genre-tag">
                                <input type="radio" name="genre_origin" value="${genre.genreId}"
                                       ${selectedGenreIds.contains(genre.genreId) ? 'checked' : ''}>
                                <span><c:out value="${genre.name}"/></span>
                            </label>
                        </c:if>
                    </c:forEach>
                    </div>
                </div>                <div class="genre-row">
                    <span class="genre-label">Yếu tố phim</span>
                    <div class="genre-tags">
                    <c:forEach var="genre" items="${allGenres}">
                        <c:if test="${genre.category == 'elements'}">
                            <label class="genre-tag">
                                <input type="checkbox" name="genreIds" value="${genre.genreId}"
                                       ${selectedGenreIds.contains(genre.genreId) ? 'checked' : ''}>
                                <span><c:out value="${genre.name}"/></span>
                            </label>
                        </c:if>
                    </c:forEach>
                    </div>
                </div>            </fieldset>
            <p><button type="submit" class="btn-submit">Lưu phim</button></p>
        </form>
        <c:forEach var="episode" items="${episodes}">
            <form id="episodeForm${episode.episodeId}" method="post" action="<c:url value='/admin/movie'/>">
                <input type="hidden" name="csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                <input type="hidden" name="id" value="${movie.movieId}">
                <input type="hidden" name="episodeId" value="${episode.episodeId}">
            </form>
        </c:forEach>
    </main>
<script>
const series = document.getElementById('isSeries');
const releaseStatus = document.getElementById('releaseStatus');
const videos = document.getElementById('video');
const lockedSeries = document.getElementById('lockedSeries');
const seriesHint = document.getElementById('seriesHint');
function updateReleaseOptions() {
    const longSeries = document.querySelector('input[name="genre_release"]:checked')?.dataset.series === 'true';
    const multipleVideos = videos.files.length >= 2;
    const locked = longSeries || multipleVideos;
    if (locked) series.value = 'true';
    series.disabled = locked;
    lockedSeries.disabled = !locked;
    const seriesInfo = document.getElementById('seriesInfo');
    seriesInfo.hidden = !locked;
    if (!locked) seriesInfo.open = false;
    seriesHint.textContent = longSeries
        ? 'Phim dài tập luôn có hình thức công chiếu là Phim bộ.'
        : 'Chọn từ 2 file phim trở lên sẽ chuyển thành Phim bộ.';
    const upcoming = releaseStatus.querySelector('[value="upcoming"]');
    const isSeries = series.value === 'true';
    upcoming.hidden = !isSeries;
    upcoming.disabled = !isSeries;
    if (!isSeries && releaseStatus.value === 'upcoming') releaseStatus.value = 'airing';
}
series.addEventListener('change', updateReleaseOptions);
document.querySelectorAll('input[name="genre_release"]').forEach(input => {
    input.addEventListener('change', updateReleaseOptions);
});
window.addEventListener('pageshow', updateReleaseOptions);
updateReleaseOptions();
function renderSelectedVideos() {
    updateReleaseOptions();
    videos.setCustomValidity('');
    const list = document.getElementById('selectedVideos');
    list.replaceChildren();
    Array.from(videos.files).forEach((file, index) => {
        if (file.size > 10 * 1024 * 1024 * 1024) {
            videos.setCustomValidity('Mỗi file tối đa 10 GB.');
        }
        const row = document.createElement('div');
        row.className = 'form-group';
        const name = document.createElement('span');
        name.textContent = file.name + ' ';
        const remove = document.createElement('button');
        remove.type = 'button';
        remove.textContent = 'Xóa file';
        remove.addEventListener('click', () => {
            const remaining = new DataTransfer();
            Array.from(videos.files).forEach((item, itemIndex) => {
                if (itemIndex !== index) remaining.items.add(item);
            });
            videos.files = remaining.files;
            renderSelectedVideos();
        });
        row.append(name, remove);
        list.append(row);
    });
}
videos.addEventListener('change', renderSelectedVideos);
</script>
</body>
</html>
