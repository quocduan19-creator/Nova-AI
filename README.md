# NOVA AI

One AI. Endless Possibilities.

Flutter app (Android first, iOS later). This repo currently contains the Phase 2 UI: the cosmic design system and all 22 screens. There is NO backend, Firebase, or AI yet.

## What is here
- `prototype/index.html` - open in any browser. All 22 screens, dark + light, navigation working.
  Design-review links: `index.html#/history?state=empty`, `?state=loading`, `?state=error`, `#/home?theme=light`.
- `lib/` - Flutter source (Riverpod + GoRouter).
- `test/screens_test.dart` - one render test per screen.

## Run on Windows (after installing Flutter, see PHASE1_PLAN.md section 10)
```
cd nova_ai
flutter create . --platforms=android,ios --org com.yourname --project-name nova_ai
flutter pub get
flutter analyze
flutter test
flutter run
```
`flutter create .` generates the android/ and ios/ folders (not included yet). It keeps the existing lib/ and pubspec.yaml.

## Shared design system (lib/shared)
- `theme/cosmic_colors.dart` - colour tokens + dark/light palettes (`context.cosmic`)
- `theme/app_theme.dart` - ThemeData for both modes
- `widgets/cosmic_background.dart` - ONE background (gradient, nebula, stars, Nova star)
- `widgets/nova_star.dart`, `glass_card.dart`, `gradient_button.dart`, `cosmic_text_field.dart`
- `widgets/cosmic_scaffold.dart` - frame every screen uses
- `widgets/state_views.dart` - shared loading / empty / error
- `widgets/common.dart`, `cosmic_nav_bar.dart`

## AI Chat (Gemini via gateway)
- Backend: `backend/gateway` (Node). Tests: `cd backend/gateway && npm test`.
- Setup guide (Vietnamese, step by step): `backend/SETUP.md`.
- Firestore: `firestore.rules`, `firebase.json`.
- Run app: `flutter run --dart-define=NOVA_GATEWAY_URL=https://YOUR-GATEWAY-URL`
- The Gemini API key is NEVER in the app. It lives only in the gateway environment (Secret Manager).
