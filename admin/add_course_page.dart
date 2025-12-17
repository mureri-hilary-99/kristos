import 'package:flutter/material.dart';

class AdminAddCoursePage extends StatefulWidget {
  const AdminAddCoursePage({super.key});

  @override
  State<AdminAddCoursePage> createState() => _AdminAddCoursePageState();
}

class _AdminAddCoursePageState extends State<AdminAddCoursePage> {
  final _formKey = GlobalKey<FormState>();
  final CourseService _courseService = CourseService();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _instructorNameController = TextEditingController();
  final _instructorEmailController = TextEditingController();
  final _durationController = TextEditingController();
  final _priceController = TextEditingController(text: '0.0');

  String _selectedEnvironment = 'online';
  static const List<String> _environments = ['online', 'physical', 'hybrid'];

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Course - Kristos Global'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField(
                  controller: _titleController,
                  label: 'Course Title *',
                  hint: 'Enter course title',
                  validator: (value) => (value == null || value.isEmpty) ? 'Required' : null,
                ),
                _buildTextField(
                  controller: _descriptionController,
                  label: 'Description *',
                  hint: 'Enter course description',
                  maxLines: 3,
                  validator: (value) => (value == null || value.isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _instructorNameController,
                        label: 'Instructor Name *',
                        hint: 'Instructor full name',
                        validator: (value) => (value == null || value.isEmpty) ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        controller: _instructorEmailController,
                        label: 'Instructor Email *',
                        hint: 'instructor@kristosglobal.org',
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Required';
                          if (!value.contains('@')) return 'Valid email required';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdown(
                        value: _selectedEnvironment,
                        items: _environments,
                        label: 'Environment *',
                        onChanged: (value) => setState(() => _selectedEnvironment = value ?? 'online'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        controller: _durationController,
                        label: 'Duration *',
                        hint: 'e.g., 8 weeks, 3 months',
                        validator: (value) => (value == null || value.isEmpty) ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _priceController,
                  label: 'Price (0.0 for free) *',
                  hint: '0.0',
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Required';
                    final price = double.tryParse(value);
                    if (price == null || price < 0) return 'Valid price required';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _submitCourse,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text(
                            'Add Course to Kristos Global',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          decoration: const InputDecoration(
            hintText: '',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ).copyWith(hintText: hint),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required String label,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(4),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            items: items.map((String environment) {
              return DropdownMenuItem<String>(
                value: environment,
                child: Text(environment.toUpperCase()),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Future<void> _submitCourse() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final price = double.tryParse(_priceController.text.trim()) ?? 0.0;

      final newCourse = Course(
        id: '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        instructorName: _instructorNameController.text.trim(),
        instructorEmail: _instructorEmailController.text.trim(),
        environment: _selectedEnvironment,
        price: price,
        duration: _durationController.text.trim(),
        isActive: true,
        uploadedAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _courseService.addCourse(newCourse);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Course added successfully to Kristos Global!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );

      // Clear form
      _formKey.currentState!.reset();
      _titleController.clear();
      _descriptionController.clear();
      _instructorNameController.clear();
      _instructorEmailController.clear();
      _durationController.clear();
      _priceController.text = '0.0';
      setState(() => _selectedEnvironment = 'online');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error adding course: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _instructorNameController.dispose();
    _instructorEmailController.dispose();
    _durationController.dispose();
    _priceController.dispose();
    super.dispose();
  }
}

/// Minimal Course model used by the add course page and stub service.
/// Replace or remove this local model if you have a canonical model under lib/models/.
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

  static Course fromMap(Map<String, dynamic> data, String id) {
    final title = data['title'] as String? ?? '';
    final description = data['description'] as String? ?? '';
    final instructorName = data['instructorName'] as String? ?? '';
    final instructorEmail = data['instructorEmail'] as String? ?? '';
    final environment = data['environment'] as String? ?? 'online';

    double price;
    final rawPrice = data['price'];
    if (rawPrice is num) {
      price = rawPrice.toDouble();
    } else if (rawPrice is String) {
      price = double.tryParse(rawPrice) ?? 0.0;
    } else {
      price = 0.0;
    }

    final duration = data['duration'] as String? ?? '';
    final isActive = data['isActive'] as bool? ?? true;

    DateTime parseDate(dynamic value) {
      if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
      if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
      if (value is DateTime) return value;
      return DateTime.now();
    }

    final uploadedAt = parseDate(data['uploadedAt']);
    final updatedAt = parseDate(data['updatedAt']);

    return Course(
      id: id,
      title: title,
      description: description,
      instructorName: instructorName,
      instructorEmail: instructorEmail,
      environment: environment,
      price: price,
      duration: duration,
      isActive: isActive,
      uploadedAt: uploadedAt,
      updatedAt: updatedAt,
    );
  }
}

/// Simple stub service for adding courses — replace with real backend (Firestore/Firebase) as needed.
class CourseService {
  CourseService();

  /// Adds a course; currently a no-op stub to satisfy compilation.
  /// Replace implementation with real persistence (e.g., Cloud Firestore) when ready.
  Future<void> addCourse(Course course) async {
    // simulate small delay as if performing network I/O
    await Future.delayed(const Duration(milliseconds: 200));
    return;
  }
}