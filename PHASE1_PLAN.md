# NOVA AI — Phase 1: Architecture & Development Plan

Status: PLAN ONLY. No application code has been written. Awaiting approval.
All cost figures are planning estimates, not quotes. Verify current prices on each provider's pricing page before launch.

---

## 0. Design direction (needs your decision)

Your spec says "Premium Minimalist Light Mode" (#F8F9FC background, #7257E8 primary). The reference image you attached shows a purple gradient, glassmorphism style (frosted cards, glowing orb, 3D mascot).

Proposed approach (compatible with both):
- Base = your spec: light background, white rounded cards, #7257E8 / #A895F5 accents.
- Use the reference only as inspiration: soft purple gradient hero areas, frosted "glass" cards on Home and Voice screens, a glowing orb for voice.
- Do NOT reuse the reference's name ("Zyra"), robot mascot, exact layouts or copy. NOVA AI gets its own original mascot/orb and layouts.
- Performance note: blur/glass effects are costly on low-end Android. They will be limited to Home and Voice, with a flat fallback.

Decision needed: A) spec-only minimal, B) minimal + glass accents (recommended), C) full gradient/glass like the reference.

---

## 1. Product architecture

```
Flutter app (Android/iOS)
  UI (features/*) -> Riverpod providers -> Repositories -> Services
        |                                         |
        | Firebase Auth / Firestore / Storage     | HTTPS + SSE (ID token + App Check token)
        v                                         v
   Firebase (Auth, Firestore, Storage,       Cloud Run: NOVA AI Gateway (TypeScript)
   App Check, Analytics, Crashlytics)          - auth + entitlement + rate limit
                                               - provider adapters (capability-checked)
                                               - usage/cost metering
                                               - document processing, memory retrieval
                                                       |
                                                       v
                                           AI providers (LLM, vision, STT/TTS optional)
```

Principles
- Client never holds AI keys. All AI calls go client -> Gateway -> provider.
- Client reads/writes its own data in Firestore directly (protected by Security Rules); anything involving money, limits, AI or other users' data goes through the Gateway.
- Clean architecture per feature: `presentation` (screens, widgets, controllers) / `domain` (entities, repository interfaces) / `data` (DTOs, repository impls, services).

Key technology choices and trade-offs

| Choice | Why | Trade-off |
|---|---|---|
| Flutter + Dart | One codebase, Android first, iOS later | Larger app size; native-only features need plugins |
| Riverpod | Testable, compile-safe DI + state | Learning curve for beginners |
| GoRouter | Declarative routes, auth redirects, deep links | Boilerplate for nested shells |
| Firebase Auth | Email, Google, Apple built-in | Vendor lock-in |
| Firestore | Realtime, offline cache, simple scaling | Weak ad-hoc queries/aggregations; costs scale with reads |
| Cloud Run (TypeScript/Fastify) | Container, scales to zero, SSE streaming, long requests | Cold starts (mitigate with min-instances=1 later, adds cost) |
| Provider-independent gateway | Swap/mix models, central keys and metering | Must write and maintain adapters; lowest-common-denominator risk |
| On-device STT/TTS first | Free, works now | Not truly low-latency conversational; realtime voice is a later upgrade via provider realtime API |
| Firebase Blaze plan | Required for Cloud Run/Storage in practice | Pay-as-you-go; set budget alerts |

---

## 2. Full screen list (22)

1 Splash · 2 Onboarding · 3 Login · 4 Register · 5 Forgot Password · 6 Home Dashboard · 7 AI Chat · 8 AI Voice · 9 AI Vision · 10 AI Document · 11 AI Translator · 12 AI Writing · 13 AI Memory · 14 Chat History · 15 Search History · 16 File Manager · 17 User Profile · 18 Settings · 19 Subscription · 20 Usage Statistics · 21 Privacy Settings · 22 Notification Center

Needed extras (not in your list, small): Conversation Detail (=Chat with id), Document Detail/Q&A, Voice History, Translation History (tab inside Translator), Paywall sheet, Error/Offline state.

