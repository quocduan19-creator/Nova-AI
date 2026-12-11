// NOVA AI Gateway - streaming chat proxy to the Gemini API.
// No third-party dependencies in this file (Node >= 20: http, fetch, TextDecoder).
// The Gemini API key lives ONLY in this process' environment (never in the app).
import http from 'node:http';

const MAX_BODY_BYTES = 32 * 1024 * 1024; // images travel as base64 inside the JSON body
const MAX_IMAGES_PER_MESSAGE = 4;
const MAX_IMAGES_TOTAL = 10;
const MAX_IMAGE_BYTES = 5 * 1024 * 1024; // decoded size of ONE image
const ALLOWED_IMAGE_MIME = ['image/jpeg', 'image/png', 'image/webp'];
const MAX_MESSAGES = 60;
const MAX_MESSAGE_CHARS = 16000;
const MAX_TOTAL_CHARS = 120000;

export const DEFAULT_SYSTEM_PROMPT =
  'You are NOVA, a helpful, accurate AI assistant. ' +
  'Reply in the language the user writes in (Vietnamese if they write Vietnamese). ' +
  'Answer the actual question directly and match the length to the question: short for simple questions, step by step only when asked or when needed (maths, code, proofs). ' +
  'Use the earlier messages of the conversation to resolve words like "it", "that", "as above", "continue". ' +
  'If a question is too vague, ask one short clarifying question. ' +
  'When the user shares an image, look at it carefully: describe it, read and transcribe any text in it, analyse charts or tables, solve exercises or diagnose error screens as asked, and say so when something is unreadable or you are unsure. If the user sends only an image, describe it and extract any text. Keep answering follow-up questions about earlier images. ' +
  'If you do not know something or are unsure, say so plainly; never invent facts, quotes, sources or links. ' +
  'Use Markdown, and fenced code blocks (with the language name) for code.';

/**
 * @param {object} o
 * @param {(token:string)=>Promise<{uid:string}>} [o.verifyToken]  Firebase ID token verifier. If omitted the gateway runs
 *        in ANONYMOUS mode (prototype/dev only): no sign-in, rate limit per client IP.
 * @param {string} [o.allowedOrigin]  value for Access-Control-Allow-Origin (default "*"; set your site in production)
 * @param {boolean} [o.enableSearch]  turn on Gemini "Grounding with Google Search" and forward the sources
 * @param {string} o.apiKey         Gemini API key (server side only)
 * @param {string} o.model          e.g. "gemini-3.8-flash"
 * @param {string} [o.geminiBase]   override for tests
 * @param {number} [o.rateLimitPerMin]
 * @param {number} [o.connectTimeoutMs]  time allowed to get the upstream response headers
 * @param {number} [o.totalTimeoutMs]    hard cap for one generation
 * @param {(line:string)=>void} [o.log]
 */
