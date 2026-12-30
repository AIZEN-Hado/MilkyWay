# Milky Way

Offline milk counter for Android and iOS. Built with Flutter 3.50.4 and Dart 3.14.4. Android builds require JDK 17 and an Android SDK. iOS builds require macOS and Xcode.

## Run

```sh
flutter pub get
dart run build_runner build
flutter test
flutter run
```

Choose **Try a demo shop** to explore fictional transactions. Tap the demo banner to return. Business and training use different SQLite files. For a real shop, set prices, initial litres and opening cost for each milk. Purchase shows one counter per supplier: type a name to find or add one, tap the litres, then Pay later or Paid. A missing rate is asked once and kept.

## Offline access

Milky Way asks the operating system to unlock the shop on cold start and after backgrounding. A configured phone screen lock is required. The OS offers enrolled biometrics where available, including fingerprint and Face ID, and its native PIN, passcode or pattern fallback. No Milky Way account or app PIN is required. The shop database opens after the first successful verification. A cancelled prompt keeps the shop locked and can be retried. Setup and demo use the same protection.

This is one shop per device profile. Anyone authorized by the phone lock has the same access. Enrollment changes in phone settings immediately affect who can unlock the shop. The app receives an authentication result, never a biometric template or the phone code. On upgrade, successful phone authentication replaces the old optional app PIN. Backup passwords remain separate so encrypted exports can be recovered on another phone. OS authentication controls app access and does not encrypt the SQLite file.

Android release builds remove Internet permission and use a secure window to prevent ordinary screen captures. iOS obscures the app switcher snapshot. Sharing or printing opens another app or system service with its own privacy and connectivity settings.

## Accounting conventions

- Quantities use whole millilitres. Prices are integer hundredths of the selected currency. Each derived pack price rounds half up, then multiplies by the unit count. Purchase amounts round once per category.
- The ledger stores a shop snapshot and movement lines for each numbered bill. The business date is fixed at commit. A unique order token, payments and stock writes share one SQLite transaction. Undo posts a linked reversing entry and restores the prior valuation only if no later movement or settlement intervened.
- Gross profit uses the weighted cost of stock issued on sales. Unknown costs and negative inventory invalidate the affected valuation until the category reaches zero. Wastage and physical returns are stock operations. They do not create a cash refund.
- Accounts open on all time, so older debts stay visible, and show remaining debt on invoices in the selected date range. Settlements allocate oldest first within that range. Undoing a settlement from its receipt makes the bills due again.
- A sale or purchase can be undone from its receipt until it is settled or the same milk moves again. Receipts are commercial records, not certified tax invoices.
- Backup uses authenticated AES-GCM encryption with a password-derived key. Store the password separately. A new phone can restore from the first screen. Restore replaces the ledger in a database transaction, checks integrity and never imports authentication settings. Device storage protection still matters because the working database is plain SQLite.

## Release checks

Use a disposable shop on a physical device. Check cold launch and process termination in airplane mode, date rollover, storage exhaustion, print/share, device authentication, restore after reinstall and corrupted backup rejection. Verify Hindi and Marathi text rendering, large text and screen reader labels. Configure production signing before distributing either platform.

Profile a representative Android device in profile mode. Measure tap-to-frame latency, commit-to-ready latency and frame timings with DevTools. Target under 100 ms tap feedback, under 300 ms typical checkout and 60 fps. Time ordinary orders with shopkeepers against the three-second goal. Automated tests alone cannot validate these targets.

PDFs embed Hindi and Marathi lines as pictures because the PDF library cannot shape Devanagari. `assets/manrope-600.ttf` is Manrope fixed at weight 600 for the same library.

The bundled Manrope and Noto Sans Devanagari licenses are in assets.


## Release verification

CI checks analysis, automated tests, a signed Android APK on an emulator and an unsigned iOS release build. Build success alone does not establish certification. Before distribution, test on supported phones in airplane mode, record the models, OS versions and results and complete review with the distribution account owner.

1. Start with no phone lock. Verify access is denied. Configure screen lock, retry, cancel and retry again.
2. Check fingerprint success and rejection, phone PIN or pattern fallback, biometric lockout and Face ID where available. Restart the phone and reopen the shop offline.
3. Background the app with a mixed order and a customer sheet open. Verify app previews hide the shop. Cancel authentication and check that no controls or order details are available. Unlock and confirm the order is preserved and auto-checkout remains cancelled.
4. Test sharing, file selection and restore across background transitions. Verify a restored backup cannot disable the device lock. Check upgrade from a PIN-enabled installation.
5. Use the owner's Apple development team and distribution profile for iOS.

## Install on Android

Every push builds an APK in GitHub Actions and opens it on an emulator first. Download `MilkyWay-<number>.apk` from the run and open it on the phone. No store is needed.

Set the repository secret `APP_SIGNING_SEED` once, to a private sentence of at least 24 characters. The same sentence always makes the same signing key, so a newer APK installs over the old one and keeps the shop's data. Keep a copy and never change it. Without it the file is named `TRY-ONLY`: it runs, but the next version cannot update it.
