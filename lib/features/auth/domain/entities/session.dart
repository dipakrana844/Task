import 'package:equatable/equatable.dart';

class AppSession extends Equatable {
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  const AppSession({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  bool isExpired(DateTime now) => now.isAfter(expiresAt);

  factory AppSession.fromMap(Map<String, dynamic> map) {
    return AppSession(
      accessToken: map['accessToken'] ?? '',
      refreshToken: map['refreshToken'] ?? '',
      expiresAt:
          DateTime.parse(map['expiresAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'expiresAt': expiresAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [accessToken, refreshToken, expiresAt];
}
