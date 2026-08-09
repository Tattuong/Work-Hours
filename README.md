# Work Hours

Personal time tracking and pay estimation for hourly workers.

- Clock in / clock out manually
- Weekly timesheet with overtime badges
- Earnings charts and export (CSV/PDF via shop unlock)
- AdMob ads (removable via IAP or shop coins)
- In-app shop: themes, backgrounds, skins, premium features
- Google Billing: 10 coin packs (`wh_pack_1` … `wh_pack_10`) + remove ads
- Remote IAP config: https://api2.blwsmartware.net/N225.json

**Package:** `com.workhoursmng.workhours`

## Build

```bash
flutter pub get
python3 tool/generate_logo.py
dart run flutter_launcher_icons
flutter build appbundle --release
```

Replace AdMob test IDs in `lib/core/services/ad_service.dart` and `AndroidManifest.xml` before publishing.
