import { examples } from './cst-examples.js';

const $ = id => document.getElementById(id);
const codeEl = $('code');
const queryEl = $('query');
const langSelect = $('lang');
const treeContainer = $('tree-container');
const sexpOutput = $('sexp-output');
const capturesList = $('captures-list');
const inspectorEl = $('node-inspector');

const drafts = new Map(); // id -> { code, query }
let manifest = [];
let manifestById = new Map();
let currentLang = 'moonbit';
let activeTab = 'tree';
let latestRequestId = 0;
let currentData = null; // { lang, meta, highlightsQuery, result, time, loadTime, cached }
let marksStale = false;
let selectedNode = -1;
let hoveredNode = -1;
let collapsed = new Set();
let rowElements = new Map(); // nodeIndex -> DOM row
let debounceTimer = 0;

// Syntax highlighting (reuses the compiled codemirror-lang bundle).
let highlight = () => [];
import('./highlight.js').then(module => {
  highlight = (name, text) => JSON.parse(module.highlight(name, text));
  drawCode();
}, () => {});

const longestHighlight = 50_000;
let tokenCache = {};
function codeTokens(text) {
  const mode = manifestById.get(currentLang)?.highlight || '';
  if (!mode) return [];
  if (tokenCache.text !== text || tokenCache.mode !== mode || tokenCache.highlight !== highlight) {
    const tokens = text.length > longestHighlight ? [] : highlight(mode, text);
    tokenCache = { text, mode, highlight, tokens };
  }
  return tokenCache.tokens;
}

