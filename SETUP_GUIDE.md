# SmartSplit Setup Guide

This guide will walk you through setting up SmartSplit from scratch.

## Step-by-Step Setup

### 1. Prerequisites Installation

#### Install Flutter
```bash
# macOS (using brew)
brew install flutter

# Or download from https://flutter.dev/docs/get-started/install

# Verify installation
flutter doctor
```

#### Install Dependencies
```bash
cd SmartSplit
flutter pub get
```

### 2. Firebase Project Setup

#### Create Firebase Project
1. Visit https://console.firebase.google.com/
2. Click "Add Project"
3. Enter project name: "SmartSplit"
4. Disable Google Analytics (optional)
5. Click "Create Project"

#### Add Android App
1. Click Android icon in Project Overview
2. Android package name: `com.smartsplit.app`
3. App nickname: "SmartSplit Android"
4. Click "Register app"
5. Download `google-services.json`
6. Move to `android/app/google-services.json`

#### Add iOS App
1. Click iOS icon in Project Overview
2. iOS bundle ID: `com.smartsplit.app`
3. App nickname: "SmartSplit iOS"
4. Click "Register app"
5. Download `GoogleService-Info.plist`
6. Move to `ios/Runner/GoogleService-Info.plist`

#### Enable Firebase Authentication
1. Go to Authentication → Sign-in method
2. Enable "Email/Password"
3. Click "Save"

#### Setup Firestore Database
1. Go to Firestore Database
2. Click "Create database"
3. Select "Start in production mode"
4. Choose location (closest to your users)
5. Click "Enable"

#### Configure Firestore Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    match /receipts/{receiptId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null &&
        (request.resource.data.userId == request.auth.uid ||
         request.auth.uid in request.resource.data.sharedWithUsers);
    }

    match /transactions/{transactionId} {
      allow read, write: if request.auth != null &&
        request.resource.data.userId == request.auth.uid;
    }
  }
}
```

#### Enable Firebase Storage
1. Go to Storage
2. Click "Get Started"
3. Select "Start in production mode"
4. Click "Next" → "Done"

#### Configure Storage Rules
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /receipt_images/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }

    match /user_profiles/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### 3. Google Cloud APIs Setup

#### Enable APIs
1. Visit https://console.cloud.google.com/
2. Select your Firebase project
3. Go to "APIs & Services" → "Library"
4. Search and enable:
   - Cloud Vision API
   - Cloud Translation API

#### Create API Keys
1. Go to "APIs & Services" → "Credentials"
2. Click "Create Credentials" → "API Key"
3. Copy the API key
4. Click "Restrict Key"
5. Under "API restrictions", select:
   - Cloud Vision API
   - Cloud Translation API
6. Click "Save"

#### Enable Billing (Required for APIs)
1. Go to "Billing"
2. Link a billing account
3. Note: Free tier includes:
   - Vision API: 1,000 units/month free
   - Translation API: 500,000 characters/month free

### 4. ExchangeRate API Setup

1. Visit https://exchangerate.host/
2. Sign up for free account (optional)
3. Get your API key (if using premium features)
4. Free tier: Unlimited requests

### 5. Environment Configuration

Create `.env` file in project root:

```env
# Copy from .env.example and fill in your values
FIREBASE_API_KEY=AIzaSyC...
FIREBASE_APP_ID=1:123456789:android:abc...
FIREBASE_MESSAGING_SENDER_ID=123456789
FIREBASE_PROJECT_ID=smartsplit-xxxxx
FIREBASE_STORAGE_BUCKET=smartsplit-xxxxx.appspot.com

GOOGLE_CLOUD_VISION_API_KEY=AIzaSyD...
GOOGLE_TRANSLATE_API_KEY=AIzaSyD...
GOOGLE_CLOUD_PROJECT_ID=smartsplit-xxxxx

EXCHANGE_RATE_API_KEY=your_key_here
EXCHANGE_RATE_BASE_URL=https://api.exchangerate.host

APP_NAME=SmartSplit
DEFAULT_CURRENCY=USD
DEFAULT_LANGUAGE=en

ENABLE_ANALYTICS=true
ENABLE_CRASH_REPORTING=true
ENABLE_VOICE_INPUT=true
```

### 6. Platform-Specific Configuration

#### Android Configuration

Add to `android/build.gradle`:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```

#### iOS Configuration

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner → Signing & Capabilities
3. Select your development team
4. Update Bundle Identifier: `com.smartsplit.app`

### 7. Run the App

#### Android
```bash
flutter run -d android
```

#### iOS
```bash
cd ios
pod install
cd ..
flutter run -d ios
```

### 8. Testing

#### Test Authentication
1. Launch app
2. Click "Sign Up"
3. Create account
4. Verify Firebase Console → Authentication shows new user

#### Test Receipt Scanning
1. Click "Scan Receipt" button
2. Take photo or select from gallery
3. Verify OCR extraction works
4. Check Firestore Console for new receipt document

#### Test Analytics
1. Navigate to Analytics tab
2. Verify charts display (with sample data)

### 9. Troubleshooting

#### Issue: "FirebaseOptions cannot be null"
**Solution**: Ensure `google-services.json` and `GoogleService-Info.plist` are in correct locations

#### Issue: "API key not valid"
**Solution**:
- Verify API key in `.env` file
- Check API restrictions in Google Cloud Console
- Ensure billing is enabled

#### Issue: "Permission denied" on camera
**Solution**:
- Check `AndroidManifest.xml` has camera permission
- Check `Info.plist` has camera usage description
- Grant permissions manually in device settings

#### Issue: OCR not working
**Solution**:
- Verify Cloud Vision API is enabled
- Check API key is correct
- Ensure good lighting when taking photo
- Try with high-contrast receipt

### 10. Production Deployment

#### Android Release Build
```bash
# Generate keystore
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# Create key.properties file
# Add to android/key.properties:
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=<path-to-keystore>

# Build release
flutter build appbundle --release
```

#### iOS Release Build
```bash
# Update version
# Edit ios/Runner/Info.plist

# Build
flutter build ios --release

# Open in Xcode for archiving
open ios/Runner.xcworkspace
```

---

## Quick Start Commands

```bash
# Clone repository
git clone https://github.com/yourusername/SmartSplit.git
cd SmartSplit

# Install dependencies
flutter pub get

# Setup environment
cp .env.example .env
# Edit .env with your API keys

# Run app
flutter run
```

---

## Support

Need help?
- Check the main [README.md](README.md)
- Open an issue on GitHub
- Email: support@smartsplit.app

---

**Happy coding! 🚀**
