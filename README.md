# Rentr

Boarding house management app. Owners manage houses, rooms, tenants and rent. Tenants browse houses, apply, then manage their stay once confirmed.

## Progress

- [x] Phase 1: bootstrap, core (enums, constants, extensions, utils, errors), theme, models
- [x] Phase 1: repositories, providers
- [x] Phase 2: shared widgets (screens: profile, settings, help come later)
- [x] Phase 3: auth (splash, login, register, role selection, forgot password, Google/Apple), router + guards, shells
- [x] Phase 4: owner dashboard, boarding houses (photos, form, detail, edit/delete), rooms, subscription plans, Cloudinary uploads
- [ ] Phase 5: tenant browse, apply, applications
- [ ] Phase 6: owner approves applications, tenant unlocked
- [ ] Phase 7: rentals and manual payments, maintenance, announcements, inquiries, profile/settings/help
- [ ] Phase 8: firestore.rules

## Where things go

| Folder | Put here |
|---|---|
| `app/` | App shell: MaterialApp, router + guards, theme |
| `core/` | Constants, enums, extensions, utils, device services (no UI, no Firestore) |
| `models/` | Data classes shared by owner and tenant |
| `repositories/` | All Firebase reads and writes. Screens never call Firestore directly |
| `providers/` | Riverpod providers for Firebase, repositories, session |
| `auth/` | Splash, login, register, role selection, social sign-in |
| `shared/` | Reusable widgets and screens (profile, settings, help) |
| `features/owner/` | Owner-only features, one folder per feature |
| `features/tenant/` | Tenant-only features, one folder per feature |

Each feature folder has `screens/`, `widgets/`, `providers/`.

## Rules

1. `features/owner` and `features/tenant` never import each other. If both need it, move it to `shared/`, `models/` or `repositories/`.
2. Screens talk to providers. Providers talk to repositories. Repositories talk to Firebase.
3. Use the barrel files: `import 'package:rentr/shared/shared.dart';`, `models/models.dart`, `repositories/repositories.dart`, `providers/providers.dart`, `core/core.dart`, `auth/auth.dart`.
4. Prefix feature classes with `Owner` or `Tenant` when names could clash (`OwnerAnnouncementsScreen`, `TenantAnnouncementsScreen`).
5. No hardcoded colors or text styles in widgets. Use `app/theme`.

## Payments: manual encoding only (no payment gateway)

- **Rent:** the owner records each payment in `owner/rentals/record_payment_screen.dart` (amount, method, reference no., date, notes) which writes a `PaymentRecord`. Tenants only view records and dues.
- **Subscription:** the owner picks a plan in the app and confirms; the subscription activates immediately with a 30-day `validUntil`. Payment is settled with Rentr outside the app, so there is no submitted proof or admin review step.

## Routing

```
signed out                -> /login
owner, no active plan     -> /owner/paywall
owner, active plan        -> owner shell
tenant, no tenancy        -> guest shell (Browse, Applications)
tenant, active tenancy    -> tenant shell (Rental, Payments, Requests, News)
```

## Photos (Cloudinary)

Photos are uploaded straight from the app to Cloudinary with an **unsigned upload preset**. Nothing secret is in the app.

1. Create a free account at [cloudinary.com](https://cloudinary.com) and copy the **Cloud name** from the Dashboard.
2. Cloudinary console: **Settings > Upload > Add upload preset**.
   - **Signing mode: Unsigned** (required — signed uploads need the API secret).
   - Leave the preset **Folder** empty so the app's per-house folders (`rentr/houses/...`) work.
   - Under **Upload restrictions**, set allowed formats (`jpg`, `png`, `webp`) and a max file size (e.g. 5 MB). Anyone with the preset name can upload, so keep it restricted.
3. Put the cloud name and preset name in `env.json` (copy it from `env.example.json`; it is bundled as an asset, so it must exist when the app is built).
4. Restart the app (stop and run again). Passing `--dart-define-from-file=env.json` overrides the file; when the flag is absent — or an IDE run configuration forgets it — the app reads the same values from `env.json` at startup.
5. For a release build, keep `env.json` present (or pass the flag): `flutter build apk --dart-define-from-file=env.json`.

If both are empty, photo saving shows "Photo uploads are not set up yet" instead of failing silently.

Image URLs are stored in Firestore (`photoUrls`). Delivery is optimized automatically (`f_auto,q_auto`, max width) by `CloudinaryUrl.optimized`. Deleting images needs the API secret, so do it from a Cloud Function later; deleted houses leave their photos in Cloudinary for now.

## Subscriptions

Owners choose a plan on the paywall (`/owner/paywall`) and confirm it in a dialog. The app writes `subscriptions/{ownerId}` with `status: active`, `planId` and `validUntil` (30 days; renewing extends it). Payment is settled with Rentr outside the app. To change or revoke a plan, edit or delete that document in the Firebase console.

## Social sign-in setup

- Google: enable the provider in Firebase Auth, add your Android SHA-1/SHA-256, re-download `google-services.json` / `GoogleService-Info.plist`, and add the iOS reversed client ID as a URL scheme.
- Apple (iOS only): enable "Sign in with Apple" in Xcode capabilities and in Firebase Auth. Apple requires it if you offer any other social login on iOS.
- Facebook: not set up yet.

## Setup

```
flutter create . --org com.rentr --project-name rentr
flutter pub get
dart pub global activate flutterfire_cli
flutterfire configure
```

`flutterfire configure` generates `lib/firebase_options.dart` and `android/app/google-services.json`. Both are **not committed** because they contain Firebase project identifiers and API keys; regenerate them with `flutterfire configure` after cloning. The app does not build until they exist. `firebase.json` keeps the project/app mapping, so configure picks it up.

`env.json` is loaded at startup — either through `--dart-define-from-file=env.json` (included in the VS Code configs in `.vscode/launch.json` and the IntelliJ/Android Studio run config in `.idea/runConfigurations/main_dart.xml`) or from the bundled asset when the flag is missing. Changes take effect after a full stop/restart, not hot reload.
