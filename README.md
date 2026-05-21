# Maps Flutter
  
A fully-featured Flutter application focused on maps and location, utilizing Mapbox, Geolocator, and Riverpod for state management.

## 🌟 Features

- **Interactive Maps**: Integrates Mapbox for beautiful, high-performance customizable maps.
- **Live Geolocation**: Real-time user location tracking and geospatial queries.
- **Permissions Handling**: Graceful location permission requests across iOS and Android.
- **Network Requests**: Robust REST API networking utilizing `dio`.
- **State Management**: Reactive, safe, and clean global state management with `flutter_riverpod`.
- **Environment Targeting**: Securely manage API keys using `flutter_dotenv`.

## 🛠️ Tech Stack & Dependencies

- [Flutter](https://flutter.dev/) - UI Toolkit
- [Mapbox Maps Flutter](https://docs.mapbox.com/flutter/maps/guides/) - Rendering maps
- [Geolocator](https://pub.dev/packages/geolocator) - Fetching GPS coordinates
- [Riverpod](https://riverpod.dev/) - Reliable state management
- [Dio](https://pub.dev/packages/dio) - HTTP networking
- [Permission Handler](https://pub.dev/packages/permission_handler) - Handling OS permissions
- [Flutter DotEnv](https://pub.dev/packages/flutter_dotenv) - Environment variable management

## 📂 Project Structure

```text
lib/
├── config/       # App configurations, constants, theme styles
├── models/       # Data classes, DTOs, JSON serialization
├── providers/    # Riverpod state providers and controllers
├── screens/      # Full-page UI views / Flutter routes
├── services/     # API clients, local storage, geolocation services
├── widgets/      # Reusable UI components
└── main.dart     # Entry point of the application
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (version ^3.11.5)
- Active [Mapbox Account](https://account.mapbox.com/) and Public/Secret access tokens.

### Installation

1. Clone the repository and navigate into the folder:
   ```bash
   git clone https://github.com/tezivindh/f_maps.git
   cd maps_flutter
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Setup Environment Variables:
   Create a `.env` file in the root of the project to hold your API keys securely:
   ```bash
   MAPBOX_ACCESS_TOKEN=your_mapbox_public_key_here
   ```

4. Mapbox Secret Token Setup (Platform-Specific):
   To download Mapbox SDK dependencies natively, ensure your Mapbox Secret Token is injected into your global gradle/netrc configuration.
   Refer to the [Mapbox Flutter Installation Guide](https://docs.mapbox.com/flutter/maps/guides/install/) for configuring `.netrc` (iOS/macOS) and `gradle.properties` (Android).

5. Run the app:
   ```bash
   flutter run
   ```

## 📝 License
This project is open-source and available under the MIT License.