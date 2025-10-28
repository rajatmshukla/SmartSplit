# SmartSplit 📱💰

**AI-Powered Receipt Scanning and Bill Splitting App**

SmartSplit is a modern mobile application that uses advanced OCR and AI technologies to scan receipts, extract items automatically, and intelligently split bills among friends. Built with Flutter, Firebase, and Google Cloud APIs.

---

## 🌟 Features

### Core Capabilities
- **📸 Smart Receipt Scanning**
  - Camera & gallery support
  - AI-powered OCR using Google Cloud Vision
  - Automatic edge detection and image enhancement
  - Support for multiple languages

- **🌐 Multi-Language Support**
  - Automatic text translation using Google Translate API
  - Extract receipts in any language and translate to English
  - Support for 13+ languages

- **📊 Intelligent Item Extraction**
  - Automatic merchant name detection
  - Item name and price parsing
  - Quantity detection
  - Tax and tip calculation
  - Category auto-suggestion (Food, Beverage, Household, etc.)

- **🔍 Barcode/QR Code Scanning**
  - Scan product barcodes for verification
  - Product lookup integration ready
  - ML Kit powered recognition

- **💸 Flexible Bill Splitting**
  - **Equal Split**: Divide equally among all people
  - **By Item Assignment**: Assign specific items to individuals
  - **Custom Split**: Set custom percentages per person
  - **Shared Items**: Split items among multiple people
  - Automatic tax and tip distribution

- **💱 Multi-Currency Support**
  - Live exchange rates using ExchangeRate.host API
  - Automatic currency detection from receipts
  - Support for 20+ major currencies
  - Real-time conversion

- **📈 Expense Analytics**
  - Beautiful charts and visualizations using fl_chart
  - Spending by category breakdown
  - Monthly trend analysis
  - Top merchants tracking
  - Total spending summaries

- **🔥 Firebase Integration**
  - User authentication (Email/Password)
  - Cloud Firestore for data storage
  - Firebase Storage for receipt images
  - Real-time syncing across devices
  - Offline support

- **👥 Group Sharing**
  - Share receipts with friends
  - Collaborative bill splitting
  - Real-time updates
  - Group expense tracking

- **📤 Export Functionality**
  - Export to CSV
  - Generate PDF receipts
  - Share via email/messaging apps

- **🎨 Modern UI/UX**
  - Material 3 Design
  - Dark mode support
  - Responsive layouts
  - Smooth animations
  - Intuitive navigation

---

## 🛠️ Tech Stack

### Frontend
- **Flutter 3.x** - Cross-platform mobile framework
- **Dart 3.x** - Programming language
- **Material 3** - Modern design system

### Backend & Services
- **Firebase**
  - Authentication
  - Cloud Firestore (Database)
  - Firebase Storage (File storage)
  - Firebase Analytics

### APIs & Libraries
- **Google Cloud Vision API** - OCR text extraction
- **Google Translate API** - Multi-language translation
- **ExchangeRate.host API** - Currency conversion
- **ML Kit** - Barcode scanning

### State Management
- **Riverpod** - State management
- **Provider** - Dependency injection

### Key Packages
```yaml
- firebase_core, firebase_auth, cloud_firestore
- google_ml_kit, google_mlkit_text_recognition
- camera, image_picker
- http, dio
- fl_chart (Analytics)
- pdf, printing (Export)
- intl (Internationalization)
```

---

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

1. **Flutter SDK** (3.0 or higher)
   ```bash
   flutter --version
   ```

2. **Dart SDK** (3.0 or higher)

3. **Android Studio** or **Xcode**
   - Android Studio for Android development
   - Xcode for iOS development (macOS only)

4. **Firebase CLI**
   ```bash
   npm install -g firebase-tools
   ```

5. **Google Cloud Account**
   - For Cloud Vision API
   - For Translate API

---

## 🚀 Setup Instructions

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/SmartSplit.git
cd SmartSplit
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Firebase Setup

#### a. Create a Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Follow the setup wizard

#### b. Add Android App
1. In Firebase Console, click "Add app" → Android
2. Package name: `com.smartsplit.app`
3. Download `google-services.json`
4. Place it in `android/app/`

