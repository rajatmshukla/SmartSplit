import 'package:flutter_dotenv/flutter_dotenv.dart';

/// App configuration singleton for accessing environment variables
class AppConfig {
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;
  AppConfig._internal();

  /// Initialize configuration by loading .env file
  static Future<void> initialize() async {
    await dotenv.load(fileName: '.env');
  }

  // Firebase Configuration
  String get firebaseApiKey => dotenv.env['FIREBASE_API_KEY'] ?? '';
  String get firebaseAppId => dotenv.env['FIREBASE_APP_ID'] ?? '';
  String get firebaseMessagingSenderId =>
      dotenv.env['FIREBASE_MESSAGING_SENDER_ID'] ?? '';
  String get firebaseProjectId => dotenv.env['FIREBASE_PROJECT_ID'] ?? '';
  String get firebaseStorageBucket =>
      dotenv.env['FIREBASE_STORAGE_BUCKET'] ?? '';

  // Google Cloud APIs
  String get googleCloudVisionApiKey =>
      dotenv.env['GOOGLE_CLOUD_VISION_API_KEY'] ?? '';
  String get googleTranslateApiKey =>
      dotenv.env['GOOGLE_TRANSLATE_API_KEY'] ?? '';
  String get googleCloudProjectId =>
      dotenv.env['GOOGLE_CLOUD_PROJECT_ID'] ?? '';

  // Currency Exchange API
  String get exchangeRateApiKey => dotenv.env['EXCHANGE_RATE_API_KEY'] ?? '';
  String get exchangeRateBaseUrl =>
      dotenv.env['EXCHANGE_RATE_BASE_URL'] ??
      'https://api.exchangerate.host';

  // App Configuration
  String get appName => dotenv.env['APP_NAME'] ?? 'SmartSplit';
  String get defaultCurrency => dotenv.env['DEFAULT_CURRENCY'] ?? 'USD';
  String get defaultLanguage => dotenv.env['DEFAULT_LANGUAGE'] ?? 'en';

  // Feature Flags
  bool get enableAnalytics =>
      dotenv.env['ENABLE_ANALYTICS']?.toLowerCase() == 'true';
  bool get enableCrashReporting =>
      dotenv.env['ENABLE_CRASH_REPORTING']?.toLowerCase() == 'true';
  bool get enableVoiceInput =>
      dotenv.env['ENABLE_VOICE_INPUT']?.toLowerCase() == 'true';

  // API Endpoints
  static const String googleCloudVisionEndpoint =
      'https://vision.googleapis.com/v1/images:annotate';
  static const String googleTranslateEndpoint =
      'https://translation.googleapis.com/language/translate/v2';
}
