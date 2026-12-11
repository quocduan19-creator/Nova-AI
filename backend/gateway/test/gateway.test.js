// Integration tests for the gateway. The "Gemini" here is a LOCAL TEST DOUBLE that speaks the
// same SSE wire format; it only exists inside this test file. It proves the gateway's own
// behaviour (streaming, abort-on-stop, context mapping, retry, errors, rate limit).
// It does NOT prove anything about the real Gemini service or your API key.
import test from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { createServer, extract, validate } from '../src/server.js';

const KEY = 'test-key-123';

function sse(obj) {
  return `data: ${JSON.stringify(obj)}\r\n\r\n`;
}
const textChunk = (t, extra = {}) => ({ candidates: [{ content: { role: 'model', parts: [{ text: t }] }, ...extra }] });

/** Start a fake Gemini. `handler(req, res, state)` decides what to do. */
async function startFake(handler) {
  const state = { requests: [], closedEarly: 0, completed: 0 };
  const srv = http.createServer(async (req, res) => {
    let body = '';
    for await (const c of req) body += c;
    const parsed = body ? JSON.parse(body) : null;
    state.requests.push({ url: req.url, headers: req.headers, body: parsed });
    res.on('close', () => (res.writableFinished ? state.completed++ : state.closedEarly++));
    handler(req, res, state, parsed);
  });
  await new Promise((r) => srv.listen(0, '127.0.0.1', r));
  return { srv, state, base: `http://127.0.0.1:${srv.address().port}` };
}

async function startGateway(fakeBase, opts = {}) {
  const srv = createServer({
    apiKey: KEY,
    model: 'fake-model',
    geminiBase: fakeBase,
    verifyToken: async (t) => {
      if (t.startsWith('good-')) return { uid: t.slice(5) };
      throw new Error('bad token');
    },
    ...opts,
  });
  await new Promise((r) => srv.listen(0, '127.0.0.1', r));
  return { srv, base: `http://127.0.0.1:${srv.address().port}` };
}

const close = (s) => new Promise((r) => { s.closeAllConnections?.(); s.close(r); });

function post(base, body, token = 'good-u1', signal) {
  return fetch(`${base}/v1/chat/stream`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: JSON.stringify(body),
    signal,
  });
}

async function readEvents(res) {
  const events = [];
  const dec = new TextDecoder();
  let buf = '';
  for await (const c of res.body) {
    buf += dec.decode(c, { stream: true });
    let i;
    while ((i = buf.indexOf('\n\n')) >= 0) {
      const block = buf.slice(0, i);
      buf = buf.slice(i + 2);
      if (block.startsWith('data: ')) events.push({ ...JSON.parse(block.slice(6)), at: Date.now() });
    }
  }
  return events;
}

const msgs = (...pairs) => pairs.map(([role, content]) => ({ role, content }));

test('rejects missing / invalid token with 401', async () => {
  const f = await startFake((q, r) => r.end());
  const g = await startGateway(f.base);
  try {
    assert.equal((await post(g.base, { messages: msgs(['user', 'hi']) }, null)).status, 401);
    assert.equal((await post(g.base, { messages: msgs(['user', 'hi']) }, 'bad')).status, 401);
    assert.equal(f.state.requests.length, 0, 'must not call Gemini when unauthenticated');
  } finally { await close(g.srv); await close(f.srv); }
});

test('validates request body', async () => {
  const f = await startFake((q, r) => r.end());
  const g = await startGateway(f.base);
  try {
    for (const bad of [
      {},
      { messages: [] },
      { messages: msgs(['assistant', 'x']) },
      { messages: msgs(['user', '   ']) },
      { messages: [{ role: 'system', content: 'x' }] },
      { messages: msgs(['user', 'x'.repeat(16001)]) },
    ]) {
      const r = await post(g.base, bad);
      assert.equal(r.status, 400, JSON.stringify(bad).slice(0, 60));
      assert.equal((await r.json()).error.code, 'invalid_request');
    }
    assert.equal(f.state.requests.length, 0);
  } finally { await close(g.srv); await close(f.srv); }
});

