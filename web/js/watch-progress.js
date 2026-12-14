(() => {
    const video = document.getElementById('moviePlayer');
    if (!video) return;
    const dialog = document.getElementById('resumeDialog');
    const timeLabel = document.getElementById('resumeTime');
    const key = 'movieweb:progress:' + video.dataset.viewer + ':' + video.dataset.episode;
    let ready = false;
    let awaitingChoice = false;
    let lastWrite = 0;
    let resumeAt = 0;

    function readProgress() {
        try {
            const record = JSON.parse(sessionStorage.getItem(key));
            return record && record.source === video.getAttribute('src')
                && Number.isFinite(record.seconds) && record.seconds > 0 ? record.seconds : 0;
        } catch (error) {
            return 0;
        }
    }

    function writeProgress(force = false) {
        if (!ready || awaitingChoice) return;
        const now = Date.now();
        if (!force && now - lastWrite < 3000) return;
        lastWrite = now;
        try {
            if (video.ended) {
                sessionStorage.removeItem(key);
            } else if (Number.isFinite(video.currentTime)) {
                sessionStorage.setItem(key, JSON.stringify({
                    source: video.getAttribute('src'), seconds: video.currentTime
                }));
            }
        } catch (error) {
            // Playback remains available when browser storage is disabled or full.
        }
    }

    function initialize() {
        if (ready || awaitingChoice) return;
        resumeAt = readProgress();
        if (Number.isFinite(video.duration) && resumeAt >= video.duration) resumeAt = 0;
        if (resumeAt < 1) {
            ready = true;
            return;
        }
        awaitingChoice = true;
        video.pause();
        const total = Math.floor(resumeAt);
        timeLabel.textContent = [Math.floor(total / 3600), Math.floor(total / 60) % 60, total % 60]
            .map(value => String(value).padStart(2, '0')).join(':');
        dialog.showModal();
    }

    function choose(seconds) {
        video.currentTime = seconds;
        awaitingChoice = false;
        ready = true;
        dialog.close();
        writeProgress(true);
        video.play().catch(() => {
            // The player controls remain available if autoplay is blocked.
        });
    }

    document.getElementById('resumeContinue').addEventListener('click', () => choose(resumeAt));
    document.getElementById('resumeRestart').addEventListener('click', () => choose(0));
    dialog.addEventListener('cancel', event => event.preventDefault());
    video.addEventListener('loadedmetadata', initialize);
    video.addEventListener('play', () => {
        if (!ready || awaitingChoice) video.pause();
    });
    video.addEventListener('timeupdate', () => writeProgress());
    video.addEventListener('pause', () => writeProgress(true));
    video.addEventListener('seeked', () => writeProgress(true));
    video.addEventListener('ended', () => writeProgress(true));
    document.addEventListener('visibilitychange', () => {
        if (document.hidden) writeProgress(true);
    });
    window.addEventListener('pagehide', () => writeProgress(true));
    window.addEventListener('pageshow', event => {
        if (event.persisted) {
            ready = false;
            awaitingChoice = false;
            if (dialog.open) dialog.close();
            initialize();
        }
    });
    if (video.readyState >= 1) initialize();
})();
