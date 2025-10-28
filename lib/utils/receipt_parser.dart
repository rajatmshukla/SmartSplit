import '../models/receipt.dart';
import '../models/item.dart';
import 'package:uuid/uuid.dart';

/// Receipt Parser Utility
/// Extracts structured data from OCR text
class ReceiptParser {
  static const _uuid = Uuid();

  /// Parse receipt text and extract structured data
  static Receipt parseReceiptText(String text, String userId) {
    final lines = text.split('\n').map((line) => line.trim()).where((line) => line.isNotEmpty).toList();

    // Extract merchant name (usually first line or line with most uppercase letters)
    final merchantName = _extractMerchantName(lines);

    // Extract date
    final date = _extractDate(lines) ?? DateTime.now();

    // Extract items with prices
    final items = _extractItems(lines);

    // Extract total amount
    final totalAmount = _extractTotalAmount(lines);

    // Extract tax information
    final taxBreakdown = _extractTaxBreakdown(lines);

    // Detect currency
    final currency = _detectCurrency(text);

    return Receipt(
      id: _uuid.v4(),
      userId: userId,
      merchantName: merchantName,
      date: date,
      totalAmount: totalAmount,
      currency: currency,
      items: items,
      originalText: text,
      taxBreakdown: taxBreakdown,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// Extract merchant name from receipt lines
  static String _extractMerchantName(List<String> lines) {
    if (lines.isEmpty) return 'Unknown Merchant';

    // Look for lines with high uppercase ratio (typically business names)
    for (var line in lines.take(5)) {
      final uppercaseCount = line.split('').where((c) => c.toUpperCase() == c && c.toLowerCase() != c).length;
      if (uppercaseCount / line.length > 0.5 && line.length > 3) {
        return line;
      }
    }

    return lines.first;
  }

  /// Extract date from receipt text
  static DateTime? _extractDate(List<String> lines) {
    final datePatterns = [
      RegExp(r'(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})'), // MM/DD/YYYY or DD/MM/YYYY
      RegExp(r'(\d{4})[/-](\d{1,2})[/-](\d{1,2})'), // YYYY/MM/DD
      RegExp(r'(\d{1,2})\s+(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)\s+(\d{2,4})', caseSensitive: false),
    ];

    for (var line in lines) {
      for (var pattern in datePatterns) {
        final match = pattern.firstMatch(line);
        if (match != null) {
          try {
            return _parseDateFromMatch(match);
          } catch (e) {
            continue;
          }
        }
      }
    }

    return null;
  }

  /// Parse date from regex match
  static DateTime _parseDateFromMatch(RegExpMatch match) {
    final groups = match.groups([1, 2, 3]);
    if (groups.length == 3) {
      final year = int.parse(groups[2]!);
      final month = int.parse(groups[0]!);
      final day = int.parse(groups[1]!);

      return DateTime(
        year < 100 ? 2000 + year : year,
        month,
        day,
      );
    }
    throw FormatException('Invalid date format');
  }

  /// Extract items with prices from receipt text
  static List<Item> _extractItems(List<String> lines) {
    final items = <Item>[];
    final pricePattern = RegExp(r'(\d+[.,]\d{2})');

    for (var line in lines) {
      // Skip lines that look like totals or subtotals
      if (_isLikelyTotalLine(line)) continue;

      // Find price in line
      final priceMatch = pricePattern.firstMatch(line);
      if (priceMatch != null) {
        final priceStr = priceMatch.group(1)!.replaceAll(',', '.');
        final price = double.tryParse(priceStr);

        if (price != null && price > 0) {
          // Extract item name (text before the price)
          var itemName = line.substring(0, priceMatch.start).trim();

          // Extract quantity if present
          final quantityMatch = RegExp(r'(\d+)\s*x\s*').firstMatch(itemName);
          int quantity = 1;

          if (quantityMatch != null) {
            quantity = int.parse(quantityMatch.group(1)!);
            itemName = itemName.replaceFirst(quantityMatch.group(0)!, '').trim();
          }

          if (itemName.isNotEmpty) {
            items.add(Item(
              id: _uuid.v4(),
              name: itemName,
              price: price / quantity,
              quantity: quantity,
              category: _categorizeItem(itemName),
            ));
          }
        }
      }
    }

    return items;
  }

  /// Extract total amount from receipt text
  static double _extractTotalAmount(List<String> lines) {
    final totalPattern = RegExp(r'(total|amount|sum)\s*:?\s*(\d+[.,]\d{2})', caseSensitive: false);

    // Look for total from bottom to top (totals are usually at the end)
    for (var line in lines.reversed) {
      final match = totalPattern.firstMatch(line);
      if (match != null) {
        final amountStr = match.group(2)!.replaceAll(',', '.');
        final amount = double.tryParse(amountStr);
        if (amount != null && amount > 0) {
          return amount;
        }
      }
    }

    // If no explicit total found, try to find the largest amount
    double maxAmount = 0.0;
    final pricePattern = RegExp(r'(\d+[.,]\d{2})');

    for (var line in lines) {
      final matches = pricePattern.allMatches(line);
      for (var match in matches) {
        final amountStr = match.group(1)!.replaceAll(',', '.');
        final amount = double.tryParse(amountStr);
        if (amount != null && amount > maxAmount) {
          maxAmount = amount;
        }
      }
    }

    return maxAmount;
  }

  /// Extract tax breakdown from receipt text
  static Map<String, double>? _extractTaxBreakdown(List<String> lines) {
    final taxMap = <String, double>{};
    final taxPattern = RegExp(r'(tax|vat|gst)\s*:?\s*(\d+[.,]\d{2})', caseSensitive: false);

    for (var line in lines) {
      final match = taxPattern.firstMatch(line);
      if (match != null) {
        final taxType = match.group(1)!.toUpperCase();
        final amountStr = match.group(2)!.replaceAll(',', '.');
        final amount = double.tryParse(amountStr);

        if (amount != null && amount > 0) {
          taxMap[taxType] = amount;
        }
      }
    }

    return taxMap.isEmpty ? null : taxMap;
  }

  /// Detect currency from text
  static String _detectCurrency(String text) {
    if (text.contains('\$') || text.contains('USD')) return 'USD';
    if (text.contains('€') || text.contains('EUR')) return 'EUR';
    if (text.contains('£') || text.contains('GBP')) return 'GBP';
    if (text.contains('¥') && text.contains('JPY')) return 'JPY';
    if (text.contains('¥') && text.contains('CNY')) return 'CNY';
    if (text.contains('₹') || text.contains('INR')) return 'INR';
    return 'USD'; // Default
  }

  /// Check if line is likely a total/subtotal line
  static bool _isLikelyTotalLine(String line) {
    final lowerLine = line.toLowerCase();
    return lowerLine.contains('total') ||
        lowerLine.contains('subtotal') ||
        lowerLine.contains('sub-total') ||
        lowerLine.contains('amount due') ||
        lowerLine.contains('balance');
  }

  /// Categorize item based on name
  static String _categorizeItem(String itemName) {
    final lowerName = itemName.toLowerCase();

    // Food categories
    if (_containsAny(lowerName, ['pizza', 'burger', 'sandwich', 'salad', 'pasta', 'rice', 'bread'])) {
      return 'Food';
    }

    // Beverage categories
    if (_containsAny(lowerName, ['coffee', 'tea', 'juice', 'water', 'soda', 'beer', 'wine', 'drink'])) {
      return 'Beverage';
    }

    // Dessert categories
    if (_containsAny(lowerName, ['cake', 'ice cream', 'dessert', 'cookie', 'chocolate'])) {
      return 'Dessert';
    }

    // Household categories
    if (_containsAny(lowerName, ['soap', 'shampoo', 'detergent', 'tissue', 'towel'])) {
      return 'Household';
    }

    return 'Other';
  }

  /// Helper method to check if string contains any of the keywords
  static bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }
}
