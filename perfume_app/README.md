# 🌹 Fragrance Studio - Flutter App

A luxury perfume sample selection app for your office. Customers browse your fragrance collection, choose a perfume, enter their desired concentration (%), name, and phone — and the order is sent directly to you via WhatsApp.

---

## ⚙️ Setup Instructions

### 1. Prerequisites
- Flutter SDK (3.2.0+): https://docs.flutter.dev/get-started/install
- Android Studio or VS Code with Flutter extension

### 2. Configure Your WhatsApp Number
Open `lib/utils/constants.dart` and set your WhatsApp number:
```dart
const String kAdminWhatsApp = '+971500000000'; // ← Replace with your number
```
Include country code (e.g., +971 for UAE, +966 for Saudi Arabia).

### 3. Set Admin Password
In `lib/utils/constants.dart`:
```dart
const String kAdminPassword = '1234'; // ← Change this!
```

### 4. Install Dependencies
```bash
flutter pub get
```

### 5. Run the App
```bash
flutter run
```

### 6. Build APK (for distribution)
```bash
flutter build apk --release
```
The APK will be at `build/app/outputs/flutter-apk/app-release.apk`

---

## 📱 App Features

### Customer Side
- Browse perfume collection in a beautiful dark luxury UI
- Filter by brand using chips
- Search by name or "Inspired By"
- View full perfume details (photo, description, scent notes)
- Enter desired **concentration %** (manual input, e.g., 10%, 25.5%, 30%)
- Fill in name and phone number
- Submit request → opens **WhatsApp** with a pre-filled formatted message sent to your number

### Admin Side
- Access: **Long press the settings icon** (top-right corner of home screen)
- Default password: `1234`
- **Manage Perfumes**: Add, edit, delete perfumes with photos
- **Manage Brands**: Add, edit, delete brands with logos
- All data is saved locally on the device

---

## 🌐 Language Toggle
- Tap the **EN | AR** toggle in the top navigation bar
- The entire app switches between English and Arabic
- RTL/LTR layout changes automatically
- All fields support both languages

---

## 📋 WhatsApp Message Format
When a customer submits a request, you receive:
```
🌹 New Sample Request
━━━━━━━━━━━━━━━━━━
👤 Name: Ahmed Al-Rashid
📱 Phone: +971501234567
━━━━━━━━━━━━━━━━━━
🎀 Perfume: Royal Oud
🏷️ Brand: Elite Oud
💡 Inspired By: Creed Royal Oud
💧 Concentration: 20%
📝 Notes: Please make it lighter than the original
━━━━━━━━━━━━━━━━━━
```

---

## 📁 Project Structure
```
lib/
├── main.dart               # App entry & theme
├── models/
│   ├── perfume.dart        # Perfume data model
│   └── brand.dart          # Brand data model
├── providers/
│   └── app_provider.dart   # State management
├── screens/
│   ├── home_screen.dart         # Browse collection
│   ├── perfume_detail_screen.dart # Details + order form
│   └── admin/
│       ├── admin_login_screen.dart
│       ├── admin_dashboard_screen.dart
│       ├── manage_perfumes_screen.dart
│       ├── add_edit_perfume_screen.dart
│       ├── manage_brands_screen.dart
│       └── add_edit_brand_screen.dart
├── widgets/
│   └── widgets.dart        # Reusable UI components
└── utils/
    ├── constants.dart      # Colors, config
    └── app_strings.dart    # EN/AR translations
```

---

## 🎨 Design
- **Dark luxury theme** with gold (#C9A84C) accents
- Deep black background with warm gold typography
- Smooth cards, elegant typography
- Fully responsive layout

---

## 🔧 Android Permissions (Required)
Add to `android/app/src/main/AndroidManifest.xml`:
- `READ_EXTERNAL_STORAGE` / `READ_MEDIA_IMAGES` — for photo picker
- `CAMERA` — optional, for taking photos
- `INTERNET` — for WhatsApp URL launch

## 🍎 iOS Permissions (Required)
Add to `ios/Runner/Info.plist`:
```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs photo library access to add perfume images.</string>
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to take perfume photos.</string>
```
