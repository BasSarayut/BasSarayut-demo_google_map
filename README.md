# Google Maps Demo (Flutter) 🗺️📍

A modern, high-performance Google Maps application built with Flutter & Riverpod.
Featuring a premium **Red & White** aesthetic, real-time location tracking, and geocoding capabilities.

<p align="center">
  <img src="assets/icon/app_icon.png" width="120" alt="App Icon" />
</p>

## ✨ Features

- **Real-time Location**: Smoothly tracks user location with custom markers.
- **Geocoding**:
  - **Reverse**: Converts coordinates to readable Thai addresses.
  - **Forward**: Search for locations by name (e.g., "Siam Paragon").
- **Smart UI**:
  - **Debouncing**: Optimizes API usage by delaying search requests.
  - **Glassmorphic Design**: Modern, clean, and responsive interface.
  - **Red & White Theme**: Professional color scheme.
- **Security**: API Keys are secured using `key.properties` and `.xcconfig`.

## 🛠️ Tech Stack

- **Framework**: Flutter (Dart)
- **State Management**: Flutter Riverpod
- **Maps**: `google_maps_flutter`
- **Location**: `location`, `geocoding`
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
