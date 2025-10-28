import 'package:cloud_firestore/cloud_firestore.dart';

/// Transaction model for tracking expense analytics
class Transaction {
  final String id;
  final String userId;
  final String receiptId;
  final String merchantName;
  final String category;
  final double amount;
  final String currency;
  final DateTime date;
  final String paymentMethod;
  final Map<String, dynamic>? metadata;

  Transaction({
    required this.id,
    required this.userId,
    required this.receiptId,
    required this.merchantName,
    required this.category,
    required this.amount,
    required this.currency,
    required this.date,
    required this.paymentMethod,
    this.metadata,
  });

  /// Convert Transaction to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'receiptId': receiptId,
      'merchantName': merchantName,
      'category': category,
      'amount': amount,
      'currency': currency,
      'date': Timestamp.fromDate(date),
      'paymentMethod': paymentMethod,
      'metadata': metadata,
    };
  }

  /// Create Transaction from Map
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      receiptId: map['receiptId'] ?? '',
      merchantName: map['merchantName'] ?? '',
      category: map['category'] ?? 'Other',
      amount: (map['amount'] ?? 0.0).toDouble(),
      currency: map['currency'] ?? 'USD',
      date: (map['date'] as Timestamp).toDate(),
      paymentMethod: map['paymentMethod'] ?? 'Unknown',
      metadata: map['metadata'],
    );
  }

  /// Copy with method for immutability
  Transaction copyWith({
    String? id,
    String? userId,
    String? receiptId,
    String? merchantName,
    String? category,
    double? amount,
    String? currency,
    DateTime? date,
    String? paymentMethod,
    Map<String, dynamic>? metadata,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      receiptId: receiptId ?? this.receiptId,
      merchantName: merchantName ?? this.merchantName,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      metadata: metadata ?? this.metadata,
    );
  }
}
