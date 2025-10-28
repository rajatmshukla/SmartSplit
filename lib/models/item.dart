/// Item model representing a single line item on a receipt
class Item {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final String? category;
  final String? barcode;
  final String? productDetails;
  final List<String> assignedTo; // List of user IDs
  final Map<String, double>? splitPercentages; // Custom split percentages

  Item({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
    this.category,
    this.barcode,
    this.productDetails,
    this.assignedTo = const [],
    this.splitPercentages,
  });

  /// Calculate total price for this item (price * quantity)
  double get totalPrice => price * quantity;

  /// Calculate amount for a specific user
  double getAmountForUser(String userId) {
    if (splitPercentages != null && splitPercentages!.containsKey(userId)) {
      return totalPrice * (splitPercentages![userId]! / 100);
    } else if (assignedTo.contains(userId)) {
      // Equal split among assigned users
      return totalPrice / assignedTo.length;
    }
    return 0.0;
  }

  /// Check if item is split among multiple users
  bool get isShared => assignedTo.length > 1;

  /// Convert Item to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
      'category': category,
      'barcode': barcode,
      'productDetails': productDetails,
      'assignedTo': assignedTo,
      'splitPercentages': splitPercentages,
    };
  }

  /// Create Item from Map
  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      quantity: map['quantity'] ?? 1,
      category: map['category'],
      barcode: map['barcode'],
      productDetails: map['productDetails'],
      assignedTo: map['assignedTo'] != null
          ? List<String>.from(map['assignedTo'])
          : [],
      splitPercentages: map['splitPercentages'] != null
          ? Map<String, double>.from(map['splitPercentages'])
          : null,
    );
  }

  /// Copy with method for immutability
  Item copyWith({
    String? id,
    String? name,
    double? price,
    int? quantity,
    String? category,
    String? barcode,
    String? productDetails,
    List<String>? assignedTo,
    Map<String, double>? splitPercentages,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
      barcode: barcode ?? this.barcode,
      productDetails: productDetails ?? this.productDetails,
      assignedTo: assignedTo ?? this.assignedTo,
      splitPercentages: splitPercentages ?? this.splitPercentages,
    );
  }
}
