(() => {
    const next = document.querySelector('.episode-list .episode-btn.active + .episode-btn');
    const dialog = document.getElementById('nextEpisodeDialog');
    if (!next || !dialog) return;

    async function askToContinue() {
        if (document.fullscreenElement) {
            await document.exitFullscreen().catch(() => {});
        }
        if (!dialog.open) dialog.showModal();
    }

    document.getElementById('nextEpisodeYes').addEventListener('click', () => {
        dialog.close();
        window.location.assign(next.href);
    });
    document.getElementById('nextEpisodeNo').addEventListener('click', () => dialog.close());
    window.addEventListener('pagehide', () => dialog.close());

    const video = document.getElementById('moviePlayer');
    if (video) {
        video.addEventListener('ended', askToContinue);
    } else if (document.getElementById('youtubePlayer')) {
        window.onYouTubeIframeAPIReady = () => {
            new YT.Player('youtubePlayer', {
                events: {
                    onStateChange(event) {
                        if (event.data === YT.PlayerState.ENDED) askToContinue();
                    }
                }
            });
        };
        const api = document.createElement('script');
        api.src = 'https://www.youtube.com/iframe_api';
        document.head.appendChild(api);
    }
})();