test('streams deltas progressively, sends key only upstream, maps context + roles', async () => {
  const f = await startFake((req, res) => {
    res.writeHead(200, { 'Content-Type': 'text/event-stream' });
    const parts = ['Xin ', 'chào ', 'bạn'];
    let i = 0;
    const tick = () => {
      if (i < parts.length) { res.write(sse(textChunk(parts[i++]))); setTimeout(tick, 120); }
      else { res.write(sse({ ...textChunk('', { finishReason: 'STOP' }), usageMetadata: { promptTokenCount: 7, candidatesTokenCount: 3 } })); res.end(); }
    };
    tick();
  });
  const g = await startGateway(f.base);
  try {
    const res = await post(g.base, {
      messages: msgs(['user', 'câu 1'], ['assistant', 'trả lời 1'], ['user', 'câu 2']),
      system: 'Be brief.',
    });
    assert.equal(res.status, 200);
    assert.match(res.headers.get('content-type'), /text\/event-stream/);
    const ev = await readEvents(res);
    assert.equal(ev[0].type, 'start');
    const deltas = ev.filter((e) => e.type === 'delta');
    assert.equal(deltas.map((d) => d.text).join(''), 'Xin chào bạn');
    assert.ok(deltas[2].at - deltas[0].at >= 150, 'deltas must arrive over time, not all at once');
    const done = ev.at(-1);
    assert.equal(done.type, 'done');
    assert.deepEqual(done.usage, { promptTokens: 7, outputTokens: 3 });

    const up = f.state.requests[0];
    assert.equal(up.headers['x-goog-api-key'], KEY);
    assert.match(up.url, /\/v1beta\/models\/fake-model:streamGenerateContent\?alt=sse$/);
    assert.deepEqual(up.body.contents.map((c) => c.role), ['user', 'model', 'user']);
    assert.equal(up.body.contents[1].parts[0].text, 'trả lời 1');
    assert.equal(up.body.systemInstruction.parts[0].text, 'Be brief.');
    // the key must never be sent to the client
    assert.ok(!JSON.stringify(ev).includes(KEY));
  } finally { await close(g.srv); await close(f.srv); }
});

test('STOP: client disconnect aborts the upstream generation', async () => {
  const f = await startFake((req, res) => {
    res.writeHead(200, { 'Content-Type': 'text/event-stream' });
    const iv = setInterval(() => res.write(sse(textChunk('tick '))), 50); // would run "forever"
    res.on('close', () => clearInterval(iv));
  });
  const g = await startGateway(f.base);
  try {
    const ac = new AbortController();
    const res = await post(g.base, { messages: msgs(['user', 'write a long essay']) }, 'good-u1', ac.signal);
    const reader = res.body.getReader();
    let got = '';
    while (!got.includes('tick')) got += new TextDecoder().decode((await reader.read()).value);
    ac.abort(); // the app's Stop button == closing the connection
    await assert.rejects(reader.read());
    const t0 = Date.now();
    while (f.state.closedEarly === 0 && Date.now() - t0 < 2000) await new Promise((r) => setTimeout(r, 25));
    assert.equal(f.state.closedEarly, 1, 'gateway must cancel the upstream request after stop');
  } finally { await close(g.srv); await close(f.srv); }
});

test('retries once on upstream 429 before streaming', async () => {
  let n = 0;
  const f = await startFake((req, res) => {
    if (n++ === 0) { res.writeHead(429); return res.end('{"error":{}}'); }
    res.writeHead(200, { 'Content-Type': 'text/event-stream' });
    res.write(sse(textChunk('ok', { finishReason: 'STOP' })));
    res.end();
  });
  const g = await startGateway(f.base);
  try {
    const ev = await readEvents(await post(g.base, { messages: msgs(['user', 'hi']) }));
    assert.equal(ev.filter((e) => e.type === 'delta').map((e) => e.text).join(''), 'ok');
    assert.equal(f.state.requests.length, 2);
  } finally { await close(g.srv); await close(f.srv); }
});