---

## 3. Navigation flow

```
Splash -> (first launch?) Onboarding -> Login <-> Register
                                         |-> Forgot Password
          (signed in) -> App Shell (bottom nav)
   Tabs: Home | Chat | Tools | History | Profile
   Home -> Chat, Voice, Vision, Document, Translator, Writing, Memory, Notifications
   Tools -> Voice, Vision, Document, Translator, Writing, Memory
   History -> Chat History, Search History, Voice/Translation history
   Profile -> Settings, Subscription, Usage Statistics, Privacy Settings, File Manager
   Settings -> Privacy, Notifications, Theme, Language, Delete account
```
GoRouter redirect rules: unauthenticated -> Login; onboarding unseen -> Onboarding; free user hitting premium feature -> Paywall sheet.

---

## 4. Database schema (Cloud Firestore)

```
users/{uid}                       displayName, email, photoUrl, createdAt, plan(cache), locale, onboardingDone
users/{uid}/preferences/main      theme, language, defaultModel, ttsVoice, memoryEnabled, analyticsOptIn
users/{uid}/conversations/{cid}   title, createdAt, updatedAt, model, lastMessagePreview, archived, type(chat|voice|writing)
users/{uid}/conversations/{cid}/messages/{mid}
                                  role(user|assistant|system), content, attachments[], createdAt, status, tokensIn, tokensOut, model
users/{uid}/memories/{memId}      text, category, createdAt, updatedAt, source(user_approved), embedding?(optional)
users/{uid}/documents/{did}       name, storagePath, mimeType, sizeBytes, pages, status(uploaded|processing|ready|failed), summary, createdAt
users/{uid}/documents/{did}/chunks/{n}   text, embedding?  (written by backend only)
users/{uid}/translations/{tid}    sourceLang, targetLang, sourceText, resultText, createdAt
users/{uid}/searches/{sid}        query, createdAt
users/{uid}/notifications/{nid}   title, body, type, read, createdAt
usage/{uid}_{yyyyMM}              messages, tokensIn, tokensOut, docPages, estCostUsd, updatedAt   (backend-write only)
subscriptions/{uid}               plan, status, platform, productId, expiresAt, purchaseTokenHash, lastVerifiedAt (backend-write only)
```
Why subcollections under users: rules are simple (`request.auth.uid == uid`), queries are cheap, deleting an account = delete one subtree.

Rules approach
- Owner-only read/write for `users/{uid}/**`, with field validation (types, string length caps, allowed enum values).
- `usage`, `subscriptions`, `documents/*/chunks`, and plan fields: client READ-only (own doc), no client writes.
- Default deny everything else.
- Storage rules: path `users/{uid}/...`, owner-only, max size, allowed content types (pdf, jpeg, png, webp, m4a/wav).

Other requirements
- Pagination: cursor-based (`orderBy(updatedAt).limit(20).startAfter`).
- Indexes: conversations(updatedAt desc), messages(createdAt asc), documents(createdAt desc).
- Deletion: Gateway endpoint `DELETE /v1/account` recursively deletes Firestore subtree + Storage prefix + Auth user.
- Backup: scheduled Firestore export to a Cloud Storage bucket (daily, 30-day retention) + PITR enabled.

---

## 5. AI provider architecture

```ts
interface AiProvider {
  id: string;
  capabilities(modelId): { text; streaming; vision; audioIn; audioOut; documents; maxContext };
  chat(req): AsyncIterable<ChatChunk> | Promise<ChatResult>;
  vision?(req); transcribe?(req); speak?(req); embed?(req);
}
```
- One adapter per provider in `gateway/src/providers/` (e.g. `openai.ts`, `gemini.ts`, `anthropic.ts`). Which ones to include is YOUR decision (see questions).
- `ModelRegistry`: config table mapping app-level tiers (`fast`, `smart`, `vision`, ...) to concrete provider+model, with capabilities and per-token prices. Changing a model = config change, not app update.
- Gateway checks capability before routing: if the user attaches an image and the selected model lacks vision, it routes to a vision-capable model or returns a clear error. Same for streaming (falls back to a single response), audio and documents.
- Policy layer: timeouts (e.g. 60s total, 15s to first token), retry only on 429/5xx/network with exponential backoff + jitter, optional failover to a secondary provider, max output tokens per plan.

