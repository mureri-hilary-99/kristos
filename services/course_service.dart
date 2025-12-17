import 'package:cloud_firestore/cloud_firestore.dart';

class CourseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add new course with all details
  Future<String> addCourse(Course course) async {
    final docRef = await _firestore.collection('courses').add(course.toMap());
    return docRef.id;
  }

  // Get all active courses with optional environment filter
  Stream<List<Course>> getCourses({String? environment}) {
    Query<Map<String, dynamic>> query =
        _firestore.collection('courses').where('isActive', isEqualTo: true);

    if (environment != null && environment.isNotEmpty) {
      query = query.where('environment', isEqualTo: environment);
    }

    return query
        .orderBy('uploadedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Course.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }

  // Get courses by environment (convenience wrapper)
  Stream<List<Course>> getCoursesByEnvironment(String environment) {
    return getCourses(environment: environment);
  }

  // Get available environments (for dropdown)
  Stream<List<String>> getAvailableEnvironments() {
    return _firestore
        .collection('courses')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final environments = snapshot.docs
          .map((doc) => (doc.data()['environment'] as String?) ?? 'online')
          .toSet()
          .toList();
      environments.sort();
      return environments;
    });
  }

  // Enroll user in course (id is userId_courseId to prevent duplicates)
  Future<void> enrollUser(String courseId, String userId) async {
    final enrollmentId = '${userId}_$courseId';
    final ref = _firestore.collection('enrollments').doc(enrollmentId);

    await ref.set({
      'userId': userId,
      'courseId': courseId,
      'enrolledAt': FieldValue.serverTimestamp(),
      'status': 'active',
      'progress': 0,
    }, SetOptions(merge: true));
  }

  // Get user's enrolled courses as a stream of Course list
  Stream<List<Course>> getUserCourses(String userId) {
    return _firestore
        .collection('enrollments')
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'active')
        .snapshots()
        .asyncMap((enrollmentSnap) async {
      final courseIds = enrollmentSnap.docs
          .map((d) => (d.data())['courseId'] as String?)
          .whereType<String>()
          .toList();

      if (courseIds.isEmpty) return <Course>[];

      const int chunkSize = 10;
      final List<Course> courses = [];

      for (var i = 0; i < courseIds.length; i += chunkSize) {
        final end = (i + chunkSize > courseIds.length) ? courseIds.length : i + chunkSize;
        final chunk = courseIds.sublist(i, end);

        final q = await _firestore
            .collection('courses')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();

        courses.addAll(q.docs.map((doc) => Course.fromMap(doc.data(), doc.id)));
      }

      return courses;
    });
  }

  // Add sample courses for testing (Kristos Global)
  // This method now marks each created course with a creator user id
  // and optionally enrolls that user into the course.
  Future<void> addSampleKristosGlobalCourses() async {
    const String sampleUserId = 'OJrDuSACZdRrlhaikGYwngjAGA83';

    final sampleCourses = [
      Course(
        id: '',
        title: 'Flutter Mobile Development',
        description: 'Learn to build cross-platform mobile apps with Flutter and Dart at Kristos Global',
        instructorName: 'John Developer',
        instructorEmail: 'john@kristosglobal.org',
        environment: 'online',
        price: 0.0,
        duration: '8 weeks',
        isActive: true,
        uploadedAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Course(
        id: '',
        title: 'Firebase Backend Mastery',
        description: 'Master Firebase Firestore, Auth, Storage and Cloud Functions with Kristos Global',
        instructorName: 'Sarah Tech',
        instructorEmail: 'sarah@kristosglobal.org',
        environment: 'hybrid',
        price: 0.0,
        duration: '6 weeks',
        isActive: true,
        uploadedAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Course(
        id: '',
        title: 'Physical Bible Study',
        description: 'In-person Bible study and fellowship sessions at Kristos Global',
        instructorName: 'Pastor David',
        instructorEmail: 'david@kristosglobal.org',
        environment: 'physical',
        price: 0.0,
        duration: '12 weeks',
        isActive: true,
        uploadedAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];

    for (final course in sampleCourses) {
      final courseId = await addCourse(course);

      // store creator id on the course document
      await _firestore.collection('courses').doc(courseId).set(
        {'createdBy': sampleUserId},
        SetOptions(merge: true),
      );

      // optionally enroll the sample user into the course
      await enrollUser(courseId, sampleUserId);

      // ignore: avoid_print
      print('Added Kristos Global course: ${course.title} (id: $courseId) by $sampleUserId');
    }
  }
}

/// Basic Course model included here to ensure the service compiles even if the
/// external models/course.dart is missing or defines a different name.
class Course {
  final String id;
  final String title;
  final String description;
  final String instructorName;
  final String instructorEmail;
  final String environment;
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

  factory Course.fromMap(Map<String, dynamic> map, String id) {
    final Timestamp? uploadedTs = map['uploadedAt'] as Timestamp?;
    final Timestamp? updatedTs = map['updatedAt'] as Timestamp?;
    return Course(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      instructorName: map['instructorName'] as String? ?? '',
      instructorEmail: map['instructorEmail'] as String? ?? '',
      environment: map['environment'] as String? ?? 'online',
      price: map['price'] is num ? (map['price'] as num).toDouble() : 0.0,
      duration: map['duration'] as String? ?? '',
      isActive: map['isActive'] as bool? ?? false,
      uploadedAt: uploadedTs != null ? uploadedTs.toDate() : DateTime.now(),
      updatedAt: updatedTs != null ? updatedTs.toDate() : DateTime.now(),
    );
  }
}

extension CourseMapping on Course {
  Map<String, dynamic> toMap() {
    return {
      if (id.isNotEmpty) 'id': id,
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
}