# KitSky Admin — Android app

A simple Android app that opens the KitSky admin panel
(https://kitsky.xyz/teacher-test/admin.html) in a WebView.

- App name: **KitSky Admin**
- Package: `com.kitsky.admin`
- Version: 1.0.0
- The admin panel itself stays on the website — admin updates need no new APK.
- No login credentials are stored in the app; the admin signs in on the page
  (email + password, then an email code).

## Features

- WebView with JavaScript + DOM storage enabled
- Android back button goes back in WebView history; exits only at the top
- Links to other domains (Google Analytics, Vercel dashboard, ...) open in the
  system browser, not inside the WebView (Google sign-in is blocked in WebViews)
- KitSky icon + loading screen; offline error screen with retry

## Build (Codemagic cloud only — local Gradle builds do not work on this VM)

1. Push this repo to GitHub: `sheen6869/kitsky-admin-app`
2. In Codemagic (signed in as sheen6869): Add application → pick the repo →
   workflow `kitsky-admin-android-debug` → Start build
3. Download `app-arm64-v8a-debug.apk` from the build artifacts

## Install on the phone (any Android)

1. Copy `app-arm64-v8a-debug.apk` to the phone (or download the link on the phone)
2. Tap the APK file → allow "Install from this source" if asked
3. Open **KitSky Admin** → sign in with the admin email + password, then the
   email code
