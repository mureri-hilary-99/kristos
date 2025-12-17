// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/course_service.dart';

class AvailableCoursesPage extends StatefulWidget {
  const AvailableCoursesPage({super.key});

  @override
  State<AvailableCoursesPage> createState() => _AvailableCoursesPageState();
}

class _AvailableCoursesPageState extends State<AvailableCoursesPage> {
  final CourseService _courseService = CourseService();
  String _selectedEnvironment = 'all';
  static const List<String> _environmentOptions = ['all', 'online', 'physical', 'hybrid'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kristos Global - Available Courses'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: DropdownButton<String>(
              value: _selectedEnvironment,
              underline: const SizedBox(),
              items: _environmentOptions.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(
                    value == 'all' ? 'All Environments' : value.toUpperCase(),
                    style: const TextStyle(fontSize: 14),
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue == null) return;
                setState(() {
                  _selectedEnvironment = newValue;
                });
              },
            ),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: _selectedEnvironment == 'all'
            ? _courseService.getCourses()
            : _courseService.getCoursesByEnvironment(_selectedEnvironment),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error loading courses: ${snapshot.error}'));
          }

          final courses = snapshot.data ?? <dynamic>[];
          if (courses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.school, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No courses available at Kristos Global',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Check back later for new courses',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];
              return _buildCourseCard(course);
            },
          );
        },
      ),
    );
  }

  Widget _buildCourseCard(dynamic course) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Environment badge with Kristos Global branding
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getEnvironmentColor(course.environment),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    course.environment.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                const Text(
                  'Kristos Global',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Course title
            Text(
              course.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            // Course description
            Text(
              course.description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),

            // Instructor info
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  'Instructor: ${course.instructorName}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Upload date
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  'Uploaded: ${_formatDate(course.uploadedAt)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),

            // Duration and price
            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  course.duration,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Spacer(),
                Text(
                  course.price == 0 ? 'FREE' : '\$${course.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: course.price == 0 ? Colors.green : Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Enroll button
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () => _enrollInCourse(course.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Enroll in Kristos Global'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getEnvironmentColor(String environment) {
    switch (environment) {
      case 'online':
        return Colors.green;
      case 'physical':
        return Colors.orange;
      case 'hybrid':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  String _formatDate(DateTime dt) {
    final d = dt.toLocal();
    return '${_monthAbbrev(d.month)} ${d.day.toString().padLeft(2, '0')}, ${d.year}';
  }

  String _monthAbbrev(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  Future<void> _enrollInCourse(String courseId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in to enroll.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      await _courseService.enrollUser(courseId, user.uid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Successfully enrolled in Kristos Global course!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error enrolling in Kristos Global: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}