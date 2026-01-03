# SMS Scheduler Pro 📱

[![Flutter](https://img.shields.io/badge/Flutter-3.19-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0-0175C2?logo=dart)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A powerful, modern Android application for scheduling SMS campaigns to individuals and groups. Built with Flutter, employing Clean Architecture and Riverpod for state management.

## ✨ Features

- **Smart Scheduling**: Schedule SMS campaigns for precise future times (uses `AndroidAlarmManager` for reliability).
- **Group Management**: Create and manage contact groups easily.
- **Bulk Sending**: Send messages to hundreds of contacts efficiently.
- **Direct Send**: Quick-send to manually entered numbers or existing groups.
- **Modern Dashboard**: Glassmorphism-inspired UI with real-time analytics (Sent, Failed, Pending).
- **Message Templates**: Save recurring messages for quick access.
- **Offline First**: Local SQLite database (Drift) ensures data privacy and offline availability.
- **Performance**: Optimized for large contact lists (5000+) with search debouncing.

## 🛠 Tech Stack

- **Framework**: Flutter (Android)
- **State Management**: [Riverpod](https://riverpod.dev)
- **Database**: [Drift](https://drift.simonbinder.eu) (SQLite)
- **Navigation**: [GoRouter](https://pub.dev/packages/go_router)
- **Background Tasks**: [AndroidAlarmManager Plus](https://pub.dev/packages/android_alarm_manager_plus)
- **Contacts**: [Flutter Contacts](https://pub.dev/packages/flutter_contacts)

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.16+)
- Android Studio / VS Code
- Android Device/Emulator (Min SDK 21)

### Installation

1. **Clone the repository**
   ```bash
   https://github.com/TISANKAN/SMS-SCHEDULER.git
   cd sms_scheduler_pro
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Run Code Generation** (for Riverpod & Drift)
   ```bash
   dart run build_runner build -d
   ```

4. **Run the App**
   ```bash
   flutter run
   ```

## 🏗 Architecture

The app follows **Feature-First Clean Architecture**:

```
lib/
├── core/                # Shared logic (Database, Theme, Services)
├── features/
│   ├── analytics/       # Dashboard & Stats
│   ├── campaigns/       # Composer & History
│   ├── contacts/        # Contact Management
│   ├── groups/          # Group Management
│   └── templates/       # Message Templates
└── main.dart            # Entry Point
```

## 📸 Screenshots

*(Add your screenshots here)*

## 🤝 Contributing

Contributions are welcome! Please read `CONTRIBUTING.md` for details on our code of conduct, and the process for submitting pull requests.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Tisankan**

- 🌐 Website: [tisankan.dev](https://tisankan.dev)
- 📧 Email: [hello@tisankan.dev](mailto:hello@tisankan.dev)
- 🐙 GitHub: [@TISANKAN](https://github.com/TISANKAN)
