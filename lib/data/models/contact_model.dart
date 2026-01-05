import 'package:equatable/equatable.dart';

/// Contact model
class ContactModel extends Equatable {
  final int contactId;
  final int userId;
  final String name;
  final String phoneNumber;
  final DateTime createdAt;

  const ContactModel({
    required this.contactId,
    required this.userId,
    required this.name,
    required this.phoneNumber,
    required this.createdAt,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      contactId: json['contact_id'] as int,
      userId: json['user_id'] as int,
      name: json['name'] as String,
      phoneNumber: json['phone_number'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'contact_id': contactId,
      'user_id': userId,
      'name': name,
      'phone_number': phoneNumber,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        contactId,
        userId,
        name,
        phoneNumber,
        createdAt,
      ];
}

/// Contact create/update request model
class ContactRequest {
  final String name;
  final String phoneNumber;

  const ContactRequest({
    required this.name,
    required this.phoneNumber,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone_number': phoneNumber,
    };
  }
}
