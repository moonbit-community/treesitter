import { languages, featuredLanguages } from './examples.js';

const $ = id => document.getElementById(id);
const fields = { pattern: $('pattern'), rules: $('rules') };
const code = $('code');

// What is in the editors, for each language.
const drafts = Object.fromEntries(Object.entries(languages).map(([name, { code, examples }]) => [name, {
  code,
  pattern: examples.pattern[0].text,
  rules: examples.rules[0].text,
  chosen: { pattern: 0, rules: 0 },
}]));

let language = Object.hasOwn(languages, location.hash.slice(1)) ? location.hash.slice(1) : 'ocaml';
let kind = 'pattern';
let latest = 0;
let shown = null;
let active = -1;
let timer = 0;

const plural = (n, word) => `${n.toLocaleString('en')} ${word}${n === 1 ? '' : 's'}`;

function element(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

// The worker: one request at a time, and only the newest one waits.

const limit = 20000;
let worker;
let busy = 0;
let running = null;
let waiting = null;

function startWorker() {
  worker = new Worker('worker.js', { type: 'module' });
  worker.onmessage = ({ data }) => {
    if (!data.ready) finish(data.result, data.time);
  };
  worker.onerror = () => {
    clearTimeout(busy);
    $('summary').textContent = 'The linter could not be loaded. Reload the page to try again.';
  };
}

function send(request) {
  running = request;
  waiting = null;
  worker.postMessage(request);
  busy = setTimeout(() => {
    worker.terminate();
    startWorker();
    finish({ errors: [{ message: `This took more than ${limit / 1000} seconds and was stopped.` }], findings: [], syntaxErrors: [], total: 0, fixes: 0 }, limit);
  }, limit);
}

function finish(result, time) {
  clearTimeout(busy);
  const { id } = running;
  running = null;
  if (id === latest) render(result, time);
  if (waiting) send(waiting);
}

function run() {
  outdate();
  const request = { id: latest, kind, file: languages[language].file, code: code.value, query: fields[kind].value };
  if (running) waiting = request;
  else send(request);
}

// The results, shown or still to come, are for an older text or query.
function outdate() {
  clearTimeout(timer);
  latest += 1;
  waiting = null;
  shown = null;
}

function runSoon() {
  outdate();
  // Marks of the old text would be in the wrong place.
  drawCode();
  timer = setTimeout(run, 150);
}

// The texts. A text box cannot have colors, so its text is transparent and a copy
// behind it is what one sees.

// Until this is loaded, and if it cannot be, the texts have one color.
let highlight = () => [];
import('./highlight.js').then(module => {
  highlight = (name, text) => JSON.parse(module.highlight(name, text));
  drawCode();
  drawQuery();
}, () => {});

// Text that is too long to be colored at every key.
const longest = 50000;
let colored = {};

// `code` is often drawn again with other marks only.
function codeTokens(text) {
  if (colored.text !== text || colored.language !== language || colored.highlight !== highlight) {
    const tokens = text.length > longest ? [] : highlight(language, text);
    colored = { text, language, highlight, tokens };
  }
  return colored.tokens;
}

// Fill `target` with a text. The classes of a piece are all those of the ranges
// `[from, to, class]` around it.
function draw(target, text, ranges) {
  // Ranges can be nested: cut the text wherever one starts or ends.
  const events = ranges.flatMap(([from, to, name]) => [[from, name, 1], [to, name, -1]]).sort((a, b) => a[0] - b[0]);
  const open = new Map();
  const pieces = document.createDocumentFragment();
  let at = 0;
  const write = end => {
    if (end <= at) return;
    const names = [...open.keys()].join(' ');
    const piece = text.slice(at, end);
    pieces.append(names ? element('span', names, piece) : piece);
    at = end;
  };
  for (const [offset, name, change] of events) {
    write(offset);
    const count = (open.get(name) ?? 0) + change;
    if (count) open.set(name, count);
    else open.delete(name);
  }
  write(text.length);
  // The last line is not there without something in it.
  pieces.append('\n\n');
  target.replaceChildren(pieces);
}

function drawQuery() {
  const text = fields[kind].value;
  const ranges = text.length > longest ? [] : highlight(kind === 'rules' ? 'yaml' : language, text);
  for (const { index, 0: hole } of text.matchAll(/\$(?:\.\.\.)?[A-Z_][A-Z_0-9]*\b|\.\.\./g)) {
    ranges.push([index, index + hole.length, 'hole']);
  }
  draw($(`${kind}-text`), text, ranges);
  syncQuery();
}

function syncQuery() {
  $(`${kind}-text`).scrollTop = fields[kind].scrollTop;
  $(`${kind}-text`).scrollLeft = fields[kind].scrollLeft;
}


// Where to draw an error: something missing has no width of its own.
function visible(text, { from, to }) {
  if (from < to) return { from, to };
  if (from < text.length && text[from] !== '\n') return { from, to: from + 1 };
  const end = text.slice(0, from).trimEnd().length;
  return { from: Math.max(0, end - 1), to: end };
}

function drawCode() {
  const text = code.value;
  const lines = text.split('\n').length;
  $('gutter').textContent = Array.from({ length: lines }, (_, i) => i + 1).join('\n') + '\n\n';
  const ranges = [...codeTokens(text)];
  if (shown) {
    for (const e of shown.syntaxErrors) {
      const { from, to } = visible(text, e);
      ranges.push([from, to, 'broken']);
    }
    shown.findings.forEach((f, i) => ranges.push([f.from, f.to, i === active ? 'active' : 'match']));
  }
  draw($('marks'), text, ranges);
  syncScroll();
}

function syncScroll() {
  $('marks').scrollTop = $('gutter').scrollTop = code.scrollTop;
  $('marks').scrollLeft = code.scrollLeft;
}

function select(index) {
  if (!shown) return;
  active = index;
  drawCode();
  document.querySelectorAll('#findings button').forEach((b, i) => b.classList.toggle('active', i === index));
  const lineHeight = parseFloat(getComputedStyle(code).lineHeight);
  code.scrollTop = Math.max(0, (shown.findings[index].line - 4) * lineHeight);
  syncScroll();
}

// The results

function shorten(text) {
  // Not between the two halves of a character.
  return text.length > 240 ? text.slice(0, 240).replace(/[\uD800-\uDBFF]$/, '') + '…' : text;
}

function render(result, time) {
  shown = result;
  active = -1;
  drawCode();
  $('time').textContent = `${Math.max(1, Math.round(time))} ms`;

  $('errors').replaceChildren(...result.errors.map(e => {
    const place = [e.line && `line ${e.line}`, e.rule].filter(Boolean).join(', ');
    return element('li', '', place ? `${place}: ${e.message}` : e.message);
  }));

  const word = kind === 'rules' ? 'finding' : 'match';
  const count = result.total === 1 ? `1 ${word}` : `${result.total.toLocaleString('en')} ${word}${word === 'match' ? 'es' : 's'}`;
  const broken = result.syntaxErrors.length;
  $('summary').textContent = count +
    (result.total > result.findings.length ? `, the first ${result.findings.length.toLocaleString('en')} shown` : '') +
    (broken ? `, ${plural(broken, 'syntax error')} in the code` : '');

  $('findings').replaceChildren(...result.findings.map((finding, i) => {
    const item = element('li');
    const button = element('button');
    button.type = 'button';
    const head = element('span', 'head');
    head.append(element('span', 'at', `${finding.line}:${finding.column}`));
    if (kind === 'rules') {
      head.append(
        element('span', `severity ${finding.severity.toLowerCase()}`, finding.severity.toLowerCase()),
        element('span', 'at', finding.rule + (finding.ignored ? ' (suppressed)' : '')),
      );
    }
    button.append(head);
    if (finding.message) button.append(element('span', 'message', finding.message));
    button.append(element('span', 'excerpt', shorten(code.value.slice(finding.from, finding.to))));
    if (kind === 'pattern' && finding.captures.length) {
      const captures = element('span', 'captures');
      finding.captures.forEach((c, j) => captures.append(j ? '   ' : '', element('b', '', c.name), ` = ${c.text}`));
      button.append(captures);
    }
    if (finding.fix !== undefined) button.append(element('span', 'replacement', `fix: ${finding.fix}`));
    button.addEventListener('click', () => select(i));
    item.append(button);
    return item;
  }));

  $('fix').hidden = !result.fixes;
  $('fix').textContent = `Apply ${result.fixes === 1 ? '1 fix' : `${result.fixes} fixes`}`;
}

// Controls

function fillExamples() {
  $('example').replaceChildren(...languages[language].examples[kind].map((e, i) => {
    const option = element('option', '', e.name);
    option.value = i;
    return option;
  }));
  $('example').value = drafts[language].chosen[kind];
}

function show(next, focus) {
  kind = next;
  for (const name of ['pattern', 'rules']) {
    const tab = $(`tab-${name}`);
    tab.setAttribute('aria-selected', name === kind);
    tab.tabIndex = name === kind ? 0 : -1;
    $(`panel-${name}`).hidden = name !== kind;
    if (focus && name === kind) tab.focus();
  }
  fillExamples();
  drawQuery();
  run();
}

function initLanguageControls() {
  const groups = new Map();
  for (const [id, info] of Object.entries(languages)) {
    const group = info.group || 'Other';
    if (!groups.has(group)) groups.set(group, []);
    groups.get(group).push([id, info]);
  }
  const select = $('language-select');
  select.replaceChildren(...[...groups.entries()].map(([label, entries]) => {
    const optgroup = document.createElement('optgroup');
    optgroup.label = label;
    for (const [id, info] of entries) {
      const opt = element('option', '', info.name);
      opt.value = id;
      optgroup.append(opt);
    }
    return optgroup;
  }));
  $('quick-languages').replaceChildren(...featuredLanguages.map(id => {
    const btn = element('button', '', languages[id].name);
    btn.type = 'button';
    btn.dataset.language = id;
    btn.setAttribute('aria-pressed', 'false');
    btn.addEventListener('click', () => {
      changeLanguage(id);
      history.replaceState(null, '', `#${id}`);
    });
    return btn;
  }));
}

// Fill the page with what it had for the language.
function openLanguage(name) {
  language = name;
  const draft = drafts[language];
  code.value = draft.code;
  code.scrollTop = code.scrollLeft = 0;
  fields.pattern.value = draft.pattern;
  fields.rules.value = draft.rules;
  document.querySelectorAll('.language').forEach(node => { node.textContent = languages[language].name; });
  $('language-select').value = language;
  document.querySelectorAll('#quick-languages button').forEach(btn => {
    btn.setAttribute('aria-pressed', btn.dataset.language === language ? 'true' : 'false');
  });
}

function changeLanguage(name) {
  if (name === language) return;
  Object.assign(drafts[language], { code: code.value, pattern: fields.pattern.value, rules: fields.rules.value });
  openLanguage(name);
  // The marks and results are those of the other language until the new ones are there.
  $('findings').replaceChildren();
  $('errors').replaceChildren();
  $('fix').hidden = true;
  show(kind);
  drawCode();
}

for (const name of ['pattern', 'rules']) {
  $(`tab-${name}`).addEventListener('click', () => show(name));
  $(`tab-${name}`).addEventListener('keydown', event => {
    if (event.key === 'ArrowLeft' || event.key === 'ArrowRight') show(name === 'rules' ? 'pattern' : 'rules', true);
  });
  fields[name].addEventListener('input', () => {
    drawQuery();
    runSoon();
  });
  fields[name].addEventListener('scroll', syncQuery);
}
$('example').addEventListener('change', event => {
  const index = Number(event.target.value);
  drafts[language].chosen[kind] = index;
  fields[kind].value = languages[language].examples[kind][index].text;
  drawQuery();
  run();
});
$('language-select').addEventListener('change', event => {
  changeLanguage(event.target.value);
  history.replaceState(null, '', `#${language}`);
});
addEventListener('hashchange', () => {
  const name = location.hash.slice(1);
  if (Object.hasOwn(languages, name)) changeLanguage(name);
});
$('fix').addEventListener('click', () => {
  if (shown?.fixed === undefined) return;
  code.value = shown.fixed;
  runSoon();
});
code.addEventListener('input', runSoon);
code.addEventListener('scroll', syncScroll);

initLanguageControls();
openLanguage(language);
startWorker();
show('pattern');