---

## 6. Backend architecture (Cloud Run Gateway)

Endpoints (all `Authorization: Bearer <Firebase ID token>` + `X-Firebase-AppCheck`):
- `POST /v1/chat` (SSE stream) · `POST /v1/chat/stop`
- `POST /v1/vision/ask` · `POST /v1/voice/transcribe` · `POST /v1/voice/speak`
- `POST /v1/documents/process` · `POST /v1/documents/ask`
- `POST /v1/translate` · `POST /v1/writing`
- `POST /v1/memory/suggest` · `POST /v1/memory/retrieve`
- `POST /v1/subscription/verify` · `GET /v1/usage`
- `DELETE /v1/account` · `GET /v1/export` (data export)

Request pipeline: verify ID token -> verify App Check -> validate body (zod) -> load plan from `subscriptions` -> rate limit + monthly quota check (transactional counter in Firestore, plus per-instance burst limiter) -> capability check -> provider call (stream) -> persist message + usage + estimated cost -> return.

Other: structured logging, Secret Manager for API keys, Cloud Monitoring budget alerts, separate dev/prod Firebase projects.
Documents: client uploads to Storage -> calls `/documents/process` -> backend extracts text (PDF), chunks it, summarizes (map-reduce for large files), stores chunks; Q&A retrieves top chunks (Firestore vector search or keyword fallback). Page/size caps per plan.
Memory: only saves what the user approves (assistant proposes -> user confirms in UI). Sensitive categories (health, finances, credentials, IDs) are never auto-suggested. Retrieval injects only relevant memories into the prompt, and only when memory is enabled.

---

## 7. Required services and accounts

| Service | Purpose | Needed when |
|---|---|---|
| Google/Firebase account + Firebase project (Blaze) | Auth, Firestore, Storage, App Check, Analytics, Crashlytics | Phase 3 |
| Google Cloud (same project) | Cloud Run, Secret Manager, Artifact Registry | Phase 4 |
| At least one AI provider API key | LLM (+ vision) | Phase 4 |
| Google Play Console ($25 one-time) | Billing, store release | Phase 8/10 |
| Apple Developer Program ($99/yr) + a Mac | iOS build, Apple Sign-In, IAP | Phase 11 |
| Optional: RevenueCat | Simplifies cross-platform subscriptions | Phase 8 |

You can build and test debug APKs without any paid store account.

---

## 8. Estimated operating costs and usage limits (estimates)

Assumptions: average chat turn ~1,500 input + 400 output tokens; a mid-priced "fast" model around $0.15-0.50 per 1M input and $0.60-2 per 1M output; premium-tier model roughly 10-30x more. Real prices vary by provider and change — verify.

| Item | 100 MAU | 1,000 MAU | 10,000 MAU |
|---|---|---|---|
| AI (mostly free users, fast model) | $2-10 | $20-100 | $200-1,000 |
| AI (premium users, advanced model) | depends on mix and caps | | |
| Firebase (Firestore/Storage/Auth) | ~$0 (free tier) | $5-25 | $50-300 |
| Cloud Run | ~$0-5 | $5-30 | $50-200 |
| Fixed: Play ($25 once), Apple ($99/yr) | | | |

Proposed limits (tunable via backend config)

| | FREE | PREMIUM |
|---|---|---|
| AI messages | 30/day, 300/month | 300/day, effectively fair-use monthly cap |
| Models | fast tier | fast + advanced tier |
| Documents | 3/month, 20 pages each | 50/month, 300 pages each |
| Vision | 5 images/day | 50/day |
| Voice | basic STT/TTS | all voices, longer sessions |
| Memory | 20 items | 500 items |
| Burst rate limit | 10 req/min | 30 req/min |