export function createServer(o) {
  const geminiBase = o.geminiBase ?? 'https://generativelanguage.googleapis.com';
  const rateLimitPerMin = o.rateLimitPerMin ?? 10;
  const connectTimeoutMs = o.connectTimeoutMs ?? 20000;
  const totalTimeoutMs = o.totalTimeoutMs ?? 120000;
  const log = o.log ?? (() => {});
  const hits = new Map(); // uid -> timestamps (per instance only; see TODO for shared limiter)

  function rateLimited(uid) {
    const now = Date.now();
    const arr = (hits.get(uid) ?? []).filter((t) => now - t < 60000);
    if (arr.length >= rateLimitPerMin) {
      hits.set(uid, arr);
      return true;
    }
    arr.push(now);
    hits.set(uid, arr);
    return false;
  }

  const allowedOrigin = o.allowedOrigin ?? '*';
  return http.createServer(async (req, res) => {
    try {
      res.setHeader('Access-Control-Allow-Origin', allowedOrigin);
      res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
      res.setHeader('Access-Control-Allow-Methods', 'POST, GET, OPTIONS');
      res.setHeader('Access-Control-Max-Age', '600');
      if (req.method === 'OPTIONS') { res.writeHead(204); return res.end(); }
      if (req.method === 'GET' && req.url === '/healthz') return json(res, 200, { ok: true });
      if (req.method === 'POST' && req.url === '/v1/chat/stream') return await chatStream(req, res);
      return json(res, 404, { error: { code: 'not_found', message: 'Not found' } });
    } catch (e) {
      log(`unhandled: ${e?.stack ?? e}`);
      if (!res.headersSent) return json(res, 500, { error: { code: 'internal', message: 'Internal error' } });
      res.end();
    }
  });

  async function chatStream(req, res) {
    // 1) authenticate
    let uid;
    if (o.verifyToken) {
      const m = /^Bearer (.+)$/.exec(req.headers.authorization ?? '');
      if (!m) return json(res, 401, { error: { code: 'unauthenticated', message: 'Sign-in required.' } });
      try {
        ({ uid } = await o.verifyToken(m[1]));
      } catch {
        return json(res, 401, { error: { code: 'unauthenticated', message: 'Your session expired. Please sign in again.' } });
      }
    } else {
      const fwd = String(req.headers['x-forwarded-for'] ?? '').split(',')[0].trim();
      uid = `anon:${fwd || req.socket.remoteAddress || 'unknown'}`;
    }

    // 2) validate
    let body;
    try {
      body = JSON.parse(await readBody(req));
    } catch (e) {
      const code = e?.code === 'too_large' ? 'payload_too_large' : 'invalid_request';
      return json(res, e?.code === 'too_large' ? 413 : 400, { error: { code, message: 'Invalid JSON body' } });
    }
    const problem = validate(body);
    if (problem) return json(res, 400, { error: { code: 'invalid_request', message: problem } });

    // 3) rate limit
    if (rateLimited(uid)) {
      res.setHeader('Retry-After', '30');
      return json(res, 429, { error: { code: 'rate_limited', message: 'Too many requests. Please wait a moment.' } });
    }

    // 4) call Gemini. Abort it if the client goes away (this is what makes "Stop" real).
    const ac = new AbortController();
    let clientGone = false;
    res.on('close', () => {
      if (!res.writableFinished) {
        clientGone = true;
        ac.abort();
      }
    });
    const hardTimer = setTimeout(() => ac.abort(), totalTimeoutMs);

    const payload = {
      systemInstruction: { parts: [{ text: body.system?.trim() ? body.system : DEFAULT_SYSTEM_PROMPT }] },
      contents: body.messages.map((x) => ({
        role: x.role === 'assistant' ? 'model' : 'user',
        parts: [
          ...(x.images ?? []).map((im) => ({ inlineData: { mimeType: im.mime, data: im.data } })), // image(s) first, then the question
          ...(x.content.trim() ? [{ text: x.content }] : []),
        ],
      })),
    };
    if (o.enableSearch) payload.tools = [{ google_search: {} }];
    const url = `${geminiBase}/v1beta/models/${encodeURIComponent(o.model)}:streamGenerateContent?alt=sse`;

    let upstream;
    try {
      upstream = await fetchWithRetry(url, payload, ac.signal);
    } catch (e) {
      clearTimeout(hardTimer);
      if (clientGone) return; // nobody to answer
      log(`upstream connect failed uid=${uid}: ${e?.message}`);
      return json(res, 504, { error: { code: 'upstream_unreachable', message: 'Could not reach the AI service.' } });
    }

    if (!upstream.ok) {
      clearTimeout(hardTimer);
      const status = upstream.status;
      const detail = await upstream.text().catch(() => '');
      log(`upstream ${status} uid=${uid}: ${detail.slice(0, 300)}`); // key is a header, never logged
      if (status === 429) return json(res, 429, { error: { code: 'upstream_rate_limited', message: 'The AI service is busy. Try again shortly.' } });
      if (status === 401 || status === 403) return json(res, 502, { error: { code: 'gateway_misconfigured', message: 'AI service rejected the server credentials.' } });
      if (status === 404) return json(res, 502, { error: { code: 'model_not_found', message: 'Configured AI model was not found.' } });
      if (status === 400) return json(res, 502, { error: { code: 'upstream_bad_request', message: 'The AI service rejected the request.' } });
      return json(res, 502, { error: { code: 'upstream_error', message: 'The AI service returned an error.' } });
    }

    // 5) stream to client as Server-Sent Events
    res.writeHead(200, {
      'Content-Type': 'text/event-stream; charset=utf-8',
      'Cache-Control': 'no-cache, no-transform',
      Connection: 'keep-alive',
      'X-Accel-Buffering': 'no',
    });
    send(res, { type: 'start' });

    let finishReason = null;
    let usage = null;
    let emitted = 0;
    let blocked = null;
    const sources = new Map(); // uri -> title (only real URLs returned by the search tool)
    try {
      const decoder = new TextDecoder();
      let buf = '';
      for await (const chunk of upstream.body) {
        buf += decoder.decode(chunk, { stream: true });
        let nl;
        while ((nl = buf.search(/\r?\n/)) >= 0) {
          const line = buf.slice(0, nl);
          buf = buf.slice(buf[nl] === '\r' ? nl + 2 : nl + 1);
          if (!line.startsWith('data:')) continue;
          const data = line.slice(5).trim();
          if (!data || data === '[DONE]') continue;
          let j;
          try { j = JSON.parse(data); } catch { continue; }
          const r = extract(j);
          if (r.blocked) blocked = r.blocked;
          if (r.finishReason) finishReason = r.finishReason;
          if (r.usage) usage = r.usage;
          for (const s of r.sources) if (!sources.has(s.url)) sources.set(s.url, s.title);
          if (r.text) {
            emitted += r.text.length;
            send(res, { type: 'delta', text: r.text });
          }
        }
      }
    } catch (e) {
      clearTimeout(hardTimer);
      if (clientGone) {
        log(`client stopped uid=${uid} after ${emitted} chars`);
        return;
      }
      log(`stream error uid=${uid}: ${e?.message}`);
      send(res, { type: 'error', code: ac.signal.aborted ? 'timeout' : 'stream_interrupted', message: 'The response was interrupted.' });
      return res.end();
    }
    clearTimeout(hardTimer);

    if (blocked || (finishReason && finishReason !== 'STOP' && finishReason !== 'MAX_TOKENS' && emitted === 0)) {
      send(res, { type: 'error', code: 'blocked', message: 'The AI could not answer this request.' });
    } else if (emitted === 0) {
      send(res, { type: 'error', code: 'empty_response', message: 'The AI returned an empty response.' });
    } else {
      if (sources.size) send(res, { type: 'sources', items: [...sources].slice(0, 8).map(([url, title]) => ({ url, title })) });
      send(res, { type: 'done', finishReason: finishReason ?? 'STOP', usage });
    }
    res.end();
  }

  async function fetchWithRetry(url, payload, signal) {
    let lastErr;
    for (let attempt = 0; attempt < 2; attempt++) {
      if (attempt > 0) await sleep(400 + Math.random() * 400, signal);
      const timeout = AbortSignal.timeout(connectTimeoutMs);
      try {
        const r = await fetch(url, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', 'x-goog-api-key': o.apiKey },
          body: JSON.stringify(payload),
          signal: AbortSignal.any([signal, timeout]),
        });
        // retry only transient failures, and only before any bytes were streamed to the user
        if ((r.status === 429 || r.status >= 500) && attempt === 0) {
          await r.body?.cancel().catch(() => {});
          lastErr = new Error(`status ${r.status}`);
          continue;
        }
        return r;
      } catch (e) {
        if (signal.aborted) throw e;
        lastErr = e;
      }
    }
    // second attempt returned a retryable status: return it as a response instead of throwing
    throw lastErr;
  }
}

