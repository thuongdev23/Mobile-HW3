# Gather — BIM 493 Assignment 3

Flutter messaging app for Android and web. Two users enter different names and
join the same room code to exchange messages through Cloud Firestore over the
internet. Firestore snapshot streams update the screen without polling or refresh.

## Features

- Responsive teal-and-cream interface with layouts for phones and desktop.
- Copyable room invites, date dividers, sender avatars, and clear sync status.
- Message composer with character count, blank-send prevention, and draft preservation.

- Anonymous Firebase Authentication; no password required.
- Shared chat rooms, persistent history, and the latest 100 messages.
- Sender names, timestamps, and distinct incoming/outgoing bubbles.
- Server timestamps, pending-send indicators, and cached-data connection status.
- Input validation, duplicate-send prevention, and visible error states.
- Firestore rules require authentication, validate message fields, prevent sender
  impersonation, and disallow edits/deletes.

Rooms are shared spaces: any authenticated user with a room code can read and
post. Codes are case-insensitive. This is not a private, invitation-only messenger.
Names are display labels; Firebase user IDs identify message ownership.

## Connected Firebase project

This checkout is configured for **HW3 Realtime Messenger**
(`hw3-messenger-thuong-2026`), with Android and web apps registered.
Firestore rules are deployed and Anonymous sign-in is enabled. The default
Firestore Standard database is in `nam5` (United States), on the free tier.

Run `flutter run -d chrome` or `flutter run` for an Android device.
The following section is only needed to connect a different Firebase project.

## Set up a different Firebase project

1. Visit https://console.firebase.google.com/ and select **Create a project**.
   Choose a unique project ID. Google Analytics is optional.
2. Open **Build → Authentication → Get started → Sign-in method** and enable
   **Anonymous** sign-in.
3. Open **Build → Firestore Database → Create database**, choose **Standard**
   edition if prompted, choose a location, and start in **production mode**.
4. Install the Firebase CLI (Node.js required), sign in, and install FlutterFire:

   ```sh
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   ```

5. From this project directory:

   ```sh
   flutter pub get
   flutterfire configure --project=YOUR_PROJECT_ID --platforms=android,web
   ```

   If `flutterfire` is not found, use `$HOME/.pub-cache/bin/flutterfire`.
   Allow it to replace `lib/firebase_options.dart`, with the selected project configuration. Select/register the Android package
   `com.bim493.realtime_messenger` and a web app in your project. Both platforms
   must point at the same Firebase project.

6. Deploy the provided rules:

   ```sh
   firebase deploy --only firestore:rules --project YOUR_PROJECT_ID
   ```

   Alternatively, paste `firestore.rules` into the Firestore console's **Rules**
   tab and click **Publish**. Do not use unrestricted test-mode rules.

7. Run on an Android device/emulator or Chrome:

   ```sh
   flutter run
   flutter run -d chrome
   ```

   Android release builds also have the internet permission in the main manifest.
   To build an APK: `flutter build apk --release`.

The generated Firebase configuration contains public app identifiers, not admin
credentials. Never include service account keys in the app.

Official setup reference: https://firebase.google.com/docs/flutter/setup
Realtime listener reference: https://firebase.google.com/docs/firestore/query-data/listen

## Live backend verification

Verified on December 7, 2026 using two independent anonymous Firebase SDK clients:

- Anonymous sign-in succeeded for both users.
- Messages arrived in both directions through live Firestore snapshot listeners.
- Rules rejected sender impersonation and unauthenticated reads.

The temporary verification users were removed after the successful test. Two
setup-check messages remain in room `setup-check-1796612812298`. This verifies
the live backend; use the following steps to check the Flutter UI on two devices.

## Two-user verification

1. Launch on two devices, or on Android plus Chrome. Use separate browser profiles
   if testing with two browser windows, so they have separate anonymous identities.
2. On the first client enter `Alice` and room `assignment3-demo`.
3. On the second client enter `Bob` and the same room code.
4. Send `Hello Bob` from Alice. Verify it appears on Bob without refreshing.
5. Reply from Bob. Verify both clients show the reply, sender, and timestamp.
6. Leave/rejoin: messages should remain. Join a different room: its history should
   be separate.
7. Disconnect one client's internet: it may show cached messages and pending sends.
   Reconnect and verify eventual delivery. A pending send is not confirmation of
   server delivery; the composer is disabled until the write completes or fails.

## Local checks

```sh
flutter analyze
flutter test
flutter build web
```

Widget tests cover join validation, configuration guidance, and pending-message
presentation. They do not establish live Firebase delivery or validate deployed
security rules. Perform the two-user verification after configuring Firebase.

## Project map

- `lib/main.dart`: initialization, welcome screen, room screen, and Firestore stream.
- `lib/chat_ui.dart`: shared branding, avatars, composer, date dividers, and state panels.
- `lib/firebase_options.dart`: generated Android/web Firebase options.
- `firestore.rules`: server-side authorization and message validation.
- `firebase.json`: Firestore rule deployment configuration.
- `test/widget_test.dart`: local validation and UI tests.

The assignment references `Week08_CommentList.txt`, which was not provided. This
implementation follows the PDF's messaging/realtime requirements; compare it to
that class example before submission.

## Submission

After Firebase configuration and the two-user check, zip the project source as
`yourfirstname_yourlastname_Assignment3.zip`. Include Firebase options, rules,
platform sources, pubspec.yaml, and pubspec.lock. Exclude `build/`, `.dart_tool/`,
`.git/`, and local SDK paths in `android/local.properties`. Do not include service
account keys or Firebase CLI login tokens. The assignment deadline is
December 10, 2026 at 23:59 (confirm the course system's timezone).
