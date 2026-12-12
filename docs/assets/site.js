(() => {
  // Icons: Lucide (https://lucide.dev, ISC license), inlined so the site
  // loads nothing from other servers.
  const ICONS = {
    menu: '<line x1="4" x2="20" y1="12" y2="12"/><line x1="4" x2="20" y1="6" y2="6"/><line x1="4" x2="20" y1="18" y2="18"/>',
    x: '<path d="M18 6 6 18"/><path d="m6 6 12 12"/>',
    sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2v2"/><path d="M12 20v2"/><path d="m4.93 4.93 1.41 1.41"/><path d="m17.66 17.66 1.41 1.41"/><path d="M2 12h2"/><path d="M20 12h2"/><path d="m6.34 17.66-1.41 1.41"/><path d="m19.07 4.93-1.41 1.41"/>',
    moon: '<path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"/>',
    search: '<circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/>',
    github: '<path d="M15 22v-4a4.8 4.8 0 0 0-1-3.5c3 0 6-2 6-5.5.08-1.25-.27-2.48-1-3.5.28-1.15.28-2.35 0-3.5 0 0-1 0-3 1.5-2.64-.5-5.36-.5-8 0C6 2 5 2 5 2c-.3 1.15-.3 2.35 0 3.5A5.403 5.403 0 0 0 4 9c0 3.5 3 5.5 6 5.5-.39.49-.68 1.05-.85 1.65-.17.6-.22 1.23-.15 1.85v4"/><path d="M9 18c-4.51 2-5-2-7-2"/>',
    copy: '<rect width="14" height="14" x="8" y="8" rx="2" ry="2"/><path d="M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2"/>',
    check: '<path d="M20 6 9 17l-5-5"/>',
    arrowRight: '<path d="M5 12h14"/><path d="m12 5 7 7-7 7"/>',
    arrowUp: '<path d="m5 12 7-7 7 7"/><path d="M12 19V5"/>',
    info: '<circle cx="12" cy="12" r="10"/><path d="M12 16v-4"/><path d="M12 8h.01"/>',
    bookOpen: '<path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/>',
    rocket: '<path d="M4.5 16.5c-1.5 1.26-2 5-2 5s3.74-.5 5-2c.71-.84.7-2.13-.09-2.91a2.18 2.18 0 0 0-2.91-.09z"/><path d="m12 15-3-3a22 22 0 0 1 2-3.95A12.88 12.88 0 0 1 22 2c0 2.72-.78 7.5-6 11a22.35 22.35 0 0 1-4 2z"/><path d="M9 12H4s.55-3.03 2-4c1.62-1.08 5 0 5 0"/><path d="M12 15v5s3.03-.55 4-2c1.08-1.62 0-5 0-5"/>',
    package: '<path d="m7.5 4.27 9 5.15"/><path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/><path d="m3.3 7 8.7 5 8.7-5"/><path d="M12 22V12"/>',
    zap: '<path d="M4 14a1 1 0 0 1-.78-1.63l9.9-10.2a.5.5 0 0 1 .86.46l-1.92 6.02A1 1 0 0 0 13 10h7a1 1 0 0 1 .78 1.63l-9.9 10.2a.5.5 0 0 1-.86-.46l1.92-6.02A1 1 0 0 0 11 14z"/>',
    layers: '<path d="M12.83 2.18a2 2 0 0 0-1.66 0L2.6 6.08a1 1 0 0 0 0 1.83l8.58 3.91a2 2 0 0 0 1.66 0l8.58-3.9a1 1 0 0 0 0-1.83Z"/><path d="m22 17.65-9.17 4.16a2 2 0 0 1-1.66 0L2 17.65"/><path d="m22 12.65-9.17 4.16a2 2 0 0 1-1.66 0L2 12.65"/>',
    flask: '<path d="M10 2v7.527a2 2 0 0 1-.211.896L4.72 20.55a1 1 0 0 0 .9 1.45h12.76a1 1 0 0 0 .9-1.45l-5.069-10.127A2 2 0 0 1 14 9.527V2"/><path d="M8.5 2h7"/><path d="M7 16h10"/>',
    globe: '<circle cx="12" cy="12" r="10"/><path d="M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20"/><path d="M2 12h20"/>',
    type: '<polyline points="4 7 4 4 20 4 20 7"/><line x1="9" x2="15" y1="20" y2="20"/><line x1="12" x2="12" y1="4" y2="20"/>',
    table: '<path d="M12 3v18"/><rect width="18" height="18" x="3" y="3" rx="2"/><path d="M3 9h18"/><path d="M3 15h18"/>',
    sigma: '<path d="M18 7V5a1 1 0 0 0-1-1H6.5a.5.5 0 0 0-.4.8l4.5 6a2 2 0 0 1 0 2.4l-4.5 6a.5.5 0 0 0 .4.8H17a1 1 0 0 0 1-1v-2"/>',
    binary: '<rect x="14" y="14" width="4" height="6" rx="2"/><rect x="6" y="4" width="4" height="6" rx="2"/><path d="M6 20h4"/><path d="M14 10h4"/><path d="M6 14h2v6"/><path d="M14 4h2v6"/>',
    database: '<ellipse cx="12" cy="5" rx="9" ry="3"/><path d="M3 5V19A9 3 0 0 0 21 19V5"/><path d="M3 12A9 3 0 0 0 21 12"/>',
    repeat: '<path d="m17 2 4 4-4 4"/><path d="M3 11v-1a4 4 0 0 1 4-4h14"/><path d="m7 22-4-4 4-4"/><path d="M21 13v1a4 4 0 0 1-4 4H3"/>',
    languages: '<path d="m5 8 6 6"/><path d="m4 14 6-6 2-3"/><path d="M2 5h12"/><path d="M7 2h1"/><path d="m22 22-5-10-5 10"/><path d="M14 18h6"/>',
    monitor: '<rect width="20" height="14" x="2" y="3" rx="2"/><line x1="8" x2="16" y1="21" y2="21"/><line x1="12" x2="12" y1="17" y2="21"/>',
    bug: '<path d="m8 2 1.88 1.88"/><path d="M14.12 3.88 16 2"/><path d="M9 7.13v-1a3.003 3.003 0 1 1 6 0v1"/><path d="M12 20c-3.3 0-6-2.7-6-6v-3a4 4 0 0 1 4-4h4a4 4 0 0 1 4 4v3c0 3.3-2.7 6-6 6"/><path d="M12 20v-9"/><path d="M6.53 9C4.6 8.8 3 7.1 3 5"/><path d="M6 13H2"/><path d="M3 21c0-2.1 1.7-3.9 3.8-4"/><path d="M20.97 5c0 2.1-1.6 3.8-3.5 4"/><path d="M22 13h-4"/><path d="M17.2 17c2.1.1 3.8 1.9 3.8 4"/>',
    axis3d: '<path d="M4 4v16h16"/><path d="m4 20 7-7"/><path d="M4 4 2 6"/><path d="m4 4 2 2"/><path d="m20 20-2-2"/><path d="m20 20-2 2"/>',
    puzzle: '<path d="M19.439 7.85c-.049.322.059.648.289.878l1.568 1.568c.47.47.706 1.087.706 1.704s-.235 1.233-.706 1.704l-1.611 1.611a.98.98 0 0 1-.837.276c-.47-.07-.802-.48-.968-.925a2.501 2.501 0 1 0-3.214 3.214c.446.166.855.497.925.968a.979.979 0 0 1-.276.837l-1.61 1.61a2.404 2.404 0 0 1-1.705.707 2.402 2.402 0 0 1-1.704-.706l-1.568-1.568a1.026 1.026 0 0 0-.877-.29c-.493.074-.84.504-1.02.968a2.5 2.5 0 1 1-3.237-3.237c.464-.18.894-.527.967-1.02a1.026 1.026 0 0 0-.289-.877l-1.568-1.568A2.402 2.402 0 0 1 1.998 12c0-.617.236-1.234.706-1.704L4.23 8.77c.24-.24.581-.353.917-.303.515.077.877.528 1.073 1.01a2.5 2.5 0 1 0 3.259-3.259c-.482-.196-.933-.558-1.01-1.073-.05-.336.062-.676.303-.917l1.525-1.525A2.402 2.402 0 0 1 12 1.998c.617 0 1.234.236 1.704.706l1.568 1.568c.23.23.556.338.877.29.493-.074.84-.504 1.02-.968a2.5 2.5 0 1 1 3.237 3.237c-.464.18-.894.527-.967 1.02Z"/>',
    hash: '<line x1="4" x2="20" y1="9" y2="9"/><line x1="4" x2="20" y1="15" y2="15"/><line x1="10" x2="8" y1="3" y2="21"/><line x1="16" x2="14" y1="3" y2="21"/>',
    box: '<path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/><path d="m3.3 7 8.7 5 8.7-5"/><path d="M12 22V12"/>',
    split: '<path d="M16 3h5v5"/><path d="M8 3H3v5"/><path d="M12 22v-8.3a4 4 0 0 0-1.172-2.872L3 3"/><path d="m15 9 6-6"/>',
    listChecks: '<path d="m3 17 2 2 4-4"/><path d="m3 7 2 2 4-4"/><path d="M13 6h8"/><path d="M13 12h8"/><path d="M13 18h8"/>',
    radio: '<path d="M4.9 19.1C1 15.2 1 8.8 4.9 4.9"/><path d="M7.8 16.2c-2.3-2.3-2.3-6.1 0-8.5"/><circle cx="12" cy="12" r="2"/><path d="M16.2 7.8c2.3 2.3 2.3 6.1 0 8.5"/><path d="M19.1 4.9C23 8.8 23 15.1 19.1 19"/>',
    regex: '<path d="M17 3v10"/><path d="m12.67 5.5 8.66 5"/><path d="m12.67 10.5 8.66-5"/><path d="M9 17a2 2 0 0 0-2-2H5a2 2 0 0 0-2 2v2a2 2 0 0 0 2 2h2a2 2 0 0 0 2-2v-2z"/>',
    folderOpen: '<path d="m6 14 1.5-2.9A2 2 0 0 1 9.24 10H20a2 2 0 0 1 1.94 2.5l-1.54 6a2 2 0 0 1-1.95 1.5H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h3.9a2 2 0 0 1 1.69.9l.81 1.2a2 2 0 0 0 1.67.9H18a2 2 0 0 1 2 2v2"/>',
    terminal: '<polyline points="4 17 10 11 4 5"/><line x1="12" x2="20" y1="19" y2="19"/>',
    gauge: '<path d="m12 14 4-4"/><path d="M3.34 19a10 10 0 1 1 17.32 0"/>',
    shield: '<path d="M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z"/><path d="m9 12 2 2 4-4"/>',
    cpu: '<rect width="16" height="16" x="4" y="4" rx="2"/><rect width="6" height="6" x="9" y="9" rx="1"/><path d="M15 2v2"/><path d="M15 20v2"/><path d="M2 15h2"/><path d="M2 9h2"/><path d="M20 15h2"/><path d="M20 9h2"/><path d="M9 2v2"/><path d="M9 20v2"/>'
  };
  const icon = (name, cls = '') =>
    `<svg class="lucide ${cls}" viewBox="0 0 24 24" aria-hidden="true" focusable="false">${ICONS[name] || ''}</svg>`;
  const PAGE_ICONS = {
    'index.html': 'bookOpen', 'start.html': 'rocket', 'embedding.html': 'package', 'jit.html': 'zap',
    'fflags.html': 'gauge', 'architecture.html': 'layers', 'contributing.html': 'flask',
    'base.html': 'globe', 'string.html': 'type',
    'table.html': 'table', 'math.html': 'sigma', 'bit32.html': 'binary', 'buffer.html': 'database',
    'coroutine.html': 'repeat', 'utf8.html': 'languages', 'os.html': 'monitor', 'debug.html': 'bug',
    'vector.html': 'axis3d', 'extensions.html': 'puzzle', 'integer.html': 'hash', 'class.html': 'box',
    'match.html': 'split', 'fs.html': 'folderOpen', 'task.html': 'listChecks', 'signal.html': 'radio', 'regex.html': 'regex'
  };
  const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;

  const root = document.documentElement;
  const themeButton = document.querySelector('.theme');
  const systemTheme = matchMedia('(prefers-color-scheme: dark)');
  let theme;
  try { theme = localStorage.getItem('luaurs-theme'); } catch {}
  function setTheme(value) {
    theme = value === 'dark' || value === 'light' ? value : null;
    if (theme) root.dataset.theme = theme;
    else delete root.dataset.theme;
    // (dark unless the reader picked light)
    const dark = theme ? theme === 'dark' : true;
    themeButton.innerHTML = icon(dark ? 'sun' : 'moon');
    themeButton.setAttribute('aria-label', dark ? 'Switch to light theme' : 'Switch to dark theme');
  }
  setTheme(theme);
  systemTheme.addEventListener('change', () => setTheme(theme));
  themeButton.addEventListener('click', () => {
    setTheme((theme || 'dark') === 'dark' ? 'light' : 'dark');
    try { localStorage.setItem('luaurs-theme', theme); } catch {}
  });

  // ---- top bar: icons and reading progress ----
  const menu = document.querySelector('.menu');
  menu.innerHTML = icon('menu');
  const github = document.querySelector('.github');
  github.innerHTML = icon('github') + '<span>GitHub</span>';
  const topbar = document.querySelector('.topbar');
  const progress = document.createElement('div');
  progress.className = 'progress';
  topbar.append(progress);
  const searchGlyph = document.querySelector('.search-field > span');
  if (searchGlyph) searchGlyph.innerHTML = icon('search');

  // ---- sidebar ----
  const sidebar = document.querySelector('#sidebar');
  const search = document.querySelector('#site-search');
  const groups = [...sidebar.querySelectorAll('.nav-group')];
  for (const link of sidebar.querySelectorAll('.nav-group a')) {
    const name = PAGE_ICONS[link.getAttribute('href')];
    if (name) link.insertAdjacentHTML('afterbegin', icon(name));
  }
  const index = window.luaursSearch || {};
  const noResults = sidebar.querySelector('.no-results');
  function toggleMenu(open) {
    sidebar.classList.toggle('open', open);
    menu.setAttribute('aria-expanded', String(open));
    menu.setAttribute('aria-label', open ? 'Close navigation' : 'Open navigation');
    menu.innerHTML = icon(open ? 'x' : 'menu');
  }
  menu.addEventListener('click', () => toggleMenu(!sidebar.classList.contains('open')));
  sidebar.addEventListener('click', event => {
    if (event.target.closest('a')) toggleMenu(false);
  });
  document.addEventListener('click', event => {
    if (sidebar.classList.contains('open') && !sidebar.contains(event.target) && !menu.contains(event.target)) {
      toggleMenu(false);
    }
  });
  document.addEventListener('keydown', event => {
    const typing = event.target.matches('input, textarea, select, [contenteditable]');
    if (event.key === '/' && !typing && !event.metaKey && !event.ctrlKey) {
      event.preventDefault();
      if (getComputedStyle(menu).display !== 'none') toggleMenu(true);
      search.focus();
    }
    if (event.key === 'Escape' && sidebar.classList.contains('open')) {
      toggleMenu(false);
      menu.focus();
    }
  });
  search.addEventListener('input', () => {
    const normalize = value => value.toLowerCase().replace(/[.:]+/g, ' ');
    const terms = normalize(search.value).trim().split(/\s+/).filter(Boolean);
    const matches = value => {
      const normalized = normalize(value);
      return terms.every(term => normalized.includes(term));
    };
    for (const group of groups) {
      group.querySelectorAll('.result').forEach(el => el.remove());
      let hasMatch = false;
      for (const link of group.querySelectorAll('a')) {
        const url = link.getAttribute('href');
        const entries = terms.length ? (index[url] || []).filter(([name, signature]) =>
          matches(name + ' ' + signature + ' ' + link.textContent)) : [];
        link.hidden = !matches(link.textContent + ' ' + url) && !entries.length;
        hasMatch ||= !link.hidden;
        let after = link;
        for (const [name, , anchor] of entries) {
          const result = document.createElement('a');
          result.className = 'result';
          result.href = url + '#' + anchor;
          result.textContent = name;
          after.after(result);
          after = result;
        }
      }
      group.hidden = !hasMatch;
    }
    noResults.hidden = groups.some(group => !group.hidden);
  });
  sidebar.querySelector('.search').hidden = false;
  root.classList.add('js');

  // ---- cards and notes ----
  for (const card of document.querySelectorAll('a.card')) {
    const name = PAGE_ICONS[card.getAttribute('href')?.split('#')[0]];
    if (name && !card.querySelector('.card-icon')) card.insertAdjacentHTML('afterbegin', `<span class="card-icon">${icon(name)}</span>`);
    card.querySelector('strong')?.insertAdjacentHTML('beforeend', icon('arrowRight'));
  }
  for (const note of document.querySelectorAll('.note')) {
    if (note.querySelector(':scope > .lucide')) continue;
    const body = document.createElement('div');
    body.append(...note.childNodes);
    note.append(body);
    note.insertAdjacentHTML('afterbegin', icon('info'));
  }

  // ---- outline with scroll-spy ----
  const toc = document.querySelector('.toc');
  const headings = [...document.querySelectorAll('article h2[id], article .entry[id] h3')];
  const tocLinks = new Map();
  for (const heading of headings) {
    const entry = heading.closest('.entry');
    const target = entry || heading;
    const link = document.createElement('a');
    link.href = '#' + target.id;
    link.textContent = heading.querySelector('code')?.textContent || heading.textContent;
    if (entry) link.className = 'sub';
    toc.querySelector('div').append(link);
    tocLinks.set(target, link);
  }
  toc.hidden = !headings.length;
  if (tocLinks.size && 'IntersectionObserver' in window) {
    const visible = new Set();
    const spy = new IntersectionObserver(items => {
      for (const item of items) item.isIntersecting ? visible.add(item.target) : visible.delete(item.target);
      let current = null;
      for (const target of tocLinks.keys()) if (visible.has(target)) { current = target; break; }
      if (!current) return;
      for (const [target, link] of tocLinks) link.classList.toggle('active', target === current);
    }, { rootMargin: '-15% 0px -70% 0px' });
    for (const target of tocLinks.keys()) spy.observe(target);
  }

  // ---- syntax highlighting and code chrome ----
  const keywords = {
    luau: 'and break continue do else elseif end export false for function if in local nil not or repeat return then true type until while match when',
    rust: 'as async await const crate dyn else enum fn for if impl in let loop match mod move mut pub ref return self Self static struct super trait true false type unsafe use where while',
    sh: 'if then else fi for in do done export set cargo'
  };
  const patterns = {
    luau: /--\[(=*)\[[\s\S]*?\]\1\]|--[^\n]*|\[(=*)\[[\s\S]*?\]\2\]|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|`(?:\\.|[^`\\])*`|[A-Za-z_]\w*|\b(?:0[xX][\da-fA-F]+|\d+(?:\.\d+)?)/g,
    rust: /\/\/[^\n]*|\/\*[\s\S]*?\*\/|r(#{0,8})"[\s\S]*?"\1|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])'|[A-Za-z_]\w*|\b(?:0[xX][\da-fA-F]+|\d+(?:\.\d+)?)/g,
    sh: /#[^\n]*|"(?:\\.|[^"\\])*"|'[^']*'|[A-Za-z_]\w*|\b\d+/g
  };
  const LANG_NAMES = { luau: 'luau', rust: 'rust', sh: 'shell' };
  function highlight(code, source, language) {
    const pattern = patterns[language];
    if (!pattern) return;
    const words = new Set(keywords[language].split(' '));
    const fragment = document.createDocumentFragment();
    let offset = 0;
    for (const match of source.matchAll(pattern)) {
      const token = match[0];
      fragment.append(source.slice(offset, match.index));
      const kind = /^(--|\/\/|\/\*|#)/.test(token) ? 'comment'
        : /^(["'`\[]|r#*")/.test(token) ? 'string'
        : /^\d/.test(token) ? 'number'
        : words.has(token) ? 'keyword' : '';
      if (kind) {
        const span = document.createElement('span');
        span.className = 'tok-' + kind;
        span.textContent = token;
        fragment.append(span);
      } else fragment.append(token);
      offset = match.index + token.length;
    }
    fragment.append(source.slice(offset));
    code.replaceChildren(fragment);
  }

  async function copyText(source) {
    try {
      await navigator.clipboard.writeText(source);
      return;
    } catch {}
    const field = document.createElement('textarea');
    field.value = source;
    field.style.cssText = 'position:fixed;inset:0;opacity:0;pointer-events:none';
    document.body.append(field);
    field.select();
    try {
      if (!document.execCommand('copy')) throw new Error('Clipboard unavailable');
    } finally {
      field.remove();
    }
  }
  for (const code of document.querySelectorAll('pre > code')) {
    const source = code.textContent;
    const language = code.className.replace('language-', '');
    highlight(code, source, language);
    const head = document.createElement('div');
    head.className = 'code-head';
    head.innerHTML = '<span class="dot"></span><span class="dot"></span><span class="dot"></span>' +
      `<span class="lang">${LANG_NAMES[language] || language || 'code'}</span>`;
    const button = document.createElement('button');
    button.type = 'button';
    button.className = 'copy';
    const idle = icon('copy') + '<span>Copy</span>';
    button.innerHTML = idle;
    button.setAttribute('aria-label', 'Copy code');
    button.setAttribute('aria-live', 'polite');
    let timer;
    button.addEventListener('click', async () => {
      try {
        await copyText(source);
        button.innerHTML = icon('check') + '<span>Copied</span>';
        button.classList.add('done');
      } catch {
        const range = document.createRange();
        range.selectNodeContents(code);
        getSelection().removeAllRanges();
        getSelection().addRange(range);
        button.innerHTML = '<span>Selected</span>';
      }
      button.focus({ preventScroll: true });
      clearTimeout(timer);
      timer = setTimeout(() => { button.innerHTML = idle; button.classList.remove('done'); }, 1600);
    });
    head.append(button);
    code.parentElement.prepend(head);
  }

  // ---- reveal on scroll ----
  if (!reduced && 'IntersectionObserver' in window) {
    const targets = document.querySelectorAll('article > h2, article > p, article > pre, article > .entry, article > .table-wrap, .cards > *, .stats > *, .note, .pipeline > li, .hero');
    const seen = new IntersectionObserver(items => {
      for (const item of items) {
        if (!item.isIntersecting) continue;
        item.target.classList.add('in');
        seen.unobserve(item.target);
      }
    }, { rootMargin: '0px 0px -6% 0px' });
    const fold = innerHeight;
    targets.forEach((el, i) => {
      if (el.getBoundingClientRect().top < fold) return; // already on screen: no flash
      el.classList.add('reveal');
      el.style.transitionDelay = (el.parentElement.matches('.cards, .stats') ? (i % 4) * 70 : 0) + 'ms';
      seen.observe(el);
    });
  }

  // ---- back to top + progress ----
  const top = document.createElement('button');
  top.type = 'button';
  top.className = 'to-top';
  top.setAttribute('aria-label', 'Back to top');
  top.innerHTML = icon('arrowUp');
  top.addEventListener('click', () => scrollTo({ top: 0, behavior: reduced ? 'auto' : 'smooth' }));
  document.body.append(top);
  let ticking = false;
  function onScroll() {
    ticking = false;
    const max = document.documentElement.scrollHeight - innerHeight;
    progress.style.setProperty('--p', max > 0 ? Math.min(1, scrollY / max) : 0);
    top.classList.toggle('show', scrollY > 700);
  }
  addEventListener('scroll', () => { if (!ticking) { ticking = true; requestAnimationFrame(onScroll); } }, { passive: true });
  onScroll();
})();
