// Runs the linter away from the page, so that typing never waits for it.
import { lint, search } from './demo.js';

onmessage = ({ data: { id, kind, code, query } }) => {
  const start = performance.now();
  let result;
  try {
    const run = kind === 'rules' ? lint : search;
    result = JSON.parse(run('playground.ml', code, query));
  } catch (error) {
    result = { errors: [{ message: `The linter failed: ${error}` }], findings: [], syntaxErrors: [], total: 0, fixes: 0 };
  }
  postMessage({ id, result, time: performance.now() - start });
};
postMessage({ ready: true });
