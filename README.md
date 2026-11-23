# 📓 مذكرتي (Mudhakirati)

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Hive](https://img.shields.io/badge/Hive-NoSQL-orange?style=for-the-badge)

**مذكرتي (Mudhakirati)** هو تطبيق شخصي لإدارة المعرفة والملاحظات مبني بـ **Flutter**. يتيح للمستخدم حفظ أفكاره واقتباساته وملاحظاته وروابطه بشكل منظّم وآمن على جهازه دون الحاجة للإنترنت.

> *Mudhakirati* is a robust, offline-first personal knowledge management app built with Flutter — designed for Arabic-speaking users who want to store, organize, and retrieve their ideas, quotes, notes, and links.

## ✨ Features

- **📂 Dynamic Categorization**: Create custom categories with unique icons and colors.
- **� Rich Content**: Support for Notes, Quotes, and Links with **image attachments** and direct **URL launching**.
- **🌓 Dark & Light Mode**: Fully adaptive theme system.
- **🌍 Localization**: Full support for English and Arabic (RTL).
- **💾 Offline-First**: Built on **Hive NoSQL database** for blazing-fast performance without internet.
- **🛡️ Backup & Restore**: Securely export your data to JSON and restore it anytime.
- **🔍 Smart Search & Filtering**: Filter by category, type, or tags instantly.

## 🛠 Tech Stack & Architecture

This project follows the **MVVM (Model-View-ViewModel)** pattern to ensure separation of concerns and testability.

- **Framework**: Flutter (Dart)
- **State Management**: [flutter_bloc](https://pub.dev/packages/flutter_bloc) (Cubit)
- **Local Database**: [hive](https://pub.dev/packages/hive)
- **Navigation**: Standard Navigator 2.0
- **UI Components**: Custom animated widgets, Google Fonts (Cairo).
- **Utils**: `path_provider`, `file_picker`, `intl`.

## 📸 App Showcase

<div align="center">
  <img src="assets/icon/images/app.png" width="48%" alt="Showcase 1" />
  <img src="assets/icon/images/app2.png" width="48%" alt="Showcase 2" />
</div>

<!-- 
Note: Place your 'banner.png' image inside the 'assets' folder.
The image will appear here automatically on GitHub.
-->

<br />

## 🚀 Getting Started

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/mudhakirati.git
   ```
2. **Install dependencies:**
   ```bash
   flutter pub get
   ```
3. **Run the app:**
   ```bash
   flutter run
   ```

## 📂 Project Structure

```
lib/
├── models/         # Data models & Hive Adapters
├── services/       # Database & Settings Services
├── viewmodels/     # Cubits (Business Logic)
├── views/
│   ├── screens/    # Full app screens
│   └── widgets/    # Reusable UI components
└── utils/          # Themes, Helpers, Localization
```


