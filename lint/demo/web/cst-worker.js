// Runs the multi-language Tree-sitter CST & Query engine off the main thread.
import { load_language, parse } from './cst-engine.js';

const loaded = new Map(); // id -> { meta, highlightsQuery }

async function ensureLanguage(id) {
  if (loaded.has(id)) {
    return { ...loaded.get(id), cached: true, loadTime: 0 };
  }
  const t0 = performance.now();
  const response = await fetch(`./grammars/${id}.json`);
  if (!response.ok) {
    throw new Error(`Failed to fetch grammar '${id}' (HTTP ${response.status})`);
  }
  const bundle = await response.json();
  const meta = JSON.parse(load_language(id, bundle.tables));
  if (!meta.ok) {
    throw new Error(meta.error || `Could not decode grammar '${id}'`);
  }
  const loadTime = performance.now() - t0;
  const entry = { meta, highlightsQuery: bundle.highlightsQuery || '' };
  loaded.set(id, entry);
  return { ...entry, cached: false, loadTime };
}

onmessage = async ({ data: { id, lang, code, query } }) => {
  try {
    const info = await ensureLanguage(lang);
    const t0 = performance.now();
    const result = JSON.parse(parse(lang, code, query));
    if (result.error) {
      throw new Error(result.error);
    }
    const time = performance.now() - t0;
    postMessage({
      id,
      lang,
      meta: info.meta,
      highlightsQuery: info.highlightsQuery,
      cached: info.cached,
      loadTime: info.loadTime,
      time,
      result,
    });
  } catch (error) {
    postMessage({
      id,
      lang,
      error: String(error?.message || error),
    });
  }
};

postMessage({ ready: true });
