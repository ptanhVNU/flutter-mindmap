# Flutter MindMap 🧠

A powerful and interactive mind mapping widget for Flutter applications with advanced tree layout algorithms and smooth animations.

## 🎯 Demo
![Mind Map Screenshot](demo.png)

**[🌐 Try the Live Demo](https://flutter-mindmap.web.app)**

## ✨ Features

- **Dynamic Node Management**: Add, edit, and delete nodes with real-time updates
- **Dual Theme Support**: Built-in dark and light themes with customizable colors
- **Interactive Controls**: 
  - Pan and zoom functionality
  - Drag nodes to reorganize
  - Smooth animations between node transitions
- **Smart Layout**: Advanced tree layout algorithm that prevents node overlapping
- **Responsive Design**: Adapts to different screen sizes and orientations
- **Customizable**: Extensive configuration options for styling and behavior

## 🏗️ Architecture & Acknowledgments

This package combines the best of existing Flutter packages:

- **UI Components**: Inspired by and adapted from [`flutter_flow_chart`](https://pub.dev/packages/flutter_flow_chart) for the interactive canvas and node rendering system
- **Tree Layout Algorithm**: Enhanced tree positioning algorithm based on [`graphview`](https://pub.dev/packages/graphview) to prevent node overlapping and create optimal spacing

The implementation includes significant improvements and customizations:
- Collision detection and resolution system
- Smooth animation transitions
- Enhanced touch interactions

## 🚀 Getting Started

To use this package locally in your Flutter app, follow these steps:

### 1. Clone or Download the Package
```bash
git clone https://github.com/your-username/flutter-mindmap.git
```

### 2. Add to Your App's `pubspec.yaml`
```yaml
dependencies:
  flutter_mindmap:
    path: ../flutter-mindmap  # Adjust path to your local package location
```

### 3. Install Dependencies
```bash
flutter pub get
```

### 4. Import in Your Dart Code
```dart
import 'package:flutter_mindmap/flutter_mindmap.dart';
```