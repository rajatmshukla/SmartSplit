import '../models/receipt.dart';
import '../models/item.dart';
import '../models/user_split.dart';

/// Bill Splitting Calculation Engine
/// Handles different split strategies: equal, custom, shared
class BillSplitter {
  /// Split bill equally among all users
  static List<UserSplit> splitEqually({
    required Receipt receipt,
    required Map<String, String> userMap, // userId -> userName
    double? tipAmount,
  }) {
    if (userMap.isEmpty) return [];

    final numberOfPeople = userMap.length;
    final subtotalPerPerson = receipt.subtotal / numberOfPeople;
    final taxPerPerson = receipt.totalTax / numberOfPeople;
    final tipPerPerson = (tipAmount ?? 0) / numberOfPeople;
    final totalPerPerson = subtotalPerPerson + taxPerPerson + tipPerPerson;

    return userMap.entries.map((entry) {
      return UserSplit(
        userId: entry.key,
        userName: entry.value,
        subtotal: subtotalPerPerson,
        tax: taxPerPerson,
        tip: tipPerPerson,
        total: totalPerPerson,
        itemIds: receipt.items.map((item) => item.id).toList(),
      );
    }).toList();
  }

  /// Split bill based on item assignments
  static List<UserSplit> splitByItemAssignment({
    required Receipt receipt,
    required Map<String, String> userMap, // userId -> userName
    double? tipAmount,
  }) {
    if (userMap.isEmpty) return [];

    final userSplits = <String, UserSplit>{};

    // Initialize user splits
    for (var entry in userMap.entries) {
      userSplits[entry.key] = UserSplit(
        userId: entry.key,
        userName: entry.value,
        subtotal: 0.0,
        tax: 0.0,
        tip: 0.0,
        total: 0.0,
        itemIds: [],
      );
    }

    // Calculate subtotal for each user based on assigned items
    for (var item in receipt.items) {
      if (item.assignedTo.isEmpty) continue;

      for (var userId in item.assignedTo) {
        if (!userSplits.containsKey(userId)) continue;

        final itemAmount = item.getAmountForUser(userId);
        final currentSplit = userSplits[userId]!;

        userSplits[userId] = currentSplit.copyWith(
          subtotal: currentSplit.subtotal + itemAmount,
          itemIds: [...currentSplit.itemIds, item.id],
        );
      }
    }

    // Calculate tax and tip proportionally for each user
    final totalSubtotal = receipt.subtotal;
    final totalTax = receipt.totalTax;
    final totalTip = tipAmount ?? 0.0;

    for (var userId in userSplits.keys) {
      final currentSplit = userSplits[userId]!;
      final proportion = totalSubtotal > 0 ? currentSplit.subtotal / totalSubtotal : 0;

      final userTax = totalTax * proportion;
      final userTip = totalTip * proportion;
      final userTotal = currentSplit.subtotal + userTax + userTip;

      userSplits[userId] = currentSplit.copyWith(
        tax: userTax,
        tip: userTip,
        total: userTotal,
      );
    }

    return userSplits.values.toList();
  }

  /// Split bill with custom percentages
  static List<UserSplit> splitByPercentage({
    required Receipt receipt,
    required Map<String, String> userMap, // userId -> userName
    required Map<String, double> percentages, // userId -> percentage (0-100)
    double? tipAmount,
  }) {
    if (userMap.isEmpty) return [];

    // Validate percentages sum to 100
    final totalPercentage = percentages.values.fold(0.0, (sum, pct) => sum + pct);
    if ((totalPercentage - 100.0).abs() > 0.01) {
      throw ArgumentError('Percentages must sum to 100');
    }

    final subtotal = receipt.subtotal;
    final totalTax = receipt.totalTax;
    final totalTip = tipAmount ?? 0.0;
    final total = subtotal + totalTax + totalTip;

    return userMap.entries.map((entry) {
      final userId = entry.key;
      final userName = entry.value;
      final percentage = percentages[userId] ?? 0.0;
      final factor = percentage / 100.0;

      return UserSplit(
        userId: userId,
        userName: userName,
        subtotal: subtotal * factor,
        tax: totalTax * factor,
        tip: totalTip * factor,
        total: total * factor,
        itemIds: receipt.items.map((item) => item.id).toList(),
      );
    }).toList();
  }

  /// Split bill with shared items (hybrid approach)
  static List<UserSplit> splitWithSharedItems({
    required Receipt receipt,
    required Map<String, String> userMap,
    double? tipAmount,
  }) {
    // This uses the item assignment method which already handles shared items
    return splitByItemAssignment(
      receipt: receipt,
      userMap: userMap,
      tipAmount: tipAmount,
    );
  }

  /// Auto-assign unassigned items equally
  static Receipt autoAssignItems({
    required Receipt receipt,
    required List<String> userIds,
  }) {
    if (userIds.isEmpty) return receipt;

    final updatedItems = receipt.items.map((item) {
      if (item.assignedTo.isEmpty) {
        // Assign to all users equally
        return item.copyWith(assignedTo: userIds);
      }
      return item;
    }).toList();

    return receipt.copyWith(items: updatedItems);
  }

  /// Calculate summary statistics for a split
  static SplitSummary calculateSummary({
    required Receipt receipt,
    required List<UserSplit> splits,
    double? tipAmount,
  }) {
    final totalSubtotal = splits.fold(0.0, (sum, split) => sum + split.subtotal);
    final totalTax = splits.fold(0.0, (sum, split) => sum + split.tax);
    final totalTip = splits.fold(0.0, (sum, split) => sum + split.tip);
    final totalAmount = splits.fold(0.0, (sum, split) => sum + split.total);

    final userCount = splits.length;
    final itemCount = receipt.items.length;
    final averagePerPerson = userCount > 0 ? totalAmount / userCount : 0.0;

    return SplitSummary(
      totalSubtotal: totalSubtotal,
      totalTax: totalTax,
      totalTip: totalTip,
      totalAmount: totalAmount,
      userCount: userCount,
      itemCount: itemCount,
      averagePerPerson: averagePerPerson,
    );
  }

  /// Validate that all items are assigned
  static bool areAllItemsAssigned(Receipt receipt) {
    return receipt.items.every((item) => item.assignedTo.isNotEmpty);
  }

  /// Get list of unassigned items
  static List<Item> getUnassignedItems(Receipt receipt) {
    return receipt.items.where((item) => item.assignedTo.isEmpty).toList();
  }

  /// Calculate what percentage each user is paying
  static Map<String, double> calculateUserPercentages(List<UserSplit> splits) {
    final total = splits.fold(0.0, (sum, split) => sum + split.total);
    if (total == 0) return {};

    return Map.fromEntries(
      splits.map((split) => MapEntry(
            split.userId,
            (split.total / total) * 100,
          )),
    );
  }
}

/// Split summary statistics
class SplitSummary {
  final double totalSubtotal;
  final double totalTax;
  final double totalTip;
  final double totalAmount;
  final int userCount;
  final int itemCount;
  final double averagePerPerson;

  SplitSummary({
    required this.totalSubtotal,
    required this.totalTax,
    required this.totalTip,
    required this.totalAmount,
    required this.userCount,
    required this.itemCount,
    required this.averagePerPerson,
  });
}
