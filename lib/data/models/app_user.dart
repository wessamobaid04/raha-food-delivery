import 'package:flutter/widgets.dart';

@immutable
class AppUser {
  const AppUser({required this.name, required this.email, this.phone});

  factory AppUser.fromJson(Map<String, Object?> json) => AppUser(
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String?,
  );

  final String name;
  final String email;
  final String? phone;

  List<String> get _nameParts =>
      name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();

  String get firstName {
    final parts = _nameParts;
    return parts.isEmpty ? email.split('@').first : parts.first;
  }

  /// Up to two initials. A zero-width non-joiner keeps two Arabic letters
  /// from fusing into a ligature.
  String get initials {
    final parts = _nameParts;
    if (parts.isEmpty) return email.isEmpty ? '?' : email.characters.first;
    final first = parts.first.characters.first;
    if (parts.length == 1) return first.toUpperCase();
    return '$first‌${parts[1].characters.first}'.toUpperCase();
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'email': email,
    if (phone != null) 'phone': phone,
  };
}
