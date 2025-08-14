# Flutter Reward Tracker

A beautiful reward tracking app where users complete boxes to earn time. Built with Flutter for cross-platform mobile deployment.

## Features

- **10-Box = 1-Hour System**: Complete 10 boxes to earn 1 hour of reward time
- **Infinite Grid**: Scrollable grid that expands as you progress
- **Time Bank**: Track and use your earned time with built-in timer functionality
- **Visual Progress**: Beautiful progress bars and milestone celebrations
- **Persistent Storage**: Your progress is saved using SharedPreferences
- **Haptic Feedback**: Satisfying tactile responses when completing boxes
- **Clean UI**: Modern Material Design with gradient backgrounds

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / Xcode for deployment

### Installation

1. Clone or extract this project
2. Open terminal in the project directory
3. Run the following commands:

```bash
flutter pub get
flutter run
```

### Building for Production

**Android APK:**
```bash
flutter build apk --release
```

**iOS (requires macOS with Xcode):**
```bash
flutter build ios --release
```

## Project Structure

```
flutter_reward_tracker/
├── lib/
│   └── main.dart          # Main application code
├── assets/
│   └── whale_logo.png     # App logo asset
├── android/               # Android-specific files
├── ios/                   # iOS-specific files
├── test/                  # Unit tests
└── pubspec.yaml          # Dependencies and configuration
```

## Dependencies

- `flutter`: Core framework
- `shared_preferences`: Local data persistence
- `cupertino_icons`: iOS-style icons

## How to Use

1. **Complete Boxes**: Tap boxes in the grid to mark them as completed
2. **Earn Time**: Every 10 completed boxes = 1 hour of earned time
3. **Use Time**: Switch to Timer screen to use your earned time
4. **Track Progress**: View your current progress toward the next hour milestone

## Deployment

This project is ready for deployment to:
- **Codemagic**: Upload the entire project folder
- **Local Build**: Use `flutter build apk` or `flutter build ios`
- **Google Play Store**: Use the generated APK from `flutter build apk --release`
- **Apple App Store**: Use Xcode with the iOS build

## License

This project is open source and available under the MIT License.