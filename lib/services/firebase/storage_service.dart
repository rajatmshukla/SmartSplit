import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../../config/firebase_config.dart';

/// Firebase Storage Service
/// Handles file uploads and downloads from Firebase Storage
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload receipt image
  /// Returns the download URL of the uploaded image
  Future<String> uploadReceiptImage(
    File imageFile,
    String userId,
    String receiptId,
  ) async {
    try {
      final fileName = '${receiptId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage
          .ref()
          .child(FirebaseConfig.receiptImagesPath)
          .child(userId)
          .child(fileName);

      // Upload file
      final uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {
            'userId': userId,
            'receiptId': receiptId,
            'uploadedAt': DateTime.now().toIso8601String(),
          },
        ),
      );

      // Wait for upload to complete
      final snapshot = await uploadTask;

      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload receipt image: $e');
    }
  }

  /// Upload user profile picture
  Future<String> uploadProfilePicture(
    File imageFile,
    String userId,
  ) async {
    try {
      final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage
          .ref()
          .child(FirebaseConfig.userProfilesPath)
          .child(userId)
          .child(fileName);

      final uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {
            'userId': userId,
            'uploadedAt': DateTime.now().toIso8601String(),
          },
        ),
      );

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload profile picture: $e');
    }
  }

  /// Delete receipt image
  Future<void> deleteReceiptImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete receipt image: $e');
    }
  }

  /// Delete all receipt images for a user
  Future<void> deleteUserReceiptImages(String userId) async {
    try {
      final ref = _storage
          .ref()
          .child(FirebaseConfig.receiptImagesPath)
          .child(userId);

      final listResult = await ref.listAll();
      for (var item in listResult.items) {
        await item.delete();
      }
    } catch (e) {
      throw Exception('Failed to delete user receipt images: $e');
    }
  }

  /// Get receipt image metadata
  Future<FullMetadata> getImageMetadata(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      return await ref.getMetadata();
    } catch (e) {
      throw Exception('Failed to get image metadata: $e');
    }
  }

  /// Get download URL for a storage path
  Future<String> getDownloadUrl(String storagePath) async {
    try {
      final ref = _storage.ref(storagePath);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to get download URL: $e');
    }
  }
}