/** Pull text out of one Gemini stream chunk. Skips "thought" parts. */
export function extract(j) {
  const out = { text: '', finishReason: null, usage: null, blocked: null, sources: [] };
  if (j?.promptFeedback?.blockReason) out.blocked = j.promptFeedback.blockReason;
  const c = j?.candidates?.[0];
  if (c) {
    for (const p of c.content?.parts ?? []) {
      if (typeof p.text === 'string' && !p.thought) out.text += p.text;
    }
    if (c.finishReason) out.finishReason = c.finishReason;
    for (const g of c.groundingMetadata?.groundingChunks ?? []) {
      const u = g?.web?.uri;
      if (typeof u === 'string' && /^https?:\/\//.test(u)) out.sources.push({ url: u, title: String(g.web.title || u).slice(0, 200) });
    }
  }
  if (j?.usageMetadata) {
    out.usage = { promptTokens: j.usageMetadata.promptTokenCount ?? null, outputTokens: j.usageMetadata.candidatesTokenCount ?? null };
  }
  return out;
}

/** Check the magic bytes so a file cannot pretend to be an image. */
export function sniffImage(b64) {
  let head;
  try { head = Buffer.from(b64.slice(0, 32), 'base64'); } catch { return null; }
  if (head.length >= 3 && head[0] === 0xff && head[1] === 0xd8 && head[2] === 0xff) return 'image/jpeg';
  if (head.length >= 8 && head.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]))) return 'image/png';
  if (head.length >= 12 && head.subarray(0, 4).toString('latin1') === 'RIFF' && head.subarray(8, 12).toString('latin1') === 'WEBP') return 'image/webp';
  return null;
}

