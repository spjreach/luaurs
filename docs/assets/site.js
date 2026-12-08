
(() => {
  const root = document.documentElement;
  const themeButton = document.querySelector('.theme');
  const systemTheme = matchMedia('(prefers-color-scheme: dark)');
  let theme;
  try { theme = localStorage.getItem('luaurs-theme'); } catch {}
  function setTheme(value) {
    theme = value === 'dark' || value === 'light' ? value : null;
    if (theme) root.dataset.theme = theme;
    else delete root.dataset.theme;
    const dark = theme ? theme === 'dark' : systemTheme.matches;
    themeButton.textContent = dark ? '☀' : '☾';
    themeButton.setAttribute('aria-label', dark ? 'Switch to light theme' : 'Switch to dark theme');
  }
  setTheme(theme);
  systemTheme.addEventListener('change', () => setTheme(theme));
  themeButton.addEventListener('click', () => {
    setTheme((theme || (systemTheme.matches ? 'dark' : 'light')) === 'dark' ? 'light' : 'dark');
    try { localStorage.setItem('luaurs-theme', theme); } catch {}
  });

  const sidebar = document.querySelector('#sidebar');
  const menu = document.querySelector('.menu');
  const search = document.querySelector('#site-search');
  const groups = [...sidebar.querySelectorAll('.nav-group')];
  const index = window.luaursSearch || {};
  const noResults = sidebar.querySelector('.no-results');
  function toggleMenu(open) {
    sidebar.classList.toggle('open', open);
    menu.setAttribute('aria-expanded', String(open));
    menu.setAttribute('aria-label', open ? 'Close navigation' : 'Open navigation');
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

  const toc = document.querySelector('.toc');
  const headings = [...document.querySelectorAll('article h2[id], article .entry[id] h3')];
  for (const heading of headings) {
    const entry = heading.closest('.entry');
    const link = document.createElement('a');
    link.href = '#' + (entry?.id || heading.id);
    link.textContent = heading.querySelector('code')?.textContent || heading.textContent;
    if (entry) link.className = 'sub';
    toc.querySelector('div').append(link);
  }
  toc.hidden = !headings.length;

  const keywords = {
    luau: 'and break continue do else elseif end export false for function if in local nil not or repeat return then true type until while',
    rust: 'as async await const crate dyn else enum fn for if impl in let loop match mod move mut pub ref return self Self static struct super trait true false type unsafe use where while',
    sh: 'if then else fi for in do done export set cargo'
  };
  const patterns = {
    luau: /--\[(=*)\[[\s\S]*?\]\1\]|--[^\n]*|\[(=*)\[[\s\S]*?\]\2\]|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|[A-Za-z_]\w*|\b(?:0[xX][\da-fA-F]+|\d+(?:\.\d+)?)/g,
    rust: /\/\/[^\n]*|\/\*[\s\S]*?\*\/|r(#{0,8})"[\s\S]*?"\1|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])'|[A-Za-z_]\w*|\b(?:0[xX][\da-fA-F]+|\d+(?:\.\d+)?)/g,
    sh: /#[^\n]*|"(?:\\.|[^"\\])*"|'[^']*'|[A-Za-z_]\w*|\b\d+/g
  };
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
        : /^(["'\[]|r#*")/.test(token) ? 'string'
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
    highlight(code, source, code.className.replace('language-', ''));
    const button = document.createElement('button');
    button.type = 'button';
    button.className = 'copy';
    button.textContent = 'Copy';
    button.setAttribute('aria-label', 'Copy code');
    button.setAttribute('aria-live', 'polite');
    let timer;
    button.addEventListener('click', async () => {
      try {
        await copyText(source);
        button.textContent = 'Copied';
      } catch {
        const range = document.createRange();
        range.selectNodeContents(code);
        getSelection().removeAllRanges();
        getSelection().addRange(range);
        button.textContent = 'Selected';
      }
      button.focus({ preventScroll: true });
      clearTimeout(timer);
      timer = setTimeout(() => { button.textContent = 'Copy'; }, 1600);
    });
    code.parentElement.append(button);
  }
})();
