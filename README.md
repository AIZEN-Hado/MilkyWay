# Milky Way

Offline milk counter for Android and iOS. Built with Flutter 3.50.4 and Dart 3.14.4. Android builds require JDK 17 and an Android SDK. iOS builds require macOS and Xcode.

## Run

```sh
flutter pub get
dart run build_runner build
flutter test
flutter run
```

Choose **Try a demo shop** to explore fictional transactions. Tap the demo banner to return. Business and training use different SQLite files. For a real shop, add each supplier once with their products, unit (litre or kg), buying rate and your selling price. After that, Supplier shows a counter per product and one Save, and Sell adds up taps (250 ml to 1 L, or 50 g to 250 g) into a bill paid by Cash or Online.

## Offline access

Milky Way asks the operating system to unlock the shop on cold start and after backgrounding. A configured phone screen lock is required. The OS offers enrolled biometrics where available, including fingerprint and Face ID, and its native PIN, passcode or pattern fallback. No Milky Way account or app PIN is required. The shop database opens after the first successful verification. A cancelled prompt keeps the shop locked and can be retried. Setup and demo use the same protection.

This is one shop per device profile. Anyone authorized by the phone lock has the same access. Enrollment changes in phone settings immediately affect who can unlock the shop. The app receives an authentication result, never a biometric template or the phone code. On upgrade, successful phone authentication replaces the old optional app PIN. Backup passwords remain separate so encrypted exports can be recovered on another phone. OS authentication controls app access and does not encrypt the SQLite file.

Android release builds remove Internet permission and use a secure window to prevent ordinary screen captures. iOS obscures the app switcher snapshot. Sharing or printing opens another app or system service with its own privacy and connectivity settings.

## Accounting conventions

- Quantities use whole millilitres or grams, by the product's unit. A product's unit is fixed after its first entry. Prices are integer hundredths of the selected currency. Each bill line rounds half up once.
- The ledger stores a shop snapshot and movement lines for each numbered bill. The business date is fixed at commit. A unique order token, payments and stock writes share one SQLite transaction. Undo posts a linked reversing entry, and undone bills leave every total.
- A sale is never refused for lack of stock, because a delivery may be entered later. Stock is still recorded but not shown.
- A supplier delivery adds to what the shop owes. Payments to a supplier settle the oldest bills first. A settled bill can be undone only after its payment is undone. Receipts are commercial records, not certified tax invoices.
- Shares of "What sold most" compare sales value, since litres and kilos cannot be added.
- Backup uses authenticated AES-GCM encryption with a password-derived key. Store the password separately. A new phone can restore from the first screen. Restore replaces the ledger in a database transaction, checks integrity and never imports authentication settings. Device storage protection still matters because the working database is plain SQLite.

## Release checks

Use a disposable shop on a physical device. Check cold launch and process termination in airplane mode, date rollover, storage exhaustion, print/share, device authentication, restore after reinstall and corrupted backup rejection. Verify Hindi and Marathi text rendering, large text and screen reader labels. Configure production signing before distributing either platform.

Profile a representative Android device in profile mode. Measure tap-to-frame latency, commit-to-ready latency and frame timings with DevTools. Target under 100 ms tap feedback, under 300 ms typical checkout and 60 fps. Time ordinary orders with shopkeepers against the three-second goal. Automated tests alone cannot validate these targets.

PDFs embed Hindi and Marathi lines as pictures because the PDF library cannot shape Devanagari. `assets/manrope-600.ttf` is Manrope fixed at weight 600 for the same library.

The bundled Manrope and Noto Sans Devanagari licenses are in assets.


## Release verification

CI checks analysis, automated tests and a signed Android APK on an emulator. The iOS app is not built in CI. Build success alone does not establish certification. Before distribution, test on supported phones in airplane mode, record the models, OS versions and results and complete review with the distribution account owner.

1. Start with no phone lock. Verify access is denied. Configure screen lock, retry, cancel and retry again.
2. Check fingerprint success and rejection, phone PIN or pattern fallback, biometric lockout and Face ID where available. Restart the phone and reopen the shop offline.
3. Background the app with a mixed order and a customer sheet open. Verify app previews hide the shop. Cancel authentication and check that no controls or order details are available. Unlock and confirm the order is preserved.
4. Test sharing, file selection and restore across background transitions. Verify a restored backup cannot disable the device lock. Check upgrade from a PIN-enabled installation.
5. Use the owner's Apple development team and distribution profile for iOS.

## Licence

The app asks for a licence key before first use. It shows a phone code. The owner opens **Admin** on that screen on their own phone, enters the `APP_SIGNING_SEED` sentence as the password, types the client's phone code, picks a plan and sends the key. Everything works offline: keys are Ed25519 signatures and the app holds only the public key. A key fits one phone, and reinstalling or changing phones gives a new phone code. When a key ends, new entries stop, but records and backups still open. Because it is offline, a key cannot be cancelled remotely.

Never type the sentence on a client's phone. Builds without the secret, local builds included, run without a licence, so keep the repository private.

## Install on Android

Every push builds an APK in GitHub Actions and opens it on an emulator first. Download `MilkyWay-<number>.apk` from the run and open it on the phone. No store is needed.

Set the repository secret `APP_SIGNING_SEED` once, to a private sentence of at least 24 characters. The same sentence always makes the same signing key, so a newer APK installs over the old one and keeps the shop's data. Keep a copy and never change it. Without it the file is named `TRY-ONLY`: it runs, but the next version cannot update it.
