import 'package:cloud_firestore/cloud_firestore.dart';

/// User model representing an app user
class AppUser {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String? phoneNumber;
  final String preferredCurrency;
  final String preferredLanguage;
  final bool darkModeEnabled;
  final List<String> friendIds;
  final DateTime createdAt;
  final DateTime lastLoginAt;
  final Map<String, dynamic>? settings;

  AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.phoneNumber,
    this.preferredCurrency = 'USD',
    this.preferredLanguage = 'en',
    this.darkModeEnabled = false,
    this.friendIds = const [],
    required this.createdAt,
    required this.lastLoginAt,
    this.settings,
  });

  /// Convert User to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'phoneNumber': phoneNumber,
      'preferredCurrency': preferredCurrency,
      'preferredLanguage': preferredLanguage,
      'darkModeEnabled': darkModeEnabled,
      'friendIds': friendIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': Timestamp.fromDate(lastLoginAt),
      'settings': settings,
    };
  }

  /// Create User from Map
  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      photoUrl: map['photoUrl'],
      phoneNumber: map['phoneNumber'],
      preferredCurrency: map['preferredCurrency'] ?? 'USD',
      preferredLanguage: map['preferredLanguage'] ?? 'en',
      darkModeEnabled: map['darkModeEnabled'] ?? false,
      friendIds: map['friendIds'] != null
          ? List<String>.from(map['friendIds'])
          : [],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      lastLoginAt: (map['lastLoginAt'] as Timestamp).toDate(),
      settings: map['settings'],
    );
  }

  /// Copy with method for immutability
  AppUser copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    String? phoneNumber,
    String? preferredCurrency,
    String? preferredLanguage,
    bool? darkModeEnabled,
    List<String>? friendIds,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    Map<String, dynamic>? settings,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      preferredCurrency: preferredCurrency ?? this.preferredCurrency,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      darkModeEnabled: darkModeEnabled ?? this.darkModeEnabled,
      friendIds: friendIds ?? this.friendIds,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      settings: settings ?? this.settings,
    );
  }
}
