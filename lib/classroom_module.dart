// ignore_for_file: use_build_context_synchronously, unused_import

import 'package:flutter/material.dart';

// --- Models ---
class Instructor {
  final String name;
  final String email;

  Instructor({required this.name, required this.email});
}

class Course {
  final String id;
  final String name;
  final String description;
  final Instructor instructor;
  final List<String> enrolledStudentIds;
  final DateTime uploadDate;

  Course({
    required this.id,
    required this.name,
    required this.description,
    required this.instructor,
    required this.enrolledStudentIds,
    required this.uploadDate,
  });
}

// Simulated backend data: Only instructors can upload courses
class DataStore {
  static final List<Course> _allCourses = [
    Course(
      id: 'CSE101',
      name: 'Introduction to Computer Science',
      description: 'Learn the basics of computer science.',
      instructor: Instructor(name: 'Dr. Alice Smith', email: 'alice@university.edu'),
      enrolledStudentIds: [],
      uploadDate: DateTime(2024, 7, 1),
    ),
    Course(
      id: 'MAT201',
      name: 'Calculus II',
      description: 'Advanced calculus topics.',
      instructor: Instructor(name: 'Dr. Bob Lee', email: 'bob@university.edu'),
      enrolledStudentIds: [],
      uploadDate: DateTime(2024, 7, 2),
    ),
  ];

  static List<Course> getAvailableCoursesForStudent(String studentId) {
    // Show all courses the student is not yet enrolled in
    return _allCourses.where((c) => !c.enrolledStudentIds.contains(studentId)).toList();
  }

  static List<Course> getEnrolledCourses(String studentId) {
    return _allCourses.where((c) => c.enrolledStudentIds.contains(studentId)).toList();
  }

  static void enrollStudent(String courseId, String studentId) {
    final course = _allCourses.firstWhere((c) => c.id == courseId);
    if (!course.enrolledStudentIds.contains(studentId)) {
      course.enrolledStudentIds.add(studentId);
    }
  }
}

// --- Classroom Module ---
class ClassroomModule extends StatefulWidget {
  final String studentId;

  const ClassroomModule({super.key, required this.studentId});

  @override
  State<ClassroomModule> createState() => _ClassroomModuleState();
}

class _ClassroomModuleState extends State<ClassroomModule> {
  void _showEnrollmentDialog(Course course) {
    final keyController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Enroll in ${course.name}'),
        content: TextField(
          controller: keyController,
          decoration: const InputDecoration(
            labelText: 'Enrollment Key',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // For demo, assume enrollment key is course.id in uppercase
              if (keyController.text.trim() == course.id.toUpperCase()) {
                setState(() {
                  DataStore.enrollStudent(course.id, widget.studentId);
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Enrolled in ${course.name}')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Invalid enrollment key!')),
                );
              }
            },
            child: const Text('Enroll'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final availableCourses = DataStore.getAvailableCoursesForStudent(widget.studentId);
    final enrolledCourses = DataStore.getEnrolledCourses(widget.studentId);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Classroom Module'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Available Courses'),
              Tab(text: 'My Courses'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Available Courses Tab
            availableCourses.isEmpty
                ? const Center(child: Text('No new courses available.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: availableCourses.length,
                    itemBuilder: (context, i) {
                      final course = availableCourses[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: ListTile(
                          title: Text(course.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(course.description),
                              const SizedBox(height: 4),
                              Text('Instructor: ${course.instructor.name}'),
                              Text('Uploaded: ${course.uploadDate.toLocal().toString().split(' ')[0]}'),
                            ],
                          ),
                          trailing: ElevatedButton(
                            child: const Text('Enroll'),
                            onPressed: () => _showEnrollmentDialog(course),
                          ),
                        ),
                      );
                    },
                  ),
            // My Courses Tab
            enrolledCourses.isEmpty
                ? const Center(child: Text('You have not enrolled in any courses yet.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: enrolledCourses.length,
                    itemBuilder: (context, i) {
                      final course = enrolledCourses[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: ListTile(
                          title: Text(course.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(course.description),
                              const SizedBox(height: 4),
                              Text('Instructor: ${course.instructor.name}'),
                              Text('Enrolled on: ${course.uploadDate.toLocal().toString().split(' ')[0]}'),
                            ],
                          ),
                          trailing: const Icon(Icons.check_circle, color: Colors.green),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}