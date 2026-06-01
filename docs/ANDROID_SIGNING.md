# Android release signing (Play Store / Uptodown)

The release build currently uses **debug signing** — fine for testing only.

## Steps

1. Create a keystore (once):

```powershell
keytool -genkey -v -keystore c:\gouni_app\android\app\gouni-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias gouni
```

2. Create `android/key.properties` (do **not** commit to git):

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=gouni
storeFile=gouni-release.jks
```

3. Update `android/app/build.gradle.kts` to load `key.properties` and use `signingConfigs` for `release`.

4. Build:

```powershell
flutter build appbundle --release
```

Output: `build\app\outputs\bundle\release\app-release.aab`
