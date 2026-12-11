import { createServer } from './server.js';

const apiKey = process.env.GEMINI_API_KEY?.trim();
if (!apiKey) {
  console.error(
    'GEMINI_API_KEY is not set.\n' +
      'Get a key at https://aistudio.google.com/apikey, then set it as an environment variable or a Cloud Run secret.\n' +
      'See backend/SETUP.md.',
  );
  process.exit(1);
}

const model = process.env.GEMINI_MODEL || 'gemini-3.8-flash';
const port = Number(process.env.PORT || 8080);
const anonymous = process.env.ALLOW_ANONYMOUS === 'true';

let verifyToken;
if (anonymous) {
  console.warn('WARNING: ALLOW_ANONYMOUS=true -> no sign-in. Use only for the web prototype / local testing. Set ALLOWED_ORIGIN and keep the rate limit low.');
} else {
  const { createFirebaseVerifier } = await import('./auth.js'); // needs firebase-admin
  verifyToken = await createFirebaseVerifier();
}

createServer({
  apiKey,
  model,
  verifyToken,
  allowedOrigin: process.env.ALLOWED_ORIGIN || '*',
  enableSearch: process.env.ENABLE_SEARCH === 'true',
  rateLimitPerMin: Number(process.env.RATE_LIMIT_PER_MIN || 10),
  log: (l) => console.log(JSON.stringify({ t: new Date().toISOString(), msg: l })),
}).listen(port, () => console.log(`NOVA gateway listening on :${port} (model ${model}, ${anonymous ? 'ANONYMOUS' : 'Firebase auth'}, search ${process.env.ENABLE_SEARCH === 'true' ? 'on' : 'off'})`));