test('maps persistent upstream failures to clean JSON errors (no upstream detail leaked)', async () => {
  for (const [status, code] of [[500, 'upstream_error'], [403, 'gateway_misconfigured'], [404, 'model_not_found'], [429, 'upstream_rate_limited']]) {
    const f = await startFake((req, res) => { res.writeHead(status); res.end(`secret-detail-${KEY}`); });
    const g = await startGateway(f.base);
    try {
      const res = await post(g.base, { messages: msgs(['user', 'hi']) });
      const body = await res.json();
      assert.equal(body.error.code, code, `status ${status}`);
      assert.ok(!JSON.stringify(body).includes('secret-detail'));
    } finally { await close(g.srv); await close(f.srv); }
  }
});

test('safety block / empty answer become error events', async () => {
  const f = await startFake((req, res) => {
    res.writeHead(200, { 'Content-Type': 'text/event-stream' });
    res.write(sse({ promptFeedback: { blockReason: 'SAFETY' } }));
    res.end();
  });
  const g = await startGateway(f.base);
  try {
    const ev = await readEvents(await post(g.base, { messages: msgs(['user', 'hi']) }));
    assert.equal(ev.at(-1).type, 'error');
    assert.equal(ev.at(-1).code, 'blocked');
  } finally { await close(g.srv); await close(f.srv); }
});

test('upstream dropping mid-stream yields an error event', async () => {
  const f = await startFake((req, res) => {
    res.writeHead(200, { 'Content-Type': 'text/event-stream' });
    res.write(sse(textChunk('par')));
    setTimeout(() => res.destroy(), 100);
  });
  const g = await startGateway(f.base);
  try {
    const ev = await readEvents(await post(g.base, { messages: msgs(['user', 'hi']) }));
    assert.equal(ev.filter((e) => e.type === 'delta').map((e) => e.text).join(''), 'par');
    assert.equal(ev.at(-1).type, 'error');
    assert.equal(ev.at(-1).code, 'stream_interrupted');
  } finally { await close(g.srv); await close(f.srv); }
});

test('per-user rate limit returns 429', async () => {
  const f = await startFake((req, res) => {
    res.writeHead(200, { 'Content-Type': 'text/event-stream' });
    res.write(sse(textChunk('a', { finishReason: 'STOP' })));
    res.end();
  });
  const g = await startGateway(f.base, { rateLimitPerMin: 2 });
  try {
    for (let i = 0; i < 2; i++) await readEvents(await post(g.base, { messages: msgs(['user', 'hi']) }));
    const third = await post(g.base, { messages: msgs(['user', 'hi']) });
    assert.equal(third.status, 429);
    assert.equal((await third.json()).error.code, 'rate_limited');
    // another user is unaffected
    assert.equal((await post(g.base, { messages: msgs(['user', 'hi']) }, 'good-u2')).status, 200);
  } finally { await close(g.srv); await close(f.srv); }
});

test('extract() skips thought parts; validate() unit checks', () => {
  const r = extract({ candidates: [{ content: { parts: [{ text: 'hidden', thought: true }, { text: 'shown' }] }, finishReason: 'STOP' }] });
  assert.equal(r.text, 'shown');
  assert.equal(validate({ messages: msgs(['user', 'ok']) }), null);
});

// ---- anonymous (prototype) mode, CORS and search sources ----
test('anonymous mode: no token needed, CORS headers, preflight, sources forwarded', async () => {
  const fake = await startFake((req, res, st, body) => {
    res.writeHead(200, { 'content-type': 'text/event-stream' });
    res.write(sse(textChunk('hi', { finishReason: 'STOP', groundingMetadata: { groundingChunks: [
      { web: { uri: 'https://example.org/x', title: 'X' } }, { web: { uri: 'javascript:alert(1)', title: 'bad' } }] } })));
    res.end();
  });
  const srv = createServer({ apiKey: KEY, model: 'm', geminiBase: fake.base, enableSearch: true });
  await new Promise((r) => srv.listen(0, '127.0.0.1', r));
  const base = `http://127.0.0.1:${srv.address().port}`;
  const pre = await fetch(`${base}/v1/chat/stream`, { method: 'OPTIONS' });
  assert.equal(pre.status, 204);
  assert.equal(pre.headers.get('access-control-allow-origin'), '*');
  const r = await fetch(`${base}/v1/chat/stream`, { method: 'POST', body: JSON.stringify({ messages: [{ role: 'user', content: 'q' }] }) });
  assert.equal(r.status, 200);
  const txt = await r.text();
  assert.match(txt, /"type":"sources"/);
  assert.match(txt, /example\.org/);
  assert.doesNotMatch(txt, /javascript:/);
  assert.deepEqual(fake.state.requests[0].body.tools, [{ google_search: {} }]);
  srv.close(); fake.srv.close();
});

