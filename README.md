# Hisab-Khata — Udhaar Khata App

**Bina login ke udhaar khata.** Kisne kitna liya, kitna diya — poora hisaab ek jagah, phone me hi save.

## Features

- 👤 **Naya khata banao** — naam + phone, search bhi hota hai
- 💰 **Liya (⬇️) / Diya (⬆️)** — rakam, wajah (note) aur date ke saath add karo
- 📊 **Total hisaab** — kitna lena hai, kitna dena hai, kitnon ka barabar hai
- 🤝 **Hisab barabar karo** — ek tap me balance 0, entry bhi ban jati hai
- 🔍 **Search** — naam ya number se dhoondho
- 🗑️ Entry delete (lambi der dabao ya 🗑️ icon), khata delete bhi
- 🔒 **No login, no ads** — saara data sirf tumhare phone me

## Balance ka matlab

- **+ (hara)** = usse **lena** hai (tumne diya tha, wapas aana hai)
- **− (laal)** = usko **dena** hai (tumne liya tha, wapas dena hai)
- **0** = hisab barabar ✅

## Tech

- Flutter, Material 3, Fraunces + Inter fonts (offline bundled)
- `shared_preferences` me save — bina internet ke chalta hai
- Fixed debug signing key — updates seedha install hote hain

## Structure

```
lib/
  main.dart
  theme.dart            cream + deep green + terracotta
  format.dart           ₹ (Indian style) + dates + version compare
  models/khata.dart     Person, Transaction, summary, search
  storage/khata_store.dart   phone me save
  screens/home_screen.dart          list + total hisaab
  screens/person_detail_screen.dart ek shakhs ka pura hisaab
tool/check.dart         logic tests (dart tool/check.dart)
assets/fonts/           Fraunces + Inter
assets/icon/            app icon
android_res/            icon + splash (CI copy karta hai)
signing/                fixed signing key (base64)
```

## Build

GitHub Actions se APK banta hai (`.github/workflows/build.yml`).
Version badalte waqt `pubspec.yaml` ka `version:` aur `lib/format.dart` ka `kAppVersion` dono badal dein.
