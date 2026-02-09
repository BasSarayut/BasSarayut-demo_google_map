# Google Maps Demo (Flutter) 🗺️📍

A modern, high-performance Google Maps application built with Flutter & Riverpod.
Featuring a premium **Red & White** aesthetic, smart search capabilities, and an intuitive user experience.

<p align="center">
  <img src="assets/icon/app_icon.png" width="120" alt="App Icon" />
</p>

## ✨ Key Features

### 📍 Intelligent Map Interaction

- **Smart Zoom**: The map intelligently manages zoom levels. Tapping preserves your current view, while searching zooms in (Level 17) to show details.
- **Real-time Location**: Smoothly tracks user location with custom markers and camera animations.
- **Place Names**: displays specific place names (e.g., "Central World") instead of just generic addresses.

### 🔍 Advanced Search

- **Full-Screen Search**: A dedicated search experience with instant results.
- **Recent History**: Remembers your last 10 searches, persisting them even after you close the app.
- **Thailand Optimization**: Search results are biased towards Thailand for better local relevance.

### 🎨 Premium UI/UX

- **Red & White Theme**: A professional, clean color scheme used throughout the app.
- **Glassmorphic Design**: Modern bottom sheets and overlays.
- **Dynamic Bottom Panel**: improved information display with "Get Directions" and "Confirm" actions.

## 🛠️ Tech Stack

- **Framework**: Flutter (Dart)
- **State Management**: Flutter Riverpod
- **Maps**: `google_maps_flutter`
- **Location**: `location`, `geocoding`
- **Storage**: `shared_preferences` (for search history)
- **Architecture**: MVVM (Model-View-ViewModel)

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.x)
- Google Maps API Key (Android & iOS) with **Maps SDK for Android**, **Maps SDK for iOS**, and **Geocoding API** enabled.

### 🔐 Security Setup (CRITICAL)

This project uses secure file storage for API Keys. You **MUST** create the following files before running the app.

#### 1. Android

Create `android/key.properties`:

```properties
googleMapsApiKey=YOUR_ANDROID_API_KEY
```

#### 2. iOS

Create `ios/Flutter/Secrets.xcconfig`:

```xcconfig
GOOGLE_MAPS_API_KEY=YOUR_IOS_API_KEY
```

> **Note**: These files are ignored by Git to protect your secrets.

### 📦 Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/BasSarayut/demo_google_map.git
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app:
   ```bash
   flutter run
   ```

## 📄 License

This project is licensed under the MIT License.
