# NOVA AI - Project Status

Last updated: 2026-12-04

| Phase | Name | Status |
|---|---|---|
| 1 | Architecture and plan | Delivered (PHASE1_PLAN.md); some decisions still open |
| 2 | Design system and UI (22 screens) | Written. HTML prototype visually checked. Flutter UI never compiled/seen |
| 4 (part) | AI Chat + AI Gateway | Code written. Gateway tested locally (10/10). NOT run against real Gemini, Firebase or a device |
| 3, 5-11 | Real login, Voice/Vision, Docs, Memory, Billing, Security, Release, iOS | Not started |

## AI Chat: what exists (code written)
- Backend `backend/gateway` (Node, no framework): POST /v1/chat/stream. Verifies Firebase ID token, validates input, per-user rate limit (10/min, in-memory per instance), calls Gemini `streamGenerateContent?alt=sse` with the key from the server environment, relays text as SSE, retries once on 429/5xx before streaming, maps errors to clean codes, aborts the Gemini request when the client disconnects (real Stop).
- Flutter: Riverpod `ChatController` (send, stop, regenerate, newChat, open old conversation), SSE gateway client, Firestore store (`users/{uid}/conversations/{cid}/messages/{mid}`), Chat History bound to real conversations, `?c=<id>` route to reopen a conversation. Context sent to Gemini = finished turns of the conversation (roles merged to alternate, max 40 turns, 16k chars each).
- Firestore rules (`firestore.rules`), `firebase.json`, step-by-step Vietnamese setup guide `backend/SETUP.md`.
- No API key anywhere in Flutter (grep checked). The app only knows the gateway URL via `--dart-define=NOVA_GATEWAY_URL`.

## Verified (actually executed)
- Gateway integration tests `cd backend/gateway && npm test`: 10 of 10 pass. They use a LOCAL TEST DOUBLE that imitates Gemini's SSE format, so they prove the gateway's own behaviour: auth 401, validation, progressive streaming, key sent only upstream and never to the client, role/context mapping, Stop aborts the upstream request, retry on 429, error mapping without leaking details, safety-block and mid-stream-drop events, rate limit.
- UI protection check: diff of the original vs current chat_screen.dart. `_UserBubble` and `_AiBubble` identical; `_CodeBlock`, `_MsgActions`, `_StopChip`, `_Composer` differ only by wiring callbacks (no layout/colour/size/spacing change).
- Static checks on Flutter source: all imports resolve, brackets balanced, no key/secret strings, no leftover sample chat content in chat/history.

## NOT verified (be careful)
- NO real Gemini call was made (no API key, no network from the build workspace). Real streaming format, model name `gemini-3.8-flash` (taken from Google docs, verify), and your key are untested.
- NO Firebase test: Auth (anonymous), Firestore reads/writes and `firestore.rules` never ran (no emulator, no project).
- `flutter analyze`, `flutter test` and the new Dart tests (chat_controller_test, chat_parsing_test, screens_test) were NOT run: no Flutter/Dart SDK here. Expect small compile fixes on first run.
- Not seen on a phone. Package versions in pubspec.yaml unresolved.
- Cloud Run deployment not done.

## Placeholders / known gaps
- Login/Register still navigation-only. Chat uses interim ANONYMOUS Firebase sign-in (must be enabled in console). History is per device until Phase 3 real accounts.
- Home "Recent conversations" rows are still SAMPLE data (left untouched to protect the UI; they open a new chat). Needs your OK to bind to real data.
- History search box is visual only. No delete/rename conversation yet.
- Rate limiting is per Cloud Run instance only; no usage quota/billing enforcement (Phase 8). Gateway accepts any signed-in Firebase user (no App Check yet).
- Writes to Firestore are fire-and-forget (offline-safe); a failed write shows a snackbar but is not retried by the app.
- Auto-scroll always jumps to the newest text, even if you scrolled up.

## UI notes (no redesign was done)
- "Thinking…" (before first text) shows as plain text inside the existing NOVA bubble; generating = text appearing + existing "Stop generating" chip; errors = red text inside the bubble + existing Regenerate chip; opening an old chat reuses the existing loading list / error card.
- Empty new chat shows no placeholder (nothing was added).
- Two small interaction additions on existing elements: the copy icon in code blocks is now tappable; the "+" header button starts a new chat.

## Update 2026-12 — web prototype (`prototype/index.html`) + gateway
- AI Chat in `prototype/index.html` talks to the real NOVA AI Gateway (`backend/gateway`, `POST /v1/chat/stream`, SSE). No DEMO replies remain.
- Gateway address button (globe icon) stores the URL in localStorage (default `http://localhost:8080`). No API key is ever in the browser.
- Image upload / Gemini Vision: JPG/PNG/WEBP, up to 4 per message, previews, drag-drop/paste, resized client-side, forwarded by the gateway as `inlineData`.
- Gateway: anonymous dev mode (`ALLOW_ANONYMOUS=true`), CORS, optional Google Search sources (`ENABLE_SEARCH=true`).
- Login/Register in the prototype are a local profile only (name/email in localStorage) — not real authentication.
- Verified: browser tests against a fake Gemini double (31+31+12 checks) and 13 gateway unit tests. NOT verified: real Gemini calls, real vision quality, model name `gemini-3.8-flash`, Google Search grounding, Flutter build/APK, phone testing.
- History screen and Home "Recent conversations" in the prototype are still static sample rows.
