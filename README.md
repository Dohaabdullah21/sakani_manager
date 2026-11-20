# Sakani · سكني

Offline Android apartment rental management for a single residential building. Built with Flutter, GetX, SQLite, GetStorage and Android secure storage. Arabic and English are available throughout the application.

Open the directory containing `pubspec.yaml` in VS Code. Use Flutter 3.50.1, a full JDK 21 and the Android SDK. Connect an Android 7.0+ device or emulator.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --debug
```

The first launch opens an empty Arabic dashboard. Add an apartment and tenant, create a lease and record a receipt. Settings can insert a linked example in a single database transaction. Rent uses consecutive 30-day periods. The dashboard displays rent collected in YER. The payments screen also includes deposits and miscellaneous receipts.

- [Windows setup, LDPlayer and university requirement mapping in Arabic](README_AR.md)
- [Architecture and PIN protection](docs/architecture.md)
- [Billing, relationships and schema version](docs/database_design.md)
- [Executable SQLite schema](docs/schema.sql)

Tests exercise repositories' SQLite storage on an isolated in-memory database, date and payment calculations, preference persistence, PIN verification, guarded navigation and small-screen layouts. A debug APK is generated at `build/app/outputs/flutter-apk/app-debug.apk`.
