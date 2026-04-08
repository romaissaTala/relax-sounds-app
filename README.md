
# 🌙 Relax Sounds App

[![Flutter Version](https://img.shields.io/badge/Flutter-3.41.0-blue.svg)](https://flutter.dev)
[![Dart Version](https://img.shields.io/badge/Dart-3.11.0-blue.svg)](https://dart.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A beautifully designed meditation and sleep aid application that helps users relax, focus, and sleep better through high-quality ambient sounds.

## 📱 Screenshots

<div align="center">
  <img src="demo/relax_app.pdf" width="200" alt="App Screenshot 1" />
  <img src="demo/relax_app.pdf" width="200" alt="App Screenshot 2" />
</div>

> **Note**: View the full design mockups in `demo/relax_app.pdf`

## ✨ Features

### 🎵 Audio Features
- **High-quality ambient sounds**: Rain, fire crackling, ocean waves, forest, white noise
- **Multi-track mixing**: Play multiple sounds simultaneously
- **Individual volume control**: Adjust each sound's volume independently
- **Sleep timer**: Auto-stop playback after specified duration
- **Background playback**: Continue playing when app is in background

### 💾 Offline Capabilities
- **Download sounds** for offline listening
- **Local caching** with Hive database
- **No internet? No problem** - Play downloaded content anytime

### 🎨 User Experience
- **Beautiful dark theme** optimized for night use
- **Glassmorphism UI design** with modern aesthetics
- **Smooth animations** using Lottie and AnimateDo
- **Portrait mode only** for consistent experience

### 📊 Statistics & Tracking
- **Sleep session tracking** with duration logs
- **Favorite sounds** playlist
- **Most played sounds** analytics
- **Weekly/Monthly listening statistics**

### ⚙️ Settings
- **Default volume** preferences
- **Auto-play** on app start
- **Theme customization** (Dark/Light)
- **Notification controls**

## 🏗️ Architecture

```
lib/
├── core/                    # Core functionality
│   ├── di/                 # Dependency injection (GetIt)
│   ├── themes/             # App themes
│   ├── router/             # GoRouter configuration
│   └── network/            # API clients (Freesound API)
├── features/
│   ├── home/               # Home screen with sound grid
│   │   ├── data/          # Data sources & repositories
│   │   ├── domain/        # Entities & use cases
│   │   └── presentation/  # BLoC & UI components
│   ├── player/            # Audio player with BLoC
│   ├── settings/          # App settings management
│   ├── statistics/        # Sleep session tracking
│   ├── splash/            # Splash screen
│   ├── onboarding/        # First-time user flow
│   └── sleep_reflection/  # Sleep quality journal
```

## 🛠️ Tech Stack

| Category | Technology |
|----------|-----------|
| **Framework** | Flutter 3.41.0 |
| **Language** | Dart 3.11.0 |
| **State Management** | BLoC/Cubit |
| **Dependency Injection** | GetIt |
| **Local Storage** | Hive + Hive Flutter |
| **Audio Playback** | AudioPlayers |
| **Networking** | Dio + Retrofit |
| **Routing** | GoRouter |
| **Animations** | Lottie, AnimateDo |
| **UI Effects** | GlassKit (glassmorphism) |
| **Backend** | Firebase Core (analytics) |
| **Audio API** | Freesound.org API |
