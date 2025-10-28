/// UserSplit model representing how much each user owes for a receipt
class UserSplit {
  final String userId;
  final String userName;
  final String? userEmail;
  final String? userPhotoUrl;
  final double subtotal;
  final double tax;
  final double tip;
  final double total;
  final List<String> itemIds; // IDs of items assigned to this user
  final bool isPaid;
  final DateTime? paidAt;
  final String? paymentMethod;

  UserSplit({
    required this.userId,
    required this.userName,
    this.userEmail,
    this.userPhotoUrl,
    required this.subtotal,
    required this.tax,
    required this.tip,
    required this.total,
    required this.itemIds,
    this.isPaid = false,
    this.paidAt,
    this.paymentMethod,
  });

  /// Convert UserSplit to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'userPhotoUrl': userPhotoUrl,
      'subtotal': subtotal,
      'tax': tax,
      'tip': tip,
      'total': total,
      'itemIds': itemIds,
      'isPaid': isPaid,
      'paidAt': paidAt?.toIso8601String(),
      'paymentMethod': paymentMethod,
    };
  }

  /// Create UserSplit from Map
  factory UserSplit.fromMap(Map<String, dynamic> map) {
    return UserSplit(
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userEmail: map['userEmail'],
      userPhotoUrl: map['userPhotoUrl'],
      subtotal: (map['subtotal'] ?? 0.0).toDouble(),
      tax: (map['tax'] ?? 0.0).toDouble(),
      tip: (map['tip'] ?? 0.0).toDouble(),
      total: (map['total'] ?? 0.0).toDouble(),
      itemIds: map['itemIds'] != null
          ? List<String>.from(map['itemIds'])
          : [],
      isPaid: map['isPaid'] ?? false,
      paidAt: map['paidAt'] != null ? DateTime.parse(map['paidAt']) : null,
      paymentMethod: map['paymentMethod'],
    );
  }

  /// Copy with method for immutability
  UserSplit copyWith({
    String? userId,
    String? userName,
    String? userEmail,
    String? userPhotoUrl,
    double? subtotal,
    double? tax,
    double? tip,
    double? total,
    List<String>? itemIds,
    bool? isPaid,
    DateTime? paidAt,
    String? paymentMethod,
  }) {
    return UserSplit(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userPhotoUrl: userPhotoUrl ?? this.userPhotoUrl,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      tip: tip ?? this.tip,
      total: total ?? this.total,
      itemIds: itemIds ?? this.itemIds,
      isPaid: isPaid ?? this.isPaid,
      paidAt: paidAt ?? this.paidAt,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }

  /// Calculate percentage of total bill
  double calculatePercentage(double receiptTotal) {
    if (receiptTotal == 0) return 0.0;
    return (total / receiptTotal) * 100;
  }
}