// ---- image (vision) support ----
const PNG_1PX = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
const JPG_B64 = Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0, 16, 0x4a, 0x46, 0x49, 0x46, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0]).toString('base64');
const WEBP_B64 = Buffer.concat([Buffer.from('RIFF'), Buffer.from([4, 0, 0, 0]), Buffer.from('WEBPVP8 ')]).toString('base64');

test('validate(): images accepted/rejected correctly', () => {
  const ok = (images, content = '') => validate({ messages: [{ role: 'user', content, images }] });
  assert.equal(ok([{ mime: 'image/png', data: PNG_1PX }]), null, 'image-only message is allowed');
  assert.equal(ok([{ mime: 'image/jpeg', data: JPG_B64 }, { mime: 'image/webp', data: WEBP_B64 }], 'what is this?'), null);
  assert.match(ok([], ''), /non-empty/);
  assert.match(ok([{ mime: 'image/gif', data: PNG_1PX }]), /unsupported/);
  assert.match(ok([{ mime: 'image/jpeg', data: PNG_1PX }]), /does not match/, 'png bytes labelled as jpeg');
  assert.match(ok([{ mime: 'image/png', data: 'not base64!!' }]), /base64/);
  assert.match(ok(Array(5).fill({ mime: 'image/png', data: PNG_1PX })), /at most 4/);
  assert.match(ok([{ mime: 'image/png', data: 'iVBORw0KGgo' + 'A'.repeat(7 * 1024 * 1024) }]), /larger than/);
  assert.match(validate({ messages: [{ role: 'assistant', content: 'x', images: [{ mime: 'image/png', data: PNG_1PX }] }, { role: 'user', content: 'q' }] }), /only user/);
});

test('images are forwarded to Gemini as inlineData before the text, history keeps its images', async () => {
  const fake = await startFake((req, res) => {
    res.writeHead(200, { 'content-type': 'text/event-stream' });
    res.write(sse(textChunk('ok', { finishReason: 'STOP' })));
    res.end();
  });
  const srv = createServer({ apiKey: KEY, model: 'm', geminiBase: fake.base });
  await new Promise((r) => srv.listen(0, '127.0.0.1', r));
  const base = `http://127.0.0.1:${srv.address().port}`;
  const body = { messages: [
    { role: 'user', content: 'read this', images: [{ mime: 'image/png', data: PNG_1PX }, { mime: 'image/jpeg', data: JPG_B64 }] },
    { role: 'assistant', content: 'It says hello.' },
    { role: 'user', content: 'and the second picture?' },
  ] };
  const r = await fetch(`${base}/v1/chat/stream`, { method: 'POST', body: JSON.stringify(body) });
  assert.equal(r.status, 200);
  await r.text();
  const c = fake.state.requests[0].body.contents;
  assert.deepEqual(c[0].parts.map((p) => p.inlineData?.mimeType ?? 'text'), ['image/png', 'image/jpeg', 'text']);
  assert.equal(c[0].parts[0].inlineData.data, PNG_1PX);
  assert.equal(c[2].parts.length, 1);
  const bad = await fetch(`${base}/v1/chat/stream`, { method: 'POST', body: JSON.stringify({ messages: [{ role: 'user', content: 'x', images: [{ mime: 'image/png', data: JPG_B64 }] }] }) });
  assert.equal(bad.status, 400);
  assert.equal(fake.state.requests.length, 1, 'invalid image never reaches the AI');
  srv.close(); fake.srv.close();
});
