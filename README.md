<p align="center">
  <img src="docs/screenshots/icon.png" alt="Prayly icon" width="140" height="140" />
</p>

<h1 align="center">Prayly</h1>

<p align="center">
  <strong>Prayer times, tracking, nearby mosques and qibla, on phone and watch</strong>
</p>

<p align="center">
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.9+-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.5+-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart"></a>
  <a href="https://github.com/furkankisisel/prayly/actions"><img src="https://img.shields.io/badge/CI-Passing-brightgreen?style=for-the-badge&logo=github-actions&logoColor=white" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="License"></a>
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20Wear%20OS-lightgrey?style=for-the-badge" alt="Platforms">
</p>

<p align="center">
  <a href="#-overview">Overview</a> •
  <a href="#-features">Features</a> •
  <a href="#-structure">Structure</a> •
  <a href="#-getting-started">Getting Started</a> •
  <a href="#-author">Author</a>
</p>

---

## 📖 Overview

Prayly calculates prayer times on the device, so it works offline. Every prayer you log lights a window in a pixel-art mosque that grows as you level up.

<p align="center">
  <img src="docs/screenshots/today.png" alt="Today" width="200" />
  <img src="docs/screenshots/tracker.png" alt="Tracker" width="200" />
  <img src="docs/screenshots/level.png" alt="Level" width="200" />
</p>
<p align="center">
  <img src="docs/screenshots/mosques.png" alt="Nearby mosques" width="200" />
  <img src="docs/screenshots/themes.png" alt="Themes" width="200" />
</p>
<p align="center">
  <img src="docs/screenshots/watch.png" alt="Watch tile, app and qibla" width="700" />
</p>

## ✨ Features

- **Today**: countdown, seven times a day (Diyanet and other methods), 30-day table, kerahat and holy-night notices
- **Alerts**: ten days scheduled ahead, per-prayer choices, restored after a reboot. Melodies and short adhan recordings are included ([sources](docs/SESLER.md))
- **Tracker**: calendar, on-time / congregation / late, mosque per prayer, missed-prayer (qada) ledger, excused days
- **Level**: XP, streaks with shields, daily and weekly goals, badges. All of it is derived from the log, so corrections always add up
- **Mosques**: map and list from OpenStreetMap, with "leave in N minutes" for the next prayer
- **Go together**: share an invite, or meet people going to the same mosque ([needs a server](docs/BIRLIKTE.md))
- **Qibla**: corrected from magnetic to true north
- **Themes**: colour palettes that also change the mosque scene and the widgets
- **Backup**: your log and settings in one file that you keep
- **Home-screen widgets**: next prayer, full day, and a tracker you mark by tapping. Redrawn only at prayer times, so nothing ticks
- **Wear OS**: next-prayer tile, watch-face complication, times and qibla compass ([install guide](docs/SAAT.md))

## 🏗️ Structure

```text
lib/
├── app/              # App root, tabs, profile
├── core/theme/       # Colours, typography, app settings
├── features/         # today, prayer_times, prayer_tracker, game,
│                     # mosques, companion, qibla, settings, onboarding
├── shared/           # Sky scene, pixel numbers, common widgets
└── l10n/             # Translations
android/
├── app/              # Phone app: home-screen widgets, ringer, watch sync
├── wear/             # Watch app (Kotlin, Compose for Wear OS)
└── shared/           # Schedule reader used by both
scripts/              # Generators for the icons and melodies
supabase/             # Database for "Go together"
```

## 🚀 Getting Started

```bash
flutter pub get
flutter test
flutter run
```

---

## 🧪 Continuous Integration (CI)

This repository enforces automated quality gates on every push and pull request via [GitHub Actions](.github/workflows/ci.yml):
- Static code analysis (`flutter analyze --no-fatal-infos`)
- Automated unit and widget tests (`flutter test`)
- Code formatting verification

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!
Feel free to check the [issues page](https://github.com/furkankisisel/prayly/issues).

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'feat: Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

Distributed under the **MIT License**. See [`LICENSE`](LICENSE) for more information.

---

## 👤 Author

**Furkan Çalık**
- GitHub: [@furkankisisel](https://github.com/furkankisisel)
- Email: [furkancalk325@gmail.com](mailto:corporate.furkan@gmail.com)
- Project Repository: [https://github.com/furkankisisel/prayly](https://github.com/furkankisisel/prayly)