Premium price (suggestion): ~$7.99-9.99/month. Must exceed worst-case AI cost per subscriber, which is why per-plan token caps and monthly cost monitoring exist.

---

## 9. Development timeline

Assuming one developer working with AI assistance, ~15-20 hours/week. Phases follow your order; each ends with testing before the next starts.

| Phase | Scope | Estimate |
|---|---|---|
| 1 | Plan (this doc) | done on approval |
| 2 | Design system + UI shells | 1-2 wks |
| 3 | Auth + Firebase | 1 wk |
| 4 | Chat + Gateway | 2-3 wks |
| 5 | Voice + Vision | 2 wks |
| 6 | Document, Translator, Writing | 2-3 wks |
| 7 | Memory | 1 wk |
| 8 | Subscription | 1-2 wks (store review/testing adds time) |
| 9 | Security, tests, optimization | 1-2 wks |
| 10 | Android release APK/AAB | 3-5 days |
| 11 | iOS prep + Xcode guide | 3-5 days (+ Mac time for real build) |

Total: roughly 13-20 weeks to a store-ready Android build. This is a large scope; a smaller "MVP first" cut (Chat, Translator, Writing, auth, free/premium limits) could ship in ~6-8 weeks if you want an earlier release.

---

## 10. Windows installation instructions (beginner)

1. Windows 10/11 64-bit, 10+ GB free disk, 8+ GB RAM.
2. Install **Git for Windows**: https://git-scm.com/download/win (defaults are fine).
3. Install **Android Studio**: https://developer.android.com/studio. On first run choose Standard setup. Then SDK Manager -> SDK Tools: tick *Android SDK Command-line Tools*, *Platform-Tools*, *Build-Tools*. (Android Studio includes the JDK Flutter needs.)
4. Install **Flutter SDK**: download the stable Windows zip from https://docs.flutter.dev/get-started/install/windows, extract to `C:\src\flutter` (NOT in Program Files). Add `C:\src\flutter\bin` to your user PATH (Start -> "Edit environment variables").
5. Open a new PowerShell and run:
   ```
   flutter doctor
   flutter doctor --android-licenses
   ```
   Press `y` to accept all. Re-run `flutter doctor` until Android toolchain shows a check mark. (Ignore the Visual Studio and Xcode items for Android-only.)
6. Install **VS Code** (+ Flutter and Dart extensions) or use Android Studio's Flutter plugin.
7. Enable USB debugging on your Android phone (Settings -> About -> tap Build number 7 times -> Developer options -> USB debugging), or create an emulator in Android Studio Device Manager.
8. Install **Node.js LTS** (https://nodejs.org) for the backend, then:
   ```
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```
   Add `%LOCALAPPDATA%\Pub\Cache\bin` to PATH.
9. Install **Google Cloud CLI**: https://cloud.google.com/sdk/docs/install (needed for Cloud Run deploy), then `gcloud auth login`.
10. Create the Firebase project at https://console.firebase.google.com, upgrade to Blaze, set a budget alert. (I will walk through this in Phase 3.)

Verify: `flutter --version`, `node -v`, `firebase --version`, `gcloud --version`.

---

## Proposed Phase 1 decisions I need from you

1. Design direction: A, B (recommended) or C (section 0).
2. First AI provider(s) to support (e.g. Gemini, OpenAI, Anthropic) — you need an API key for at least one.
3. Android package ID / iOS bundle ID (e.g. `com.yourname.novaai`) — hard to change after publishing.
4. App UI languages (English only first, or also Vietnamese?).
5. Sign-in methods for v1: email+password, Google, Apple (Apple requires Apple Developer account).
6. Subscription: raw Google Play Billing + server verification, or RevenueCat for less work.
7. Full 22-screen scope, or the smaller MVP-first cut?

Reply "approved" (with answers, or "use your recommendations") and I will begin Phase 2... or, if you prefer to start with the project skeleton and Firebase wiring, say so.
