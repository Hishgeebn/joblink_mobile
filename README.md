# JobLink mobile

Flutter client for the JobLink API (`../api`). Separate git repo from the parent `joblink` repo.

## First-time setup

The platform folders (android/, ios/, ...) are not committed yet. Generate them once:

```sh
flutter create . --org mn.joblink --project-name joblink --platforms android,ios
flutter pub get
```

## Run

```sh
flutter run                                              # uses the deployed API
flutter run --dart-define=API_URL=http://10.0.2.2:8000   # local API from the Android emulator
```

Settings are `--dart-define`s (see `lib/core/config/env.dart`):

| Define | What |
|---|---|
| `API_URL` | API base URL, no trailing slash |
| `GOOGLE_SERVER_CLIENT_ID` | Google OAuth **web** client ID; empty turns the Google button off |
| `GOOGLE_IOS_CLIENT_ID` | Google OAuth iOS client ID |

## Sign in with Google

In Google Cloud Console → APIs & Services → Credentials (one project):

1. **Web application** client. Its ID is `GOOGLE_SERVER_CLIENT_ID` here and goes into the
   API's `GOOGLE_CLIENT_IDS`.
2. **Android** client: package `mn.joblink.joblink` and the SHA-1 of each signing key
   (`cd android && ./gradlew signingReport` for debug; the Play Console shows the release one).
3. **iOS** client: bundle ID `mn.joblink.joblink`. Its ID is `GOOGLE_IOS_CLIENT_ID`; add it to
   `GOOGLE_CLIENT_IDS` too, and add its *reversed* ID as a URL scheme in `ios/Runner/Info.plist`:

   ```xml
   <key>CFBundleURLTypes</key>
   <array><dict><key>CFBundleURLSchemes</key><array>
     <string>com.googleusercontent.apps.YOUR-IOS-CLIENT-ID</string>
   </array></dict></array>
   ```

On the API (Render dashboard or `api/.env`): `GOOGLE_CLIENT_IDS=<web id>,<ios id>`.

```sh
flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=xxx.apps.googleusercontent.com \
            --dart-define=GOOGLE_IOS_CLIENT_ID=yyy.apps.googleusercontent.com
```

Accounts made with Google have no password; "Forgot Your Password?" sets one.

## Password reset emails

The reset code is emailed by the API. Until `EMAIL_HOST` and friends are set on the API
(see `api/.env.example`), it only appears in the API's log.
