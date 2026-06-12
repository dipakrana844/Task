import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  final String id;
  final String email;
  final String? name;
  final String? firstName;
  final String? region;
  final String? photoUrl;
  final String? phone;

  const AppUser({
    required this.id,
    required this.email,
    this.name,
    this.firstName,
    this.region,
    this.photoUrl,
    this.phone,
  });

  factory AppUser.empty() => const AppUser(id: '', email: '');

  bool get isEmpty => id.isEmpty;
  bool get isNotEmpty => id.isNotEmpty;

  @override
  List<Object?> get props =>
      [id, email, name, firstName, region, photoUrl, phone];
}
