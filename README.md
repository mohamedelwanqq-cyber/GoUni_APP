# GoUni — Student & office app (Flutter)

Admission consulting for Egyptian private, national and international universities.

## Repository layout

| Path | Description |
|------|-------------|
| `lib/` | **Flutter app** (students + in-app admin) |
| `functions/` | Firebase Cloud Functions (email OTP, WhatsApp OTP) |
| `admin/` | Optional Next.js admin dashboard |
| `backend/` | Optional Express API (not used by Flutter client today) |
| `docs/` | Architecture, release checklist, Android signing |

## Quick start

```powershell
cd c:\gouni_app
flutter pub get
flutter run -d chrome
```

Deploy Firestore rules (after changes):

```powershell
firebase deploy --only firestore:rules,firestore:indexes
```

## Student features

- Login (email/password or email OTP)
- Universities guide, apply to majors, documents, payments
- Chat with office, packages, services, inquiry form, blog (in-app WebView)
- Arabic / English + RTL/LTR (saved in device settings)

## Admin (in app)

- Students & requests (university / package / inquiry badges)
- Universities, payments verification, urgent requests tab
- Packages editor (Firestore `app_packages`), content (news/FAQ)

## Configuration

- `lib/core/constants/cloudinary_config.dart` — image uploads
- `lib/core/constants/auth_config.dart` — OTP / Functions emulator
- `firebase_options.dart` — Firebase project

See `docs/RELEASE_CHECKLIST.md` and `docs/ANDROID_SIGNING.md` before store release.
