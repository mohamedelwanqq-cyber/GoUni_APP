# GoUni Setup Guide

## Prerequisites

### Required Software

- **Flutter SDK**: >= 3.0.0
  - Download from: https://flutter.dev/docs/get-started/install
  - Verify installation: `flutter doctor`

- **Dart SDK**: >= 3.0.0 (included with Flutter)

- **Node.js**: >= 16.0.0
  - Download from: https://nodejs.org/
  - Verify installation: `node --version`

- **Firebase CLI**: >= 11.0.0
  - Install: `npm install -g firebase-tools`
  - Verify: `firebase --version`

- **Git**: >= 2.0.0
  - Download from: https://git-scm.com/
  - Verify: `git --version`

### Required Accounts

- **Google Account**: For Firebase and Google services
- **Firebase Project**: Create at https://console.firebase.google.com/
- **Cloudinary Account**: For image storage (optional, can use Firebase Storage)

## Step-by-Step Setup

### 1. Clone the Repository

```bash
git clone https://github.com/your-repo/gouni-app.git
cd gouni-app
```

### 2. Install Flutter Dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

#### 3.1 Create Firebase Project

1. Go to https://console.firebase.google.com/
2. Click "Add project"
3. Enter project name: `gouni-app`
4. Follow the setup wizard

#### 3.2 Enable Required Services

In Firebase Console, enable:
- **Authentication**: Email/Password and Email Link
- **Firestore Database**: Create database
- **Cloud Functions**: Enable functions
- **Storage**: Enable storage
- **Hosting**: Enable hosting (for web)
- **Analytics**: Enable analytics

#### 3.3 Download Firebase Configuration

1. Go to Project Settings
2. Download `google-services.json` for Android
3. Download `GoogleService-Info.plist` for iOS
4. Download `firebase_options.dart` for Flutter Web

#### 3.4 Configure Firebase in Flutter

Place `firebase_options.dart` in `lib/` directory:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

const FirebaseOptions firebaseOptions = FirebaseOptions(
  apiKey: 'YOUR_API_KEY',
  authDomain: 'YOUR_PROJECT.firebaseapp.com',
  projectId: 'YOUR_PROJECT_ID',
  storageBucket: 'YOUR_PROJECT.appspot.com',
  messagingSenderId: 'YOUR_SENDER_ID',
  appId: 'YOUR_APP_ID',
  measurementId: 'YOUR_MEASUREMENT_ID',
);
```

### 4. Configure Cloud Functions

#### 4.1 Install Dependencies

```bash
cd functions
npm install
cd ..
```

#### 4.2 Configure Environment Variables

Create `functions/.env`:

```env
FIREBASE_PROJECT_ID=your-project-id
CLOUDINARY_URL=your-cloudinary-url
SMTP_HOST=your-smtp-host
SMTP_USER=your-smtp-user
SMTP_PASS=your-smtp-pass
SMTP_PORT=587
SMTP_SECURE=false
SMTP_FROM=GoUni <noreply@gouni.com>
```

#### 4.3 Deploy Functions

```bash
firebase deploy --only functions
```

### 5. Configure Cloudinary (Optional)

If using Cloudinary for image storage:

1. Create account at https://cloudinary.com/
2. Get API Key, API Secret, and Cloud Name
3. Add to environment variables

### 6. Run the App

#### For Web

```bash
flutter run -d chrome
```

#### For Android

1. Enable USB debugging on device
2. Connect device via USB
3. Run:
```bash
flutter run
```

#### For iOS

1. Open project in Xcode
2. Configure signing
3. Run:
```bash
flutter run
```

## Environment Variables

### Required Variables

Create `.env` file in project root:

```env
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_API_KEY=your-api-key
```

### Optional Variables

```env
CLOUDINARY_URL=your-cloudinary-url
SMTP_HOST=your-smtp-host
SMTP_USER=your-smtp-user
SMTP_PASS=your-smtp-pass
SMTP_PORT=587
SMTP_SECURE=false
SMTP_FROM=GoUni <noreply@gouni.com>
```

## Running Tests

### Unit Tests

```bash
flutter test
```

### Integration Tests

```bash
flutter test integration_test/
```

### Test Coverage

```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## Deployment

### Deploy Web Version

```bash
flutter build web
firebase deploy --only hosting
```

### Deploy Android APK

```bash
flutter build apk --release
```

### Deploy iOS App

```bash
flutter build ios --release
```

