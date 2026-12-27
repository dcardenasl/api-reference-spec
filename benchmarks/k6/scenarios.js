// k6 script of the benchmark harness (ADR 0003). One scenario per run, chosen with SCENARIO:
// health, products, create, login, plus seed (fills the empty database through the API, not measured).
// MODE=rate sends a fixed request rate (latency); MODE=concurrency keeps a fixed number of virtual users (throughput).
// Every run has a WARMUP phase and a measured DURATION phase; only the measured one is summarized.
// Environment: BASE_URL, ADMIN_EMAIL, ADMIN_PASSWORD, SCENARIO, MODE, RATE, VUS, WARMUP, DURATION, SEED_PRODUCTS,
// RUN_ID, SUMMARY_FILE.
import http from 'k6/http';
import { check } from 'k6';

const E = __ENV;
const BASE = E.BASE_URL || 'http://api:8080';
const SCENARIO = E.SCENARIO || 'health';
const MODE = E.MODE || 'rate';
const RATE = parseInt(E.RATE || '100', 10);
const VUS = parseInt(E.VUS || '20', 10);
const WARMUP = E.WARMUP || '20s';
const DURATION = E.DURATION || '60s';
const SEED_PRODUCTS = parseInt(E.SEED_PRODUCTS || '1000', 10);
const RUN_ID = E.RUN_ID || 'r0';
const JSON_HEADERS = { 'Content-Type': 'application/json' };
const EXPECTED = { health: 200, products: 200, create: 201, login: 200, seed: 201 };

http.setResponseCallback(http.expectedStatuses(EXPECTED[SCENARIO] || 200));

function phase(name, startTime, duration) {
  const tags = { phase: name };
  if (MODE === 'concurrency') {
    return { executor: 'constant-vus', vus: VUS, duration, startTime, tags, exec: 'run' };
  }
  return {
    executor: 'constant-arrival-rate', rate: RATE, timeUnit: '1s', duration, startTime, tags, exec: 'run',
    preAllocatedVUs: Math.max(10, Math.ceil(RATE / 5)), maxVUs: Math.max(50, RATE),
  };
}

function seconds(s) { return parseInt(String(s).replace('s', ''), 10); }

export const options = SCENARIO === 'seed'
  ? { scenarios: { seed: { executor: 'shared-iterations', vus: 1, iterations: 1, exec: 'seed' } }, thresholds: {} }
  : {
      scenarios: { warmup: phase('warmup', '0s', WARMUP), measure: phase('measure', `${seconds(WARMUP)}s`, DURATION) },
      // Empty-bodied thresholds make k6 keep the measured-phase sub-metrics in the summary.
      thresholds: {
        'http_req_duration{phase:measure}': ['max>=0'],
        'http_req_failed{phase:measure}': ['rate>=0'],
        'http_reqs{phase:measure}': ['count>=0'],
      },
      summaryTrendStats: ['avg', 'med', 'p(95)', 'p(99)', 'max'],
    };

function login() {
  const r = http.post(`${BASE}/api/v1/auth/login`, JSON.stringify({ email: E.ADMIN_EMAIL, password: E.ADMIN_PASSWORD }), {
    headers: JSON_HEADERS, tags: { name: 'login' }, responseCallback: http.expectedStatuses(200),
  });
  check(r, { 'login 200': (x) => x.status === 200 });
  return r.json('access_token');
}

function auth(token) { return { headers: Object.assign({ Authorization: `Bearer ${token}` }, JSON_HEADERS) }; }

export function seed() {
  const token = login();
  const cat = http.post(`${BASE}/api/v1/categories`, JSON.stringify({ name: 'bench', description: 'Benchmark category.' }), auth(token));
  if (cat.status !== 201) { throw new Error(`seed: category answered ${cat.status}`); }
  const categoryId = cat.json('id');
  for (let i = 0; i < SEED_PRODUCTS; i++) {
    const p = http.post(`${BASE}/api/v1/products`, JSON.stringify({
      sku: `SEED-${i}`, name: `Seed product ${i}`, description: 'Seeded through the API.', price_cents: 100 + i, category_id: categoryId,
    }), auth(token));
    if (p.status !== 201) { throw new Error(`seed: product ${i} answered ${p.status}`); }
  }
}

export function setup() {
  if (SCENARIO === 'seed' || SCENARIO === 'health' || SCENARIO === 'login') { return {}; }
  const token = login();
  const cats = http.get(`${BASE}/api/v1/categories?per_page=1`, auth(token));
  return { token, categoryId: cats.json('data.0.id') };
}

export function run(data) {
  let r;
  switch (SCENARIO) {
    case 'health':
      r = http.get(`${BASE}/api/v1/health`, { tags: { name: 'health' } });
      break;
    case 'products':
      r = http.get(`${BASE}/api/v1/products?page=1&per_page=20&sort=-created_at`, Object.assign(auth(data.token), { tags: { name: 'products' } }));
      break;
    case 'create': {
      const body = { sku: `B-${RUN_ID}-${__VU}-${__ITER}`, name: `Bench product ${__VU}-${__ITER}`, price_cents: 1000, category_id: data.categoryId };
      r = http.post(`${BASE}/api/v1/products`, JSON.stringify(body), Object.assign(auth(data.token), { tags: { name: 'create' } }));
      break;
    }
    case 'login':
      r = http.post(`${BASE}/api/v1/auth/login`, JSON.stringify({ email: E.ADMIN_EMAIL, password: E.ADMIN_PASSWORD }), { headers: JSON_HEADERS, tags: { name: 'login' } });
      break;
    default:
      throw new Error(`unknown scenario ${SCENARIO}`);
  }
  check(r, { 'expected status': (x) => x.status === EXPECTED[SCENARIO] });
}

// Compact summary of the measured phase, read by benchmarks/judge.py.
export function handleSummary(data) {
  if (SCENARIO === 'seed') { return {}; }
  const m = data.metrics;
  const dur = m['http_req_duration{phase:measure}'].values;
  const reqs = m['http_reqs{phase:measure}'].values;
  const failed = m['http_req_failed{phase:measure}'].values;
  // rps: k6's own rate divides by the whole test, warm-up included.
  const out = { requests: reqs.count, errors: failed.passes, rps: reqs.count / seconds(DURATION), p50_ms: dur.med, p95_ms: dur['p(95)'], p99_ms: dur['p(99)'] };
  return { [E.SUMMARY_FILE || '/out/summary.json']: JSON.stringify(out) };
}
