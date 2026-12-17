(() => {
  const downloadButtons = [...document.querySelectorAll('.download-button')];
  const releaseNote = document.querySelector('#release-note');

  const setDownload = (platform, assetName, release) => {
    const button = document.querySelector(`#download-${platform}`);
    const status = document.querySelector(`#status-${platform}`);
    const asset = release.assets.find((item) => item.name.toLowerCase() === assetName.toLowerCase());
    if (!asset) {
      status.textContent = 'Not included in the latest release';
      return;
    }
    button.href = asset.browser_download_url;
    button.setAttribute('aria-disabled', 'false');
    button.setAttribute('download', '');
    status.textContent = `${release.tag_name || 'Latest release'} · ${(asset.size / 1024 / 1024).toFixed(1)} MB`;
  };

  fetch('./site-config.json', { cache: 'no-store' })
    .then((response) => {
      if (!response.ok) throw new Error('Site configuration is unavailable');
      return response.json();
    })
    .then(async (config) => {
      const repo = typeof config.repository === 'string' ? config.repository.trim() : '';
      if (!/^[\w.-]+\/[\w.-]+$/.test(repo)) return;

      releaseNote.textContent = 'Checking the latest Ventriloquist release…';
      const response = await fetch(`https://api.github.com/repos/${repo}/releases/latest`, {
        headers: { Accept: 'application/vnd.github+json' },
      });
      if (!response.ok) throw new Error('No public release found yet');
      const release = await response.json();
      setDownload('mac-arm64', config.assets.macArm64, release);
      setDownload('mac-intel', config.assets.macIntel, release);
      setDownload('windows', config.assets.windows, release);
      releaseNote.textContent = `Downloads from ${release.tag_name || 'the latest release'} · View the release on GitHub`;
      const link = document.createElement('a');
      link.href = release.html_url;
      link.textContent = 'View the release on GitHub';
      link.target = '_blank';
      link.rel = 'noopener noreferrer';
      releaseNote.replaceChildren(document.createTextNode(`${release.tag_name || 'Latest release'} · `), link);
    })
    .catch(() => {
      downloadButtons.forEach((button) => button.setAttribute('aria-disabled', 'true'));
      releaseNote.textContent = 'Downloads are temporarily unavailable. Please try again later.';
    });
})();