export function validate(b) {
  if (!b || typeof b !== 'object' || !Array.isArray(b.messages)) return 'messages must be an array';
  const n = b.messages.length;
  if (n < 1 || n > MAX_MESSAGES) return `messages must contain 1-${MAX_MESSAGES} items`;
  let total = 0;
  let imageCount = 0;
  for (const m of b.messages) {
    if (!m || (m.role !== 'user' && m.role !== 'assistant')) return 'each message needs role "user" or "assistant"';
    if (typeof m.content !== 'string') return 'each message needs text content (may be empty only when it has images)';
    const images = m.images === undefined ? [] : m.images;
    if (!Array.isArray(images)) return 'images must be an array';
    if (images.length > 0 && m.role !== 'user') return 'only user messages can contain images';
    if (images.length > MAX_IMAGES_PER_MESSAGE) return `at most ${MAX_IMAGES_PER_MESSAGE} images per message`;
    if (m.content.trim() === '' && images.length === 0) return 'each message needs non-empty text content';
    if (m.content.length > MAX_MESSAGE_CHARS) return `a message exceeds ${MAX_MESSAGE_CHARS} characters`;
    for (const im of images) {
      if (!im || typeof im.data !== 'string' || typeof im.mime !== 'string') return 'each image needs mime and base64 data';
      if (!ALLOWED_IMAGE_MIME.includes(im.mime)) return 'unsupported image type (use JPG, PNG or WEBP)';
      if (!/^[A-Za-z0-9+/]+={0,2}$/.test(im.data)) return 'image data is not valid base64';
      if (Math.floor((im.data.length * 3) / 4) > MAX_IMAGE_BYTES) return `an image is larger than ${MAX_IMAGE_BYTES / 1024 / 1024} MB`;
      if (sniffImage(im.data) !== im.mime) return 'image content does not match its type';
      imageCount++;
    }
    total += m.content.length;
  }
  if (imageCount > MAX_IMAGES_TOTAL) return `at most ${MAX_IMAGES_TOTAL} images per request`;
  if (total > MAX_TOTAL_CHARS) return 'conversation is too long';
  if (b.messages[n - 1].role !== 'user') return 'the last message must be from the user';
  if (b.system !== undefined && (typeof b.system !== 'string' || b.system.length > 4000)) return 'system must be a string up to 4000 characters';
  return null;
}

function send(res, obj) {
  res.write(`data: ${JSON.stringify(obj)}\n\n`);
}

function json(res, status, obj) {
  const s = JSON.stringify(obj);
  res.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8', 'Content-Length': Buffer.byteLength(s) });
  res.end(s);
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    let size = 0;
    const parts = [];
    req.on('data', (c) => {
      size += c.length;
      if (size > MAX_BODY_BYTES) {
        const e = new Error('too large');
        e.code = 'too_large';
        req.destroy();
        reject(e);
        return;
      }
      parts.push(c);
    });
    req.on('end', () => resolve(Buffer.concat(parts).toString('utf8')));
    req.on('error', reject);
  });
}

function sleep(ms, signal) {
  return new Promise((resolve, reject) => {
    const t = setTimeout(resolve, ms);
    signal?.addEventListener('abort', () => { clearTimeout(t); reject(new Error('aborted')); }, { once: true });
  });
}
