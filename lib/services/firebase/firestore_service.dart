import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/receipt.dart';
import '../../models/user.dart';
import '../../models/transaction.dart';
import '../../config/firebase_config.dart';

/// Firestore Database Service
/// Handles all database operations with Firestore
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ================= USER OPERATIONS =================

  /// Create a new user document
  Future<void> createUser(AppUser user) async {
    await _firestore
        .collection(FirebaseConfig.usersCollection)
        .doc(user.id)
        .set(user.toMap());
  }

  /// Get user by ID
  Future<AppUser?> getUser(String userId) async {
    final doc = await _firestore
        .collection(FirebaseConfig.usersCollection)
        .doc(userId)
        .get();

    if (!doc.exists) return null;
    return AppUser.fromMap(doc.data()!);
  }

  /// Update user
  Future<void> updateUser(AppUser user) async {
    await _firestore
        .collection(FirebaseConfig.usersCollection)
        .doc(user.id)
        .update(user.toMap());
  }

  /// Update user last login
  Future<void> updateUserLastLogin(String userId) async {
    await _firestore
        .collection(FirebaseConfig.usersCollection)
        .doc(userId)
        .update({
      'lastLoginAt': Timestamp.now(),
    });
  }

  /// Delete user
  Future<void> deleteUser(String userId) async {
    // Delete user's receipts
    final receipts = await _firestore
        .collection(FirebaseConfig.receiptsCollection)
        .where('userId', isEqualTo: userId)
        .get();

    for (var doc in receipts.docs) {
      await doc.reference.delete();
    }

    // Delete user's transactions
    final transactions = await _firestore
        .collection(FirebaseConfig.transactionsCollection)
        .where('userId', isEqualTo: userId)
        .get();

    for (var doc in transactions.docs) {
      await doc.reference.delete();
    }

    // Delete user document
    await _firestore
        .collection(FirebaseConfig.usersCollection)
        .doc(userId)
        .delete();
  }

  /// Search users by email
  Future<List<AppUser>> searchUsersByEmail(String email) async {
    final querySnapshot = await _firestore
        .collection(FirebaseConfig.usersCollection)
        .where('email', isGreaterThanOrEqualTo: email)
        .where('email', isLessThanOrEqualTo: '$email\uf8ff')
        .limit(10)
        .get();

    return querySnapshot.docs
        .map((doc) => AppUser.fromMap(doc.data()))
        .toList();
  }

  // ================= RECEIPT OPERATIONS =================

  /// Create a new receipt
  Future<String> createReceipt(Receipt receipt) async {
    final docRef = await _firestore
        .collection(FirebaseConfig.receiptsCollection)
        .add(receipt.toMap());
    return docRef.id;
  }

  /// Get receipt by ID
  Future<Receipt?> getReceipt(String receiptId) async {
    final doc = await _firestore
        .collection(FirebaseConfig.receiptsCollection)
        .doc(receiptId)
        .get();

    if (!doc.exists) return null;
    return Receipt.fromMap(doc.data()!);
  }

  /// Update receipt
  Future<void> updateReceipt(Receipt receipt) async {
    await _firestore
        .collection(FirebaseConfig.receiptsCollection)
        .doc(receipt.id)
        .update(receipt.toMap());
  }

  /// Delete receipt
  Future<void> deleteReceipt(String receiptId) async {
    await _firestore
        .collection(FirebaseConfig.receiptsCollection)
        .doc(receiptId)
        .delete();
  }

  /// Get receipts for a user
  Stream<List<Receipt>> getUserReceipts(String userId) {
    return _firestore
        .collection(FirebaseConfig.receiptsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Receipt.fromMap(doc.data()))
            .toList());
  }

  /// Get shared receipts for a user
  Stream<List<Receipt>> getSharedReceipts(String userId) {
    return _firestore
        .collection(FirebaseConfig.receiptsCollection)
        .where('sharedWithUsers', arrayContains: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Receipt.fromMap(doc.data()))
            .toList());
  }

  /// Get receipts by date range
  Future<List<Receipt>> getReceiptsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final querySnapshot = await _firestore
        .collection(FirebaseConfig.receiptsCollection)
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('date', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => Receipt.fromMap(doc.data()))
        .toList();
  }

  /// Get receipts by merchant
  Future<List<Receipt>> getReceiptsByMerchant(
    String userId,
    String merchantName,
  ) async {
    final querySnapshot = await _firestore
        .collection(FirebaseConfig.receiptsCollection)
        .where('userId', isEqualTo: userId)
        .where('merchantName', isEqualTo: merchantName)
        .orderBy('date', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => Receipt.fromMap(doc.data()))
        .toList();
  }

  // ================= TRANSACTION OPERATIONS =================

  /// Create a new transaction
  Future<String> createTransaction(Transaction transaction) async {
    final docRef = await _firestore
        .collection(FirebaseConfig.transactionsCollection)
        .add(transaction.toMap());
    return docRef.id;
  }

  /// Get transactions for a user
  Stream<List<Transaction>> getUserTransactions(String userId) {
    return _firestore
        .collection(FirebaseConfig.transactionsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Transaction.fromMap(doc.data()))
            .toList());
  }

  /// Get transactions by date range
  Future<List<Transaction>> getTransactionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final querySnapshot = await _firestore
        .collection(FirebaseConfig.transactionsCollection)
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('date', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => Transaction.fromMap(doc.data()))
        .toList();
  }

  /// Get transactions by category
  Future<List<Transaction>> getTransactionsByCategory(
    String userId,
    String category,
  ) async {
    final querySnapshot = await _firestore
        .collection(FirebaseConfig.transactionsCollection)
        .where('userId', isEqualTo: userId)
        .where('category', isEqualTo: category)
        .orderBy('date', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => Transaction.fromMap(doc.data()))
        .toList();
  }

  /// Get total spending by category (for analytics)
  Future<Map<String, double>> getSpendingByCategory(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final transactions = await getTransactionsByDateRange(
      userId,
      startDate,
      endDate,
    );

    final Map<String, double> spendingByCategory = {};
    for (var transaction in transactions) {
      spendingByCategory[transaction.category] =
          (spendingByCategory[transaction.category] ?? 0) + transaction.amount;
    }

    return spendingByCategory;
  }

  /// Get total spending by month (for analytics)
  Future<Map<String, double>> getSpendingByMonth(
    String userId,
    int year,
  ) async {
    final startDate = DateTime(year, 1, 1);
    final endDate = DateTime(year, 12, 31, 23, 59, 59);

    final transactions = await getTransactionsByDateRange(
      userId,
      startDate,
      endDate,
    );

    final Map<String, double> spendingByMonth = {};
    for (var transaction in transactions) {
      final monthKey = '${transaction.date.year}-${transaction.date.month.toString().padLeft(2, '0')}';
      spendingByMonth[monthKey] =
          (spendingByMonth[monthKey] ?? 0) + transaction.amount;
    }

    return spendingByMonth;
  }

  // ================= SHARED BILLS OPERATIONS =================

  /// Share receipt with users
  Future<void> shareReceiptWithUsers(
    String receiptId,
    List<String> userIds,
  ) async {
    await _firestore
        .collection(FirebaseConfig.receiptsCollection)
        .doc(receiptId)
        .update({
      'isShared': true,
      'sharedWithUsers': FieldValue.arrayUnion(userIds),
      'updatedAt': Timestamp.now(),
    });
  }

  /// Remove user from shared receipt
  Future<void> removeUserFromSharedReceipt(
    String receiptId,
    String userId,
  ) async {
    await _firestore
        .collection(FirebaseConfig.receiptsCollection)
        .doc(receiptId)
        .update({
      'sharedWithUsers': FieldValue.arrayRemove([userId]),
      'updatedAt': Timestamp.now(),
    });
  }
}