## Troubleshooting

### Flutter Doctor Issues

**Problem:** `flutter doctor` shows errors

**Solution:**
```bash
flutter doctor -v
# Follow the suggested fixes
```

### Firebase Connection Issues

**Problem:** Cannot connect to Firebase

**Solution:**
1. Check internet connection
2. Verify Firebase project ID
3. Check Firebase configuration files
4. Ensure Firebase services are enabled

### Cloud Functions Deployment Issues

**Problem:** Functions fail to deploy

**Solution:**
```bash
firebase deploy --only functions --debug
# Check logs for errors
```

### Build Errors

**Problem:** Flutter build fails

**Solution:**
```bash
flutter clean
flutter pub get
flutter build
```

### Authentication Issues

**Problem:** Cannot sign in

**Solution:**
1. Check Firebase Auth configuration
2. Verify email format
3. Check network connection
4. Enable Email/Password in Firebase Console

### Firestore Permission Issues

**Problem:** Firestore read/write denied

**Solution:**
1. Check Firestore Security Rules
2. Ensure user is authenticated
3. Verify collection names

## Windows Setup

### Prerequisites

```powershell
# Install Chocolatey (if not installed)
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# Install Flutter
choco install flutter

# Install Node.js
choco install nodejs

# Install Git
choco install git

# Install Firebase CLI
npm install -g firebase-tools
```

### Setup Steps

1. Open PowerShell as Administrator
2. Run the above commands
3. Restart terminal
4. Follow the general setup steps

## macOS Setup

### Prerequisites

```bash
# Install Homebrew (if not installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Flutter
brew install flutter

# Install Node.js
brew install node

# Install Git
brew install git

# Install Firebase CLI
npm install -g firebase-tools
```

### Setup Steps

1. Open Terminal
2. Run the above commands
3. Restart terminal
4. Follow the general setup steps

## Linux Setup

### Prerequisites (Ubuntu/Debian)

```bash
# Install Flutter
sudo snap install flutter --classic

# Install Node.js
curl -fsSL https://deb.nodesource.com/setup_16.x | sudo -E bash -
sudo apt-get install -y nodejs

# Install Git
sudo apt-get install git

# Install Firebase CLI
npm install -g firebase-tools
```

### Setup Steps

1. Open Terminal
2. Run the above commands
3. Restart terminal
4. Follow the general setup steps

## Firebase Emulator Setup

### Install Emulator

```bash
firebase emulators:start --install
```

### Configure Emulator

Create `firebase.json`:

```json
{
  "emulators": {
    "auth": { "port": 9099 },
    "functions": { "port": 5001 },
    "firestore": { "port": 8080 },
    "storage": { "port": 9199 },
    "ui": { "enabled": true }
  }
}
```

### Start Emulator

```bash
firebase emulators:start
```

### Connect Flutter to Emulator

In `main.dart`:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

if (kDebugMode) {
  await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
  await FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
  await FirebaseStorage.instance.useStorageEmulator('localhost', 9199);
}
```

## Performance Optimization

### Enable Flutter Performance

```bash
flutter build --release
```

### Optimize Images

- Use WebP format
- Compress images before upload
- Use lazy loading

### Optimize Firestore Queries

- Use composite indexes
- Limit query results
- Use pagination
- Cache frequently accessed data

## Security Best Practices

### Environment Variables

- Never commit `.env` files
- Use different environments (dev, staging, prod)
- Rotate secrets regularly

### Firebase Security Rules

- Use least privilege principle
- Validate data on client and server
- Use Firestore rules for access control

### API Keys

- Never expose API keys in client code
- Use environment variables
- Rotate keys regularly

## Monitoring

### Firebase Monitoring

- Enable Crashlytics
- Enable Performance Monitoring
- Set up alerts for errors

### Logging

- Use structured logging
- Log important events
- Monitor logs regularly

## Support

### Documentation

- API Documentation: `docs/API_DOCUMENTATION.md`
- Architecture: `docs/ARCHITECTURE.md`
- README: `docs/README.md`

### Contact

- Email: support@gouni.com
- Phone: +20 100 456 4067
- WhatsApp: +20 102 824 1002

## Additional Resources

- Flutter Documentation: https://flutter.dev/docs
- Firebase Documentation: https://firebase.google.com/docs
- Cloud Functions Documentation: https://firebase.google.com/docs/functions
- Firestore Documentation: https://firebase.google.com/docs/firestore
