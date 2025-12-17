import 'package:flutter/material.dart';

class InstructorDashboard extends StatefulWidget {
  const InstructorDashboard({super.key});

  @override
  State<InstructorDashboard> createState() => _InstructorDashboardState();
}

class _InstructorDashboardState extends State<InstructorDashboard> {
  int _selectedIndex = 0;

  static final List<_InstructorTab> _tabs = [
    const _InstructorTab(icon: Icons.schedule, label: 'Class Timetable', page: ClassTimetablePage()),
    const _InstructorTab(icon: Icons.people, label: 'Enrolled Students', page: EnrolledStudentsPage()),
    const _InstructorTab(icon: Icons.bar_chart, label: 'Track Progress', page: TrackProgressPage()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tabs[_selectedIndex].label),
      ),
      body: _tabs[_selectedIndex].page,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        items: _tabs
            .map((tab) => BottomNavigationBarItem(
                  icon: Icon(tab.icon),
                  label: tab.label,
                ))
            .toList(),
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}

class _InstructorTab {
  final IconData icon;
  final String label;
  final Widget page;
  const _InstructorTab({required this.icon, required this.label, required this.page});
}

// --- Class Timetable Page ---
class ClassTimetablePage extends StatefulWidget {
  const ClassTimetablePage({super.key});
  @override
  State<ClassTimetablePage> createState() => _ClassTimetablePageState();
}

class _ClassTimetablePageState extends State<ClassTimetablePage> {
  final _classController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final List<Map<String, String>> _schedule = [
    {'class': 'Math 101', 'date': '2024-09-22', 'time': '10:00 AM'},
    {'class': 'Physics 201', 'date': '2024-09-23', 'time': '2:00 PM'},
  ];

  void _addSchedule() {
    if (_classController.text.trim().isNotEmpty &&
        _dateController.text.trim().isNotEmpty &&
        _timeController.text.trim().isNotEmpty) {
      setState(() {
        _schedule.insert(0, {
          'class': _classController.text.trim(),
          'date': _dateController.text.trim(),
          'time': _timeController.text.trim(),
        });
        _classController.clear();
        _dateController.clear();
        _timeController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Class schedule updated!')),
      );
    }
  }

  @override
  void dispose() {
    _classController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('Add/Update Class Timetable', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(
            controller: _classController,
            decoration: const InputDecoration(labelText: 'Class Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _dateController,
            decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _timeController,
            decoration: const InputDecoration(labelText: 'Time (e.g. 10:00 AM)'),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _addSchedule,
            child: const Text('Add to Timetable'),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _schedule.isEmpty
                ? const Center(child: Text('No scheduled classes yet.'))
                : ListView.builder(
                    itemCount: _schedule.length,
                    itemBuilder: (context, i) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.schedule, color: Colors.blue),
                        title: Text(_schedule[i]['class']!),
                        subtitle: Text('${_schedule[i]['date']} at ${_schedule[i]['time']}'),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// --- Enrolled Students Page ---
class EnrolledStudentsPage extends StatelessWidget {
  const EnrolledStudentsPage({super.key});
  @override
  Widget build(BuildContext context) {
    // Simulated enrolled students
    final students = [
      {'name': 'John Doe', 'email': 'john@student.edu'},
      {'name': 'Jane Smith', 'email': 'jane@student.edu'},
      {'name': 'Alex Brown', 'email': 'alex@student.edu'},
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: students.length,
      itemBuilder: (context, i) => Card(
        child: ListTile(
          leading: const Icon(Icons.person, color: Colors.teal),
          title: Text(students[i]['name'] as String),
          subtitle: Text(students[i]['email']!),
        ),
      ),
    );
  }
}

// --- Track Progress Page ---
class TrackProgressPage extends StatelessWidget {
  const TrackProgressPage({super.key});
  @override
  Widget build(BuildContext context) {
    // Simulated progress data
    final students = [
      {
        'name': 'John Doe',
        'interactions': 12,
        'timeSpent': '3h 25m',
      },
      {
        'name': 'Jane Smith',
        'interactions': 8,
        'timeSpent': '2h 10m',
      },
      {
        'name': 'Alex Brown',
        'interactions': 15,
        'timeSpent': '4h 5m',
      },
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: students.length,
      itemBuilder: (context, i) => Card(
        child: ListTile(
          leading: const Icon(Icons.bar_chart, color: Colors.deepPurple),
          title: Text(students[i]['name']! as String),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Material Interactions: ${students[i]['interactions']}'),
              Text('Time Spent: ${students[i]['timeSpent']}'),
            ],
          ),
        ),
      ),
    );
  }
}

