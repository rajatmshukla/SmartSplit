import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart';

/// OCR Service using Google Cloud Vision API
/// Extracts text from receipt images
class OCRService {
  final AppConfig _config = AppConfig();

  /// Extract text from image file using Google Cloud Vision API
  Future<OCRResult> extractTextFromImage(File imageFile) async {
    try {
      // Read image file as bytes
      final imageBytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      // Prepare request body
      final requestBody = {
        'requests': [
          {
            'image': {'content': base64Image},
            'features': [
              {'type': 'TEXT_DETECTION'},
              {'type': 'DOCUMENT_TEXT_DETECTION'},
            ],
          }
        ]
      };

      // Make API request
      final response = await http.post(
        Uri.parse(
          '${AppConfig.googleCloudVisionEndpoint}?key=${_config.googleCloudVisionApiKey}',
        ),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return _parseOCRResponse(responseData);
      } else {
        throw Exception('OCR API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to extract text from image: $e');
    }
  }

  /// Parse OCR API response
  OCRResult _parseOCRResponse(Map<String, dynamic> responseData) {
    final responses = responseData['responses'] as List;
    if (responses.isEmpty) {
      return OCRResult(
        fullText: '',
        lines: [],
        confidence: 0.0,
      );
    }

    final response = responses[0];
    final textAnnotations = response['textAnnotations'] as List?;

    if (textAnnotations == null || textAnnotations.isEmpty) {
      return OCRResult(
        fullText: '',
        lines: [],
        confidence: 0.0,
      );
    }

    // First annotation contains the full text
    final fullText = textAnnotations[0]['description'] ?? '';

    // Extract individual lines
    final lines = <String>[];
    for (int i = 1; i < textAnnotations.length; i++) {
      final text = textAnnotations[i]['description'] ?? '';
      if (text.isNotEmpty) {
        lines.add(text);
      }
    }

    // Calculate average confidence
    double totalConfidence = 0.0;
    int count = 0;
    for (var annotation in textAnnotations) {
      if (annotation['confidence'] != null) {
        totalConfidence += annotation['confidence'];
        count++;
      }
    }
    final averageConfidence = count > 0 ? totalConfidence / count : 0.0;

    return OCRResult(
      fullText: fullText,
      lines: lines,
      confidence: averageConfidence,
    );
  }

  /// Extract text using ML Kit (offline, faster but less accurate)
  /// This is a placeholder - actual implementation would use google_mlkit_text_recognition
  Future<OCRResult> extractTextWithMLKit(File imageFile) async {
    // TODO: Implement ML Kit text recognition
    // This would use the google_mlkit_text_recognition package
    // for offline text recognition
    throw UnimplementedError('ML Kit OCR not yet implemented');
  }
}

/// OCR Result model
class OCRResult {
  final String fullText;
  final List<String> lines;
  final double confidence;

  OCRResult({
    required this.fullText,
    required this.lines,
    required this.confidence,
  });

  /// Check if OCR was successful
  bool get isSuccessful => fullText.isNotEmpty && confidence > 0.5;

  /// Get text as a list of non-empty lines
  List<String> get nonEmptyLines {
    return lines.where((line) => line.trim().isNotEmpty).toList();
  }
}
