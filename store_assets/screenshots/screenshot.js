// Builds one store screenshot frame from ?screen=<slug>&platform=<key>.
// The artboard is always 1080 units wide; it is scaled to the target canvas so
// a single design serves every store size.

(function () {
  const params = new URLSearchParams(location.search);
  const slug = params.get('screen') || window.BBJ_SCREENS[0].slug;
  const platformKey = params.get('platform') || 'ios69';

  const spec = window.BBJ_SCREENS.find((s) => s.slug === slug);
  const platform = window.BBJ_PLATFORMS[platformKey];
  if (!spec) throw new Error('unknown screen: ' + slug);
  if (!platform) throw new Error('unknown platform: ' + platformKey);

  const ART_W = 1080;
  const scale = platform.w / ART_W;
  const artHeight = platform.h / scale;

  const headlineHtml = accentuate(spec.headline, spec.accent);
  const rawPath = `raw/${platform.raw}/${spec.slug}.png`;

  const stage = el('div', 'stage');
  stage.style.width = platform.w + 'px';
  stage.style.height = platform.h + 'px';

  // A 16:9 canvas leaves much less room above the device than a 19.5:9 one.
  const art = el('div', 'art' + (platform.w / platform.h > 0.53 ? ' short' : ''));
  art.style.width = ART_W + 'px';
  art.style.height = artHeight + 'px';
  art.style.transform = `scale(${scale})`;

  art.appendChild(stepField(ART_W, artHeight));
  art.appendChild(el('div', 'bloom'));

  const header = document.createElement('header');
  header.innerHTML = `<h1>${headlineHtml}</h1>` +
    (spec.sub ? `<p class="sub">${escapeHtml(spec.sub)}</p>` : '');
  art.appendChild(header);

  const wrap = el('div', 'device-wrap');
  const device = el('div', 'device');
  if (platform.device) device.style.width = platform.device + 'px';
  const img = document.createElement('img');
  img.src = rawPath;
  img.alt = spec.screen;
  img.onerror = () => device.replaceChildren(placeholder(spec, rawPath));
  device.appendChild(img);
  wrap.appendChild(device);
  art.appendChild(wrap);

  stage.appendChild(art);
  document.body.appendChild(stage);
  document.title = `${spec.slug} · ${platform.label}`;

  function placeholder(spec, path) {
    const box = el('div', 'placeholder');
    box.innerHTML =
      '<div class="tag">capture missing</div>' +
      `<div class="what">${escapeHtml(spec.screen)}</div>` +
      `<div class="run">run: ${escapeHtml(runCommand(spec.run))}</div>` +
      `<div class="state">${escapeHtml(spec.state)}</div>` +
      `<div class="path">${escapeHtml(path)}</div>`;
    return box;
  }

  // The defines each capture run needs. Kept here rather than only in prose so
  // a missing capture tells you exactly how to produce it.
  function runCommand(run) {
    const base = '--dart-define=SCREENSHOT_MODE=true';
    if (run === 'locked') return `${base} --dart-define=SCREENSHOT_LOCKED=true`;
    return base;
  }

  // The mark's own step, enlarged and repeated across the plate at very low
  // contrast — the brand's one shape used as texture. Fixed geometry, no
  // randomness, so re-rendering the set never changes the background.
  function stepField(w, h) {
    const ns = 'http://www.w3.org/2000/svg';
    const svg = document.createElementNS(ns, 'svg');
    svg.setAttribute('class', 'step-field');
    svg.setAttribute('viewBox', `0 0 ${w} ${h}`);
    svg.setAttribute('preserveAspectRatio', 'none');

    // Each band is one step: a long flat run, a riser, then a higher flat run.
    // They march down the plate so the texture reads as ascent, which is the
    // same thing the icon says.
    const rise = 130;
    const gap = h / 7;
    for (let i = 0; i < 8; i++) {
      const y = gap * i + 90;
      const kneeX = w * (0.18 + 0.14 * (i % 3));
      const p = document.createElementNS(ns, 'path');
      p.setAttribute(
        'd',
        `M -40,${y.toFixed(1)} H ${kneeX.toFixed(1)} V ${(y - rise).toFixed(1)} H ${w + 40}`
      );
      p.setAttribute('fill', 'none');
      p.setAttribute('stroke', '#4db6ac');
      p.setAttribute('stroke-opacity', '0.05');
      p.setAttribute('stroke-width', '5');
      p.setAttribute('stroke-linejoin', 'round');
      svg.appendChild(p);
    }
    return svg;
  }

  function accentuate(headline, accent) {
    const at = accent ? headline.indexOf(accent) : -1;
    if (at < 0) {
      if (accent) console.warn(`accent "${accent}" is not in "${headline}"`);
      return escapeHtml(headline);
    }
    return (
      escapeHtml(headline.slice(0, at)) +
      '<em>' +
      escapeHtml(accent) +
      '</em>' +
      escapeHtml(headline.slice(at + accent.length))
    );
  }

  function el(tag, className) {
    const node = document.createElement(tag);
    if (className) node.className = className;
    return node;
  }

  function escapeHtml(s) {
    return String(s).replace(
      /[&<>"']/g,
      (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c])
    );
  }
})();
