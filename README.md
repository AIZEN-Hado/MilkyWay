# Milky Way

Offline milk counter for Android and iOS. Built with Flutter 3.50.4 and Dart 3.14.4. Android builds require JDK 17 and an Android SDK. iOS builds require macOS and Xcode.

## Run

```sh
flutter pub get
dart run build_runner build
flutter test
flutter run
```

Choose **Try a demo shop** to explore fictional transactions. Tap the demo banner to return. Business and training use different SQLite files. For a real shop, set prices, initial litres and opening cost for each milk. Set supplier rates before accepting a delivery. The purchase counter starts unpaid unless changed in Settings.

## Accounting conventions

- Quantities use whole millilitres. Prices are integer hundredths of the selected currency. Each derived pack price rounds half up, then multiplies by the unit count. Purchase amounts round once per category.
- The ledger stores a shop snapshot and movement lines for each numbered bill. The business date is fixed at commit. A unique order token, payments and stock writes share one SQLite transaction. Undo posts a linked reversing entry and restores the prior valuation only if no later movement or settlement intervened.
- Gross profit uses the weighted cost of stock issued on sales. Unknown costs and negative inventory invalidate the affected valuation until the category reaches zero. Wastage and physical returns are stock operations. They do not create a cash refund.
- Accounts show remaining debt on invoices in the selected date range. Settlements allocate oldest first within that range. Receipts are commercial records, not certified tax invoices.
- Backup uses authenticated AES-GCM encryption with a password-derived key. Store the password separately. Restore replaces the ledger in a database transaction, keeps the device PIN setting and checks integrity. Device storage protection still matters because the working database is plain SQLite.

## Release checks

Use a disposable shop on a physical device. Check cold launch and process termination in airplane mode, date rollover, storage exhaustion, print/share, PIN, restore after reinstall and corrupted backup rejection. Verify Hindi and Marathi text rendering, large text and screen reader labels. Configure production signing before distributing either platform.

Profile a representative Android device in profile mode. Measure tap-to-frame latency, commit-to-ready latency and frame timings with DevTools. Target under 100 ms tap feedback, under 300 ms typical checkout and 60 fps. Time ordinary orders with shopkeepers against the three-second goal. Automated tests alone cannot validate these targets.

The bundled Manrope and Noto Sans Devanagari licenses are in assets.