#### c. Add iOS App
1. In Firebase Console, click "Add app" → iOS
2. Bundle ID: `com.smartsplit.app`
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/`

#### d. Enable Firebase Services
1. **Authentication**: Enable Email/Password sign-in
2. **Firestore**: Create database in production mode
3. **Storage**: Enable Firebase Storage

#### e. Firestore Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    match /receipts/{receiptId} {
      allow read, write: if request.auth != null &&
        (resource.data.userId == request.auth.uid ||
         request.auth.uid in resource.data.sharedWithUsers);
    }

    match /transactions/{transactionId} {
      allow read, write: if request.auth != null &&
        resource.data.userId == request.auth.uid;
    }
  }
}
```

### 4. Google Cloud APIs Setup

#### a. Enable APIs
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing
3. Enable the following APIs:
   - Cloud Vision API
   - Cloud Translation API

#### b. Create API Keys
1. Go to "Credentials" → "Create Credentials" → "API Key"
2. Copy the API key for Vision API
3. Create another key for Translate API (or use the same)

### 5. Environment Configuration

Create a `.env` file in the root directory:

```env
# Firebase Configuration
FIREBASE_API_KEY=your_firebase_api_key_here
FIREBASE_APP_ID=your_firebase_app_id_here
FIREBASE_MESSAGING_SENDER_ID=your_messaging_sender_id_here
FIREBASE_PROJECT_ID=your_project_id_here
FIREBASE_STORAGE_BUCKET=your_storage_bucket_here

# Google Cloud APIs
GOOGLE_CLOUD_VISION_API_KEY=your_cloud_vision_api_key_here
GOOGLE_TRANSLATE_API_KEY=your_translate_api_key_here
GOOGLE_CLOUD_PROJECT_ID=your_google_cloud_project_id_here

# Currency Exchange API
EXCHANGE_RATE_API_KEY=your_exchange_rate_api_key_here
EXCHANGE_RATE_BASE_URL=https://api.exchangerate.host

# App Configuration
APP_NAME=SmartSplit
DEFAULT_CURRENCY=USD
DEFAULT_LANGUAGE=en

# Feature Flags
ENABLE_ANALYTICS=true
ENABLE_CRASH_REPORTING=true
ENABLE_VOICE_INPUT=true
```

**Note**: Use `.env.example` as a template. Never commit `.env` to version control!

### 6. Configure API Keys

#### Android (Optional - for additional security)
Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data
    android:name="com.google.android.gms.vision.API_KEY"
    android:value="YOUR_API_KEY"/>
```

#### iOS (Optional)
Add to `ios/Runner/Info.plist`:
```xml
<key>GOOGLE_CLOUD_VISION_API_KEY</key>
<string>YOUR_API_KEY</string>
```

---

## 🏃 Running the App

### Development Mode

#### Android
```bash
flutter run -d android
```

#### iOS
```bash
flutter run -d ios
```

#### Specific Device
```bash
# List devices
flutter devices

