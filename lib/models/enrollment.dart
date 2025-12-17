import 'package:cloud_firestore/cloud_firestore.dart';

class Enrollment {
  final String id;
  final String userId;
  final String courseId;
  final DateTime enrolledAt;
  final String status;
  final int progress;

  Enrollment({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.enrolledAt,
    required this.status,
    required this.progress,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'courseId': courseId,
      'enrolledAt': Timestamp.fromDate(enrolledAt),
      'status': status,
      'progress': progress,
    };
  }

  /// Creates an Enrollment from a Firestore document or a plain map.
  factory Enrollment.fromMap(Map<String, dynamic> map, String id) {
    final enrolledField = map['enrolledAt'];
    DateTime enrolledDate;
    if (enrolledField is Timestamp) {
      enrolledDate = enrolledField.toDate();
    } else if (enrolledField is DateTime) {
      enrolledDate = enrolledField;
    } else if (enrolledField is String) {
      enrolledDate = DateTime.tryParse(enrolledField) ?? DateTime.now();
    } else {
      enrolledDate = DateTime.now();
    }

    return Enrollment(
      id: id,
      userId: map['userId'] as String? ?? '',
      courseId: map['courseId'] as String? ?? '',
      enrolledAt: enrolledDate,
      status: map['status'] as String? ?? 'unknown',
      progress: (map['progress'] is int) ? map['progress'] as int : int.tryParse('${map['progress']}') ?? 0,
    );
  }

  /// Convenience to create from a DocumentSnapshot
  factory Enrollment.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? <String, dynamic>{};
    return Enrollment.fromMap(data, doc.id);
  }
}