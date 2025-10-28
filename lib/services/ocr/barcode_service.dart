import 'dart:io';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';

/// Barcode and QR Code Scanning Service using ML Kit
class BarcodeService {
  late final BarcodeScanner _barcodeScanner;

  BarcodeService() {
    _barcodeScanner = BarcodeScanner();
  }

  /// Scan barcode from image file
  Future<List<BarcodeResult>> scanBarcodeFromImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final barcodes = await _barcodeScanner.processImage(inputImage);

      return barcodes.map((barcode) => BarcodeResult.fromMLKitBarcode(barcode)).toList();
    } catch (e) {
      throw Exception('Failed to scan barcode: $e');
    }
  }

  /// Scan barcode from camera image (used in real-time scanning)
  Future<List<BarcodeResult>> scanBarcodeFromCameraImage(InputImage inputImage) async {
    try {
      final barcodes = await _barcodeScanner.processImage(inputImage);
      return barcodes.map((barcode) => BarcodeResult.fromMLKitBarcode(barcode)).toList();
    } catch (e) {
      throw Exception('Failed to scan barcode from camera: $e');
    }
  }

  /// Look up product information by barcode
  /// This is a placeholder - you would integrate with a product API like UPC Database
  Future<ProductInfo?> lookupProductByBarcode(String barcode) async {
    try {
      // TODO: Integrate with product lookup API
      // Examples: Open Food Facts API, UPC Database, Barcode Lookup
      // For now, return null
      return null;
    } catch (e) {
      throw Exception('Failed to lookup product: $e');
    }
  }

  /// Dispose of resources
  void dispose() {
    _barcodeScanner.close();
  }
}

/// Barcode result model
class BarcodeResult {
  final String? rawValue;
  final BarcodeType type;
  final String? displayValue;

  BarcodeResult({
    this.rawValue,
    required this.type,
    this.displayValue,
  });

  factory BarcodeResult.fromMLKitBarcode(Barcode barcode) {
    return BarcodeResult(
      rawValue: barcode.rawValue,
      type: _convertBarcodeType(barcode.type),
      displayValue: barcode.displayValue,
    );
  }

  static BarcodeType _convertBarcodeType(BarcodeType type) {
    return type;
  }
}

/// Product information model
class ProductInfo {
  final String barcode;
  final String name;
  final String? brand;
  final String? category;
  final double? price;
  final String? imageUrl;
  final Map<String, dynamic>? additionalInfo;

  ProductInfo({
    required this.barcode,
    required this.name,
    this.brand,
    this.category,
    this.price,
    this.imageUrl,
    this.additionalInfo,
  });
}