# Run on specific device
flutter run -d <device_id>
```

### Build for Production

#### Android APK
```bash
flutter build apk --release
```

#### Android App Bundle
```bash
flutter build appbundle --release
```

#### iOS
```bash
flutter build ios --release
```

---

## 📁 Project Structure

```
SmartSplit/
├── lib/
│   ├── config/              # App configuration
│   │   ├── app_config.dart
│   │   ├── app_theme.dart
│   │   └── firebase_config.dart
│   ├── models/              # Data models
│   │   ├── receipt.dart
│   │   ├── item.dart
│   │   ├── user.dart
│   │   ├── user_split.dart
│   │   └── transaction.dart
│   ├── services/            # Business logic services
│   │   ├── api/
│   │   │   ├── ocr_service.dart
│   │   │   ├── translation_service.dart
│   │   │   └── currency_service.dart
│   │   ├── firebase/
│   │   │   ├── auth_service.dart
│   │   │   ├── firestore_service.dart
│   │   │   └── storage_service.dart
│   │   └── ocr/
│   │       └── barcode_service.dart
│   ├── screens/             # UI screens
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   └── signup_screen.dart
│   │   ├── home/
│   │   │   └── home_screen.dart
│   │   ├── receipt/
│   │   │   ├── scanner_screen.dart
│   │   │   ├── receipt_detail_screen.dart
│   │   │   └── bill_split_screen.dart
│   │   ├── analytics/
│   │   │   └── analytics_screen.dart
│   │   └── settings/
│   │       └── settings_screen.dart
│   ├── widgets/             # Reusable widgets
│   ├── utils/               # Utility functions
│   │   ├── receipt_parser.dart
│   │   └── bill_splitter.dart
│   └── main.dart            # App entry point
├── android/                 # Android-specific files
├── ios/                     # iOS-specific files
├── assets/                  # Images, fonts, etc.
├── test/                    # Unit tests
├── .env.example             # Environment variables template
├── pubspec.yaml             # Dependencies
└── README.md                # This file
```

---

## 🗃️ Firestore Database Schema

### Collections

#### **users**
```javascript
{
  id: string,
  email: string,
  displayName: string,
  photoUrl: string?,
  phoneNumber: string?,
  preferredCurrency: string,  // Default: "USD"
  preferredLanguage: string,  // Default: "en"
  darkModeEnabled: boolean,
  friendIds: string[],
  createdAt: timestamp,
  lastLoginAt: timestamp,
  settings: map?
}
```

#### **receipts**
```javascript
{
  id: string,
  userId: string,
  merchantName: string,
  date: timestamp,
  totalAmount: number,
  currency: string,
  items: [
    {
      id: string,
      name: string,
      price: number,
      quantity: number,
      category: string?,
      barcode: string?,
      assignedTo: string[],
      splitPercentages: map?
    }
  ],
  imageUrl: string?,
  originalText: string?,
  translatedText: string?,
  taxBreakdown: map?,
  tipAmount: number?,
  paymentMethod: string?,
  category: string?,
  isShared: boolean,
  sharedWithUsers: string[]?,
  createdAt: timestamp,
  updatedAt: timestamp,
  notes: string?,
  barcode: string?
}
```

#### **transactions**
```javascript
{
  id: string,
  userId: string,
  receiptId: string,
  merchantName: string,
  category: string,
  amount: number,
  currency: string,
  date: timestamp,
  paymentMethod: string,
  metadata: map?
}
```

---

## 🔐 API Keys & Security

### Required API Keys

1. **Firebase** (Free tier available)
   - Get from: https://console.firebase.google.com/

2. **Google Cloud Vision API** (Free tier: 1000 requests/month)
   - Get from: https://console.cloud.google.com/

3. **Google Translate API** (Paid, ~$20 per million characters)
   - Get from: https://console.cloud.google.com/

4. **ExchangeRate.host** (Free tier available)
   - Get from: https://exchangerate.host/

### Security Best Practices

- Never commit API keys to version control
- Use environment variables for sensitive data
- Enable API key restrictions in Google Cloud Console
- Implement Firebase Security Rules
- Use HTTPS for all API calls

---

## 🧪 Testing

### Run Tests
```bash
flutter test
```

### Run Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

---

## 📱 Features Roadmap

### Implemented ✅
- Receipt scanning with OCR
- Multi-language support
- Bill splitting (equal, by item, custom)
- Firebase authentication
- Cloud storage
- Analytics dashboard
- Dark mode
- Multi-currency support

### Coming Soon 🚧
- Voice input for item names
- AI-powered category suggestions
- Expense reports export
- Payment integration (Venmo, PayPal)
- Group chat for shared bills
- Recurring expenses tracking
- Budget planning tools
- Receipt search and filters
- Offline mode improvements

---

## 🐛 Troubleshooting

### Common Issues

#### 1. Build Errors
```bash
# Clean build
flutter clean
flutter pub get
flutter run
```

#### 2. Firebase Connection Issues
- Verify `google-services.json` (Android) is in `android/app/`
- Verify `GoogleService-Info.plist` (iOS) is in `ios/Runner/`
- Check Firebase project configuration

#### 3. OCR Not Working
- Verify Google Cloud Vision API is enabled
- Check API key is correct in `.env`
- Ensure billing is enabled in Google Cloud Console

#### 4. Camera Permission Denied
- Check `AndroidManifest.xml` permissions
- Check `Info.plist` camera usage description
- Manually enable permissions in device settings

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👥 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📧 Support

For support, email support@smartsplit.app or open an issue in the GitHub repository.

---

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend services
- Google Cloud for ML/AI APIs
- ExchangeRate.host for currency data
- Material Design team for design guidelines
- All open-source contributors

---

## 📸 Screenshots

[Add your app screenshots here]

---

**Built with ❤️ using Flutter**
