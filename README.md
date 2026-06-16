# Microma

E-commerce shopping app built with Flutter. Browse products, manage cart, wishlist, and complete checkout with Paystack payment integration.

## Prerequisites

- Flutter SDK (^3.6.2)
- Dart SDK (^3.6.2)

## Getting Started

1. **Clone and install dependencies**
   ```bash
   flutter pub get
   ```

2. **Configure API base URL**  
   Edit `lib/api_service/base_url.dart` if your API endpoint differs from the default.

3. **Run the app**
   ```bash
   flutter run
   ```

## Building for Release

### Android

1. **Create a keystore** (first time only)
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. **Create `android/key.properties`** (copy from `key.properties.example`)
   ```properties
   storePassword=your_keystore_password
   keyPassword=your_key_password
   keyAlias=upload
   storeFile=../path/to/your/upload-keystore.jks
   ```

3. **Build release APK/App Bundle**
   ```bash
   flutter build apk --release
   # or for Play Store:
   flutter build appbundle --release
   ```

### iOS

1. Open `ios/Runner.xcworkspace` in Xcode.
2. Configure signing & capabilities for your team.
3. Build:
   ```bash
   flutter build ios --release
   ```

## Project Structure

- `lib/api_service/` - API calls and services
- `lib/screens/` - App screens
- `lib/widgets/` - Reusable components
- `lib/model/` - Data models

## App IDs

- **Android:** `com.netyark.app`
- **iOS:** `com.netyark.app`

## License

Proprietary - All rights reserved.
