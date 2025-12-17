import 'package:cloud_firestore/cloud_firestore.dart';

class Course {
  final String id;
  final String title;
  final String description;
  final String instructorName;
  final String instructorEmail;
  final String environment; // e.g., "online", "physical", "hybrid"
  final double price;
  final String duration;
  final bool isActive;
  final DateTime uploadedAt;
  final DateTime updatedAt;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.instructorName,
    required this.instructorEmail,
    required this.environment,
    required this.price,
    required this.duration,
    required this.isActive,
    required this.uploadedAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'instructorName': instructorName,
      'instructorEmail': instructorEmail,
      'environment': environment,
      'price': price,
      'duration': duration,
      'isActive': isActive,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory Course.fromMap(Map<String, dynamic> map, String id) {
    return Course(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      instructorName: map['instructorName'] ?? '',
      instructorEmail: map['instructorEmail'] ?? '',
      environment: map['environment'] ?? 'online',
      price: (map['price'] ?? 0.0).toDouble(),
      duration: map['duration'] ?? '',
      isActive: map['isActive'] ?? true,
      uploadedAt: (map['uploadedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}