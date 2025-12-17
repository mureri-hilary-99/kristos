// ignore_for_file: use_key_in_widget_constructors, library_private_types_in_public_api

import 'dart:async';
import 'package:flutter/material.dart';

// Fallback Course model (used if ../models/course.dart is missing or doesn't define Course).
// Remove this fallback if you have a proper Course model in ../models/course.dart.
class Course {
  final String id;
  final String title;
  final String description;
  final String instructor;
  final double price;
  final String duration;
  final bool isActive;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.instructor,
    required this.price,
    required this.duration,
    required this.isActive,
  });

  static Course fromMap(Map<String, dynamic> data, String id) {
    return Course(
      id: id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      instructor: data['instructor'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      duration: data['duration'] as String? ?? '',
      isActive: data['isActive'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'instructor': instructor,
      'price': price,
      'duration': duration,
      'isActive': isActive,
    };
  }
}

// Minimal in-memory CourseService stub to satisfy the code reference.
// Replace with the real Firestore-backed implementation in services/course_service.dart when available.
class CourseService {
  final List<Course> _courses = [];
  final StreamController<List<Course>> _controller = StreamController<List<Course>>.broadcast();

  CourseService() {
    // seed with empty list
    _controller.add(List.unmodifiable(_courses));
  }

  // Returns a stream of courses for the given userId (stub returns all courses)
  Stream<List<Course>> getUserCourses(String userId) {
    return _controller.stream;
  }

  // Adds a course and returns a generated id
  Future<String> addCourse(Course course) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final newCourse = Course(
      id: id,
      title: course.title,
      description: course.description,
      instructor: course.instructor,
      price: course.price,
      duration: course.duration,
      isActive: course.isActive,
    );
    _courses.add(newCourse);
    _controller.add(List.unmodifiable(_courses));
    return id;
  }

  // Stub for enrolling a user (no-op)
  Future<void> enrollUser(String courseId, String userId) async {
    // In a real implementation, write enrollment to Firestore.
    return;
  }

  void dispose() {
    _controller.close();
  }
}

class CourseManagementPage extends StatefulWidget {
  @override
  _CourseManagementPageState createState() => _CourseManagementPageState();
}

class _CourseManagementPageState extends State<CourseManagementPage> {
  final CourseService courseService = CourseService();
  final String currentUserId = 'user123'; // Get from Firebase Auth

  @override
  void dispose() {
    courseService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Courses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addSampleCourse,
          ),
        ],
      ),
      body: StreamBuilder<List<Course>>(
        stream: courseService.getUserCourses(currentUserId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No courses enrolled'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _addSampleCourse,
                    child: const Text('Add Sample Course'),
                  ),
                ],
              ),
            );
          }
          
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final course = snapshot.data![index];
              return ListTile(
                leading: const Icon(Icons.school),
                title: Text(course.title),
                subtitle: Text(course.description),
                trailing: const Icon(Icons.arrow_forward),
                onTap: () {
                  // Navigate to course details
                },
              );
            },
          );
        },
      ),
    );
  }

  // Method to add sample course (for testing)
  Future<void> _addSampleCourse() async {
    try {
      final newCourse = Course(
        id: '', // Will be generated by Firestore or by the stub
        title: 'Flutter Development',
        description: 'Learn Flutter from scratch',
        instructor: 'John Doe',
        price: 0.0,
        duration: '8 weeks',
        isActive: true,
      );

      final courseId = await courseService.addCourse(newCourse);
      
      // Enroll current user in the new course
      await courseService.enrollUser(courseId, currentUserId);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Course added and enrolled successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
}