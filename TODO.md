# NOVA AI - TODO

## Do first (needed before chat can work for real)
- [ ] Follow backend/SETUP.md steps 1-5: Gemini key, Firebase project (Anonymous auth + Firestore), google-services.json, deploy rules, deploy gateway to Cloud Run
- [ ] Verify the Gemini model id in https://ai.google.dev/gemini-api/docs/models (default gemini-3.8-flash)
- [ ] `flutter pub get`, `flutter analyze`, `flutter test`, fix any errors; `cd backend/gateway && npm install && npm test`
- [ ] Manual test on phone: stream, Stop, Regenerate, Copy, reopen old chat and ask a context-dependent follow-up, airplane-mode error

## Waiting on your decision
- [ ] OK to bind Home "Recent conversations" to real data? (changes sample rows only, same widgets)
- [ ] Want a placeholder/hint when a new chat is empty? (would be a UI addition)
- [ ] Phase 1 decisions still open: languages, sign-in methods, billing approach, scope

## Next
- [ ] Phase 3: real login (replace anonymous), App Check, persist theme
- [ ] Conversation delete/rename, history search
- [ ] Usage quotas per plan on the gateway (Phase 8), shared rate limiter
- [ ] Markdown: lists, headings, links (currently bold + code blocks)
- [ ] Phases 5-11 as in PHASE1_PLAN.md
