import '../../core/constants/app_constants.dart';

/// Active authentication tab mode on the Revora auth screen.
enum AuthMode { login, register }

/// Authenticated user session summary passed into the main app shell.
class AuthUser {
  const AuthUser({
    this.id,
    required this.name,
    required this.email,
    this.username,
    this.city = AppConstants.defaultCity,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.sellingCount = 0,
    this.avatarAsset,
    this.accessToken,
  });

  factory AuthUser.fromJson(
    Map<String, dynamic> json, {
    String? accessToken,
    int sellingCount = 0,
  }) {
    return AuthUser(
      id: (json['id'] as num?)?.toInt(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      username: json['username']?.toString(),
      city: (json['city'] ?? AppConstants.defaultCity).toString(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      sellingCount: sellingCount,
      accessToken: accessToken,
    );
  }

  final int? id;
  final String name;
  final String email;
  final String? username;
  final String city;
  final double rating;
  final int reviewCount;
  final int sellingCount;
  final String? avatarAsset;
  final String? accessToken;

  /// Returns the explicit handle or derives one from the email local-part.
  String get resolvedUsername {
    final custom = username?.trim() ?? '';
    if (custom.isNotEmpty) {
      return custom.startsWith('@') ? custom.substring(1) : custom;
    }
    final localPart = email.split('@').first.trim().toLowerCase();
    final sanitized = localPart.replaceAll(RegExp(r'[^a-z0-9._]'), '');
    return sanitized.isNotEmpty ? sanitized : 'pengguna';
  }

  /// Up to two uppercase initials derived from [name] for avatar fallback.
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return 'R';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  AuthUser copyWith({
    int? id,
    String? name,
    String? email,
    String? username,
    String? city,
    double? rating,
    int? reviewCount,
    int? sellingCount,
    String? avatarAsset,
    String? accessToken,
  }) {
    return AuthUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      username: username ?? this.username,
      city: city ?? this.city,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      sellingCount: sellingCount ?? this.sellingCount,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      accessToken: accessToken ?? this.accessToken,
    );
  }
}