function el(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function formatBytes(n) {
  return n < 1024 ? `${n} B` : `${(n / 1024).toFixed(n < 10240 ? 1 : 0)} KB`;
}

function shorten(text, max = 48) {
  const single = text.replace(/\r?\n/g, '↵').replace(/\t/g, '⇥');
  return single.length > max ? single.slice(0, max - 1).replace(/[\uD800-\uDBFF]$/, '') + '…' : single;
}

// Worker management (one in-flight parse at a time; stale results dropped).
const timeoutMs = 20_000;
let worker;
let running = null;
let waiting = null;
let timeoutHandle = 0;

function startWorker() {
  worker = new Worker('cst-worker.js', { type: 'module' });
  worker.onmessage = ({ data }) => {
    if (data.ready) return;
    finishRequest(data);
  };
  worker.onerror = () => {
    clearTimeout(timeoutHandle);
    $('status-summary').textContent = 'Failed to load CST engine worker. Reload to retry.';
  };
}

function sendRequest(req) {
  running = req;
  waiting = null;
  if (!currentData || currentData.lang !== req.lang) {
    $('status-summary').textContent = `Loading ${manifestById.get(req.lang)?.label || req.lang} grammar…`;
  }
  worker.postMessage(req);
  timeoutHandle = setTimeout(() => {
    worker.terminate();
    startWorker();
    finishRequest({
      id: req.id,
      lang: req.lang,
      error: `Parsing took longer than ${timeoutMs / 1000}s and was stopped.`,
    });
  }, timeoutMs);
}

function finishRequest(data) {
  clearTimeout(timeoutHandle);
  const doneId = running?.id;
  running = null;
  if (data.id === latestRequestId && data.id === doneId) {
    applyResult(data);
  }
  if (waiting) sendRequest(waiting);
}

function triggerParse() {
  clearTimeout(debounceTimer);
  latestRequestId += 1;
  const req = {
    id: latestRequestId,
    lang: currentLang,
    code: codeEl.value,
    query: queryEl.value,
  };
  if (running) waiting = req;
  else sendRequest(req);
}

function scheduleParse({ codeChanged = false } = {}) {
  clearTimeout(debounceTimer);
  if (codeChanged) marksStale = true;
  drawCode();
  debounceTimer = setTimeout(triggerParse, 120);
}

// Overlay rendering for the source code editor.
function draw(target, text, ranges) {
  const events = [];
  for (const [from, to, name] of ranges) {
    if (from < 0 || to < from) continue;
    events.push([Math.min(from, text.length), name, 1]);
    events.push([Math.min(to, text.length), name, -1]);
  }
  events.sort((a, b) => a[0] - b[0]);
  const open = new Map();
  const frag = document.createDocumentFragment();
  let at = 0;
  const write = end => {
    if (end <= at) return;
    const cls = [...open.keys()].join(' ');
    const piece = text.slice(at, end);
    frag.append(cls ? el('span', cls, piece) : piece);
    at = end;
  };
  for (const [offset, name, delta] of events) {
    write(offset);
    const next = (open.get(name) ?? 0) + delta;
    if (next) open.set(name, next);
    else open.delete(name);
  }
  write(text.length);
  frag.append('\n\n');
  target.replaceChildren(frag);
}

function visibleRange(text, from, to) {
  if (from < to) return [from, to];
  if (from < text.length && text[from] !== '\n') return [from, from + 1];
  const end = text.slice(0, from).trimEnd().length;
  return [Math.max(0, end - 1), end];
}

function drawCode() {
  const text = codeEl.value;
  const lines = text.split('\n').length;
  $('gutter').textContent = Array.from({ length: lines }, (_, i) => i + 1).join('\n') + '\n\n';
  const ranges = [...codeTokens(text)];
  const result = !marksStale && currentData?.lang === currentLang ? currentData.result : null;
  if (result && !result.error) {
    if (result.syntaxErrors) {
      for (const e of result.syntaxErrors) {
        const [from, to] = visibleRange(text, e.from, e.to);
        ranges.push([from, to, 'broken']);
      }
    }
    if ($('show-query-marks').checked && result.query?.captures) {
      for (const cap of result.query.captures) {
        if (cap.from < cap.to) {
          ranges.push([cap.from, cap.to, `cap-${cap.captureIndex % 8}`]);
        }
      }
    }
    const nodes = result.nodes;
    if (hoveredNode >= 0 && hoveredNode < nodes.length && hoveredNode !== selectedNode) {
      const n = nodes[hoveredNode];
      const [from, to] = visibleRange(text, n.from, n.to);
      ranges.push([from, to, 'cst-hover']);
    }
    if (selectedNode >= 0 && selectedNode < nodes.length) {
      const n = nodes[selectedNode];
      const [from, to] = visibleRange(text, n.from, n.to);
      ranges.push([from, to, 'cst-active']);
    }
  }
  draw($('marks'), text, ranges);
  syncScroll();
}

function syncScroll() {
  $('marks').scrollTop = $('gutter').scrollTop = codeEl.scrollTop;
  $('marks').scrollLeft = codeEl.scrollLeft;
}

function scrollCodeToRow(row) {
  const lineHeight = parseFloat(getComputedStyle(codeEl).lineHeight) || 21;
  const targetTop = Math.max(0, (row - 4) * lineHeight);
  const viewTop = codeEl.scrollTop;
  const viewBottom = viewTop + codeEl.clientHeight - lineHeight * 2;
  const rowTop = row * lineHeight;
  if (rowTop < viewTop || rowTop > viewBottom) {
    codeEl.scrollTop = targetTop;
    syncScroll();
  }
}

// Generic CST Node Inspector strip.
function renderInspector(idx) {
  const nodes = currentData?.result?.nodes;
  if (!nodes || idx < 0 || idx >= nodes.length) {
    inspectorEl.replaceChildren(
      el('span', 'inspector-placeholder', 'Click or hover a CST node, or place the cursor in the code to inspect its generic fields.'),
    );
    return;
  }
  const n = nodes[idx];
  const item = (label, value, cls = '') => {
    const wrap = el('span', 'insp-item');
    wrap.append(el('span', 'insp-label', `${label}:`), el('span', `insp-val ${cls}`.trim(), value));
    return wrap;
  };
  const pieces = [
    item('kind', n.n ? n.k : JSON.stringify(n.k), n.err ? 'err' : 'kind'),
    item('kind_id', String(n.id)),
  ];
  if (n.f) pieces.push(item('field', n.f, 'accent'));
  pieces.push(item('named', String(n.n)));
  if (n.x) pieces.push(item('extra', 'true'));
  if (n.err) pieces.push(item('is_error', 'true', 'err'));
  if (n.miss) pieces.push(item('is_missing', 'true', 'err'));
  pieces.push(item('span', `[${n.sr}:${n.sc} – ${n.er}:${n.ec}]`));
  pieces.push(item('utf16', `${n.from}..${n.to}`));
  pieces.push(item('descendants', String(n.e - idx)));
  inspectorEl.replaceChildren(...pieces);
}

// Determine whether a node has any visible children under the current filter.
function hasVisibleChildren(nodes, idx, showAnon) {
  const end = nodes[idx].e;
  if (end <= idx) return false;
  if (showAnon) return true;
  for (let j = idx + 1; j <= end; j++) {
    if (nodes[j].n || nodes[j].err || nodes[j].miss) return true;
  }
  return false;
}

// Render the collapsible CST tree from the flat preorder array.
function renderTree() {
  const result = currentData?.result;
  rowElements.clear();
  if (!result || result.error || !result.nodes) {
    treeContainer.replaceChildren(el('div', 'empty-state', result?.error || 'No tree available.'));
    return;
  }
  const nodes = result.nodes;
  const showAnon = $('show-anon').checked;
  const text = codeEl.value;
  const frag = document.createDocumentFragment();

  // Compute display depth per visible node (handles hidden anonymous parents cleanly).
  const depthStack = [];
  for (let i = 0; i < nodes.length; i++) {
    const n = nodes[i];
    const visible = showAnon || n.n || n.err || n.miss || i === 0;
    if (!visible) continue;

    while (depthStack.length > 0 && depthStack[depthStack.length - 1].e < i) {
      depthStack.pop();
    }
    const visualDepth = depthStack.length;
    const expandable = hasVisibleChildren(nodes, i, showAnon);
    const isCollapsed = expandable && collapsed.has(i);

    const row = el('div', 'cst-row');
    row.style.setProperty('--depth', String(visualDepth));
    row.dataset.index = String(i);
    row.setAttribute('role', 'treeitem');
    if (expandable) row.setAttribute('aria-expanded', String(!isCollapsed));
    if (i === selectedNode) row.classList.add('selected');
    if (n.herr && !n.err) row.classList.add('has-error');

    const twist = el('span', 'cst-twist', expandable ? (isCollapsed ? '▸' : '▾') : '·');
    if (expandable) twist.dataset.expandable = '1';
    row.append(twist);

    if (n.f) {
      row.append(el('span', 'cst-field', `${n.f}:`));
    }

    const kindCls = n.err ? 'cst-kind err' : (n.n ? 'cst-kind' : 'cst-kind anon');
    const kindText = n.n ? n.k : JSON.stringify(n.k);
    row.append(el('span', kindCls, kindText));

    if (n.miss) row.append(el('span', 'cst-tag err', 'MISSING'));
    if (n.x) row.append(el('span', 'cst-tag', 'extra'));

    // Show inline leaf preview when node has no children (or is collapsed).
    if (!expandable && n.from < n.to) {
      const slice = text.slice(n.from, n.to);
      if (n.n || slice !== n.k) {
        row.append(el('span', 'cst-preview', JSON.stringify(shorten(slice))));
      }
    }

    row.append(el('span', 'cst-range', `[${n.sr}:${n.sc}–${n.er}:${n.ec}]`));

    rowElements.set(i, row);
    frag.append(row);

    if (isCollapsed) {
      // O(1) skip of the entire collapsed subtree using preorder subtree_end!
      i = n.e;
    } else if (expandable) {
      depthStack.push(n);
    }
  }
  treeContainer.replaceChildren(frag);
}

// Event delegation on the tree container for fast hover & click.
treeContainer.addEventListener('mouseover', event => {
  const row = event.target.closest('.cst-row');
  if (!row) return;
  const idx = Number(row.dataset.index);
  if (idx !== hoveredNode) {
    hoveredNode = idx;
    renderInspector(idx);
    drawCode();
  }
});

treeContainer.addEventListener('mouseleave', () => {
  if (hoveredNode !== -1) {
    hoveredNode = -1;
    renderInspector(selectedNode);
    drawCode();
  }
});

treeContainer.addEventListener('click', event => {
  const row = event.target.closest('.cst-row');
  if (!row) return;
  const idx = Number(row.dataset.index);
  const twist = event.target.closest('.cst-twist');
  if (twist && twist.dataset.expandable) {
    if (collapsed.has(idx)) collapsed.delete(idx);
    else collapsed.add(idx);
    renderTree();
    return;
  }
  selectNode(idx, { scrollCode: true, scrollTree: false });
});

function selectNode(idx, { scrollCode = false, scrollTree = false } = {}) {
  const nodes = currentData?.result?.nodes;
  if (!nodes || idx < 0 || idx >= nodes.length) return;
  // Uncollapse ancestors if needed so the target row is visible.
  let needRerender = false;
  let anc = nodes[idx].p;
  while (anc >= 0) {
    if (collapsed.delete(anc)) needRerender = true;
    anc = nodes[anc].p;
  }
  const prevRow = rowElements.get(selectedNode);
  if (prevRow) prevRow.classList.remove('selected');
  selectedNode = idx;
  if (needRerender) renderTree();
  const nextRow = rowElements.get(idx);
  if (nextRow) {
    nextRow.classList.add('selected');
    if (scrollTree) nextRow.scrollIntoView({ block: 'nearest' });
  }
  renderInspector(idx);
  drawCode();
  if (scrollCode) scrollCodeToRow(nodes[idx].sr);
}

// Find deepest visible CST node covering a UTF-16 offset in the editor.
function findDeepestNodeAt(offset) {
  const nodes = currentData?.result?.nodes;
  if (!nodes || nodes.length === 0) return -1;
  const showAnon = $('show-anon').checked;
  let best = -1;
  for (let i = 0; i < nodes.length; i++) {
    const n = nodes[i];
    if (offset < n.from || offset > n.to) {
      // If the cursor is outside this node's span, we can skip its entire subtree
      // unless it's the root (offset could be at trailing whitespace after root).
      if (i > 0) i = n.e;
      continue;
    }
    if (showAnon || n.n || n.err || n.miss || i === 0) {
      best = i;
    }
  }
  return best;
}

function handleCursorMove() {
  if (!$('follow-cursor').checked || activeTab !== 'tree') return;
  const pos = codeEl.selectionStart;
  const idx = findDeepestNodeAt(pos);
  if (idx >= 0 && idx !== selectedNode) {
    selectNode(idx, { scrollCode: false, scrollTree: true });
  }
}

// Query results rendering (legend + captures list + error banner).
function renderQueryOutput(result) {
  const errEl = $('query-error');
  const legendEl = $('capture-legend');
  const badge = $('captures-badge');

  if (result.queryError) {
    const e = result.queryError;
    errEl.hidden = false;
    errEl.textContent = `Query ${e.kind} error at line ${e.row + 1}, col ${e.column + 1}: ${e.message}`;
  } else {
    errEl.hidden = true;
    errEl.textContent = '';
  }

  const query = result.query;
  if (!query) {
    badge.textContent = '0';
    legendEl.hidden = true;
    legendEl.replaceChildren();
    capturesList.replaceChildren(
      el('li', 'empty-state', queryEl.value.trim() ? 'Fix the query error above to see captures.' : 'Enter an S-expression query on the left to capture CST nodes.'),
    );
    return;
  }

  const limitNotes = [];
  if (query.truncated) limitNotes.push(`showing first ${query.captures.length.toLocaleString('en')} of ${query.totalCaptures.toLocaleString('en')}`);
  if (query.didExceedMatchLimit) limitNotes.push('match limit reached');
  badge.textContent = query.truncated
    ? `${query.captures.length.toLocaleString('en')}/${query.totalCaptures.toLocaleString('en')}`
    : query.totalCaptures.toLocaleString('en');
  if (!result.queryError && limitNotes.length > 0) {
    errEl.hidden = false;
    errEl.textContent = `Query note: ${limitNotes.join('; ')}.`;
  }
  const counts = new Map();
  for (const c of query.captures) {
    counts.set(c.captureIndex, (counts.get(c.captureIndex) || 0) + 1);
  }

  if (query.captureNames.length > 0) {
    legendEl.hidden = false;
    legendEl.replaceChildren(...query.captureNames.map((name, idx) => {
      const chip = el('button', `cap-chip cap-${idx % 8}`);
      chip.type = 'button';
      chip.textContent = `@${name} (${counts.get(idx) || 0})`;
      chip.addEventListener('click', () => {
        showTab('captures');
        const firstIdx = query.captures.findIndex(c => c.captureIndex === idx);
        if (firstIdx >= 0) selectCapture(firstIdx);
      });
      return chip;
    }));
  } else {
    legendEl.hidden = true;
    legendEl.replaceChildren();
  }

  if (query.captures.length === 0) {
    capturesList.replaceChildren(el('li', 'empty-state', 'Query compiled with 0 captures.'));
    return;
  }

  const text = codeEl.value;
  const frag = document.createDocumentFragment();
  query.captures.forEach((cap, idx) => {
    const li = el('li');
    const btn = el('button');
    btn.type = 'button';
    const head = el('div', 'cap-head');
    head.append(
      el('span', `cap-chip cap-${cap.captureIndex % 8}`, `@${cap.name}`),
      el('span', 'cst-kind', cap.kind),
      el('span', 'cst-range', `[${cap.sr}:${cap.sc}–${cap.er}:${cap.ec}]`),
    );
    btn.append(head);
    btn.append(el('span', 'cap-text', shorten(text.slice(cap.from, cap.to), 160)));
    btn.addEventListener('click', () => selectCapture(idx));
    li.append(btn);
    frag.append(li);
  });
  capturesList.replaceChildren(frag);
}

function selectCapture(idx) {
  const captures = currentData?.result?.query?.captures;
  if (!captures || idx < 0 || idx >= captures.length) return;
  const cap = captures[idx];
  document.querySelectorAll('#captures-list button').forEach((b, i) => b.classList.toggle('active', i === idx));
  // Also highlight matching CST node if present.
  const nodes = currentData.result.nodes;
  const matchIdx = nodes.findIndex(n => n.from === cap.from && n.to === cap.to && n.k === cap.kind);
  if (matchIdx >= 0) {
    selectedNode = matchIdx;
    renderInspector(matchIdx);
  }
  drawCode();
  scrollCodeToRow(cap.sr);
}

function clearPanels(message) {
  rowElements.clear();
  treeContainer.replaceChildren(el('div', 'empty-state', message));
  sexpOutput.textContent = '';
  capturesList.replaceChildren();
  $('captures-badge').textContent = '0';
  $('capture-legend').hidden = true;
  $('capture-legend').replaceChildren();
  $('query-error').hidden = true;
  $('query-error').textContent = '';
  $('load-highlights-query').disabled = true;
  renderInspector(-1);
}

// Apply completed worker response.
function applyResult(data) {
  marksStale = false;
  const err = data.error || data.result?.error;
  if (err) {
    currentData = { lang: data.lang, result: { error: err } };
    selectedNode = -1;
    hoveredNode = -1;
    $('status-summary').textContent = err;
    $('status-timing').textContent = '';
    clearPanels(err);
    drawCode();
    return;
  }

  const langChanged = currentData?.lang !== data.lang;
  currentData = data;
  if (langChanged) {
    collapsed.clear();
    selectedNode = -1;
    hoveredNode = -1;
  } else if (selectedNode >= data.result.nodes.length) {
    selectedNode = -1;
  }

  const m = data.meta;
  const scannerText = m.hasExternalScanner ? 'external scanner' : 'table-only';
  $('grammar-meta').textContent = `ABI ${m.abiVersion} · ${m.symbolCount} symbols · ${m.fieldCount} fields · ${scannerText}`;
  $('load-highlights-query').disabled = !data.highlightsQuery;

  const s = data.result.stats;
  const parts = [
    `${s.totalNodes.toLocaleString('en')} CST nodes (${s.namedNodes.toLocaleString('en')} named, ${s.anonymousNodes.toLocaleString('en')} anon)`,
  ];
  if (s.errorNodes > 0) parts.push(`${s.errorNodes} ERROR`);
  if (s.missingNodes > 0) parts.push(`${s.missingNodes} MISSING`);
  if (s.truncated) parts.push('truncated');
  $('status-summary').textContent = parts.join(' · ');

  const timing = [`parse ${Math.max(1, Math.round(data.time))} ms`];
  if (!data.cached) {
    timing.unshift(`load ${Math.round(data.loadTime)} ms`);
  }
  $('status-timing').textContent = timing.join(' · ');

  sexpOutput.textContent = data.result.sexp || '';
  renderTree();
  renderInspector(selectedNode);
  renderQueryOutput(data.result);
  drawCode();
}

// Tabs
function showTab(name, focus = false) {
  activeTab = name;
  for (const tabName of ['tree', 'sexp', 'captures']) {
    const tab = $(`tab-${tabName}`);
    tab.setAttribute('aria-selected', String(tabName === name));
    tab.tabIndex = tabName === name ? 0 : -1;
    $(`panel-${tabName}`).hidden = tabName !== name;
    if (focus && tabName === name) tab.focus();
  }
  $('tree-controls').hidden = name !== 'tree';
}

// Language switching
function getDraft(id) {
  if (!drafts.has(id)) {
    const ex = examples[id] || { code: '', query: '' };
    drafts.set(id, { code: ex.code, query: ex.query });
  }
  return drafts.get(id);
}

function selectLanguage(id, { pushHash = true } = {}) {
  if (!manifestById.has(id)) return;
  if (currentLang && drafts.has(currentLang)) {
    drafts.set(currentLang, { code: codeEl.value, query: queryEl.value });
  }
  currentLang = id;
  const entry = manifestById.get(id);
  const draft = getDraft(id);
  langSelect.value = id;
  $('lang-title').textContent = `${entry.label} (${entry.version || 'local'})`;
  $('grammar-meta').textContent = `Loading (${formatBytes(entry.tableBytes)})…`;
  codeEl.value = draft.code;
  queryEl.value = draft.query;
  codeEl.scrollTop = codeEl.scrollLeft = 0;
  currentData = null;
  marksStale = false;
  collapsed.clear();
  selectedNode = -1;
  hoveredNode = -1;
  clearPanels(`Loading ${entry.label} grammar…`);
  $('status-timing').textContent = '';
  if (pushHash) history.replaceState(null, '', `#${id}`);
  drawCode();
  triggerParse();
}

// Wire controls
const tabOrder = ['tree', 'sexp', 'captures'];
for (const name of tabOrder) {
  const tab = $(`tab-${name}`);
  tab.addEventListener('click', () => showTab(name));
  tab.addEventListener('keydown', event => {
    const idx = tabOrder.indexOf(name);
    if (event.key === 'ArrowRight') {
      event.preventDefault();
      showTab(tabOrder[(idx + 1) % tabOrder.length], true);
    } else if (event.key === 'ArrowLeft') {
      event.preventDefault();
      showTab(tabOrder[(idx + tabOrder.length - 1) % tabOrder.length], true);
    } else if (event.key === 'Home') {
      event.preventDefault();
      showTab(tabOrder[0], true);
    } else if (event.key === 'End') {
      event.preventDefault();
      showTab(tabOrder[tabOrder.length - 1], true);
    }
  });
}

$('show-anon').addEventListener('change', () => renderTree());
$('show-query-marks').addEventListener('change', () => drawCode());
$('expand-all').addEventListener('click', () => {
  collapsed.clear();
  renderTree();
});
$('collapse-all').addEventListener('click', () => {
  const nodes = currentData?.result?.nodes;
  if (!nodes) return;
  collapsed.clear();
  // Collapse depth-1 children of the root so the top-level structure stays readable.
  for (let i = 1; i < nodes.length; i++) {
    if (nodes[i].d === 1 && nodes[i].e > i) collapsed.add(i);
  }
  renderTree();
});

$('reset-code').addEventListener('click', () => {
  const ex = examples[currentLang] || { code: '', query: '' };
  codeEl.value = ex.code;
  drafts.set(currentLang, { code: codeEl.value, query: queryEl.value });
  triggerParse();
});

$('load-sample-query').addEventListener('click', () => {
  const ex = examples[currentLang];
  if (ex) {
    queryEl.value = ex.query;
    triggerParse();
  }
});

$('load-highlights-query').addEventListener('click', () => {
  if (currentData?.highlightsQuery) {
    queryEl.value = currentData.highlightsQuery;
    triggerParse();
  }
});

$('clear-query').addEventListener('click', () => {
  queryEl.value = '';
  triggerParse();
});

langSelect.addEventListener('change', event => selectLanguage(event.target.value));
codeEl.addEventListener('input', () => scheduleParse({ codeChanged: true }));
codeEl.addEventListener('scroll', syncScroll);
codeEl.addEventListener('click', handleCursorMove);
codeEl.addEventListener('keyup', handleCursorMove);
queryEl.addEventListener('input', () => scheduleParse());

addEventListener('hashchange', () => {
  const hash = location.hash.slice(1);
  if (manifestById.has(hash) && hash !== currentLang) {
    selectLanguage(hash, { pushHash: false });
  }
});

// Boot: fetch grammar manifest, populate picker, start worker.
async function boot() {
  startWorker();
  try {
    const res = await fetch('./grammars/manifest.json');
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    manifest = await res.json();
    manifestById = new Map(manifest.map(e => [e.id, e]));
    langSelect.replaceChildren(...manifest.map(e => {
      const opt = el('option', '', `${e.label} (${formatBytes(e.tableBytes)})`);
      opt.value = e.id;
      return opt;
    }));
    const hash = location.hash.slice(1);
    const initial = manifestById.has(hash) ? hash : (manifest[0]?.id || 'moonbit');
    selectLanguage(initial, { pushHash: false });
  } catch (err) {
    $('status-summary').textContent = `Could not load grammar manifest: ${err.message}`;
  }
}

boot();
