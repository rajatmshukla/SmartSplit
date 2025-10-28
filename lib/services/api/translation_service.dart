import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart';

/// Translation Service using Google Translate API
/// Translates text between languages
class TranslationService {
  final AppConfig _config = AppConfig();

  /// Translate text to target language
  Future<TranslationResult> translateText({
    required String text,
    required String targetLanguage,
    String? sourceLanguage,
  }) async {
    try {
      final requestBody = {
        'q': text,
        'target': targetLanguage,
        if (sourceLanguage != null) 'source': sourceLanguage,
        'format': 'text',
      };

      final response = await http.post(
        Uri.parse(
          '${AppConfig.googleTranslateEndpoint}?key=${_config.googleTranslateApiKey}',
        ),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return _parseTranslationResponse(responseData);
      } else {
        throw Exception('Translation API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to translate text: $e');
    }
  }

  /// Detect language of text
  Future<LanguageDetection> detectLanguage(String text) async {
    try {
      final response = await http.post(
        Uri.parse(
          'https://translation.googleapis.com/language/translate/v2/detect?key=${_config.googleTranslateApiKey}',
        ),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'q': text},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return _parseLanguageDetection(responseData);
      } else {
        throw Exception('Language detection error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to detect language: $e');
    }
  }

  /// Translate receipt text (handles multi-line text)
  Future<String> translateReceiptText({
    required String receiptText,
    required String targetLanguage,
  }) async {
    try {
      // Split text into lines
      final lines = receiptText.split('\n');
      final translatedLines = <String>[];

      // Translate each line (batch processing would be more efficient)
      for (var line in lines) {
        if (line.trim().isEmpty) {
          translatedLines.add('');
          continue;
        }

        final result = await translateText(
          text: line,
          targetLanguage: targetLanguage,
        );
        translatedLines.add(result.translatedText);
      }

      return translatedLines.join('\n');
    } catch (e) {
      throw Exception('Failed to translate receipt text: $e');
    }
  }

  /// Parse translation response
  TranslationResult _parseTranslationResponse(Map<String, dynamic> responseData) {
    final data = responseData['data'];
    final translations = data['translations'] as List;

    if (translations.isEmpty) {
      throw Exception('No translation found');
    }

    final translation = translations[0];
    return TranslationResult(
      translatedText: translation['translatedText'] ?? '',
      detectedSourceLanguage: translation['detectedSourceLanguage'],
    );
  }

  /// Parse language detection response
  LanguageDetection _parseLanguageDetection(Map<String, dynamic> responseData) {
    final data = responseData['data'];
    final detections = data['detections'] as List;

    if (detections.isEmpty || (detections[0] as List).isEmpty) {
      throw Exception('No language detected');
    }

    final detection = (detections[0] as List)[0];
    return LanguageDetection(
      language: detection['language'] ?? '',
      confidence: (detection['confidence'] ?? 0.0).toDouble(),
    );
  }

  /// Get supported languages
  static const Map<String, String> supportedLanguages = {
    'en': 'English',
    'es': 'Spanish',
    'fr': 'French',
    'de': 'German',
    'it': 'Italian',
    'pt': 'Portuguese',
    'ja': 'Japanese',
    'ko': 'Korean',
    'zh': 'Chinese (Simplified)',
    'zh-TW': 'Chinese (Traditional)',
    'ar': 'Arabic',
    'hi': 'Hindi',
    'ru': 'Russian',
  };
}

/// Translation result model
class TranslationResult {
  final String translatedText;
  final String? detectedSourceLanguage;

  TranslationResult({
    required this.translatedText,
    this.detectedSourceLanguage,
  });
}

/// Language detection result
class LanguageDetection {
  final String language;
  final double confidence;

  LanguageDetection({
    required this.language,
    required this.confidence,
  });
}
