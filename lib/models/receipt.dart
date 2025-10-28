import 'package:cloud_firestore/cloud_firestore.dart';
import 'item.dart';

/// Receipt model representing a scanned receipt document
class Receipt {
  final String id;
  final String userId;
  final String merchantName;
  final DateTime date;
  final double totalAmount;
  final String currency;
  final List<Item> items;
  final String? imageUrl;
  final String? originalText;
  final String? translatedText;
  final Map<String, double>? taxBreakdown;
  final double? tipAmount;
  final String? paymentMethod;
  final String? category;
  final bool isShared;
  final List<String>? sharedWithUsers;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? notes;
  final String? barcode;

  Receipt({
    required this.id,
    required this.userId,
    required this.merchantName,
    required this.date,
    required this.totalAmount,
    required this.currency,
    required this.items,
    this.imageUrl,
    this.originalText,
    this.translatedText,
    this.taxBreakdown,
    this.tipAmount,
    this.paymentMethod,
    this.category,
    this.isShared = false,
    this.sharedWithUsers,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
    this.barcode,
  });

  /// Convert Receipt to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'merchantName': merchantName,
      'date': Timestamp.fromDate(date),
      'totalAmount': totalAmount,
      'currency': currency,
      'items': items.map((item) => item.toMap()).toList(),
      'imageUrl': imageUrl,
      'originalText': originalText,
      'translatedText': translatedText,
      'taxBreakdown': taxBreakdown,
      'tipAmount': tipAmount,
      'paymentMethod': paymentMethod,
      'category': category,
      'isShared': isShared,
      'sharedWithUsers': sharedWithUsers,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'notes': notes,
      'barcode': barcode,
    };
  }

  /// Create Receipt from Firestore document
  factory Receipt.fromMap(Map<String, dynamic> map) {
    return Receipt(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      merchantName: map['merchantName'] ?? 'Unknown Merchant',
      date: (map['date'] as Timestamp).toDate(),
      totalAmount: (map['totalAmount'] ?? 0.0).toDouble(),
      currency: map['currency'] ?? 'USD',
      items: (map['items'] as List<dynamic>?)
              ?.map((item) => Item.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      imageUrl: map['imageUrl'],
      originalText: map['originalText'],
      translatedText: map['translatedText'],
      taxBreakdown: map['taxBreakdown'] != null
          ? Map<String, double>.from(map['taxBreakdown'])
          : null,
      tipAmount: map['tipAmount']?.toDouble(),
      paymentMethod: map['paymentMethod'],
      category: map['category'],
      isShared: map['isShared'] ?? false,
      sharedWithUsers: map['sharedWithUsers'] != null
          ? List<String>.from(map['sharedWithUsers'])
          : null,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      notes: map['notes'],
      barcode: map['barcode'],
    );
  }

  /// Calculate subtotal (total before tax and tip)
  double get subtotal {
    return items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  /// Calculate total tax amount
  double get totalTax {
    return taxBreakdown?.values.fold(0.0, (sum, tax) => sum + tax) ?? 0.0;
  }

  /// Copy with method for immutability
  Receipt copyWith({
    String? id,
    String? userId,
    String? merchantName,
    DateTime? date,
    double? totalAmount,
    String? currency,
    List<Item>? items,
    String? imageUrl,
    String? originalText,
    String? translatedText,
    Map<String, double>? taxBreakdown,
    double? tipAmount,
    String? paymentMethod,
    String? category,
    bool? isShared,
    List<String>? sharedWithUsers,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
    String? barcode,
  }) {
    return Receipt(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      merchantName: merchantName ?? this.merchantName,
      date: date ?? this.date,
      totalAmount: totalAmount ?? this.totalAmount,
      currency: currency ?? this.currency,
      items: items ?? this.items,
      imageUrl: imageUrl ?? this.imageUrl,
      originalText: originalText ?? this.originalText,
      translatedText: translatedText ?? this.translatedText,
      taxBreakdown: taxBreakdown ?? this.taxBreakdown,
      tipAmount: tipAmount ?? this.tipAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      category: category ?? this.category,
      isShared: isShared ?? this.isShared,
      sharedWithUsers: sharedWithUsers ?? this.sharedWithUsers,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
      barcode: barcode ?? this.barcode,
    );
  }
}
