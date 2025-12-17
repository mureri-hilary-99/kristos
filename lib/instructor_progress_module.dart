import 'package:flutter/material.dart';

class InstructorProgressModule extends StatefulWidget {
  const InstructorProgressModule({super.key});

  @override
  State<InstructorProgressModule> createState() => _InstructorProgressModuleState();
}

class _InstructorProgressModuleState extends State<InstructorProgressModule> {
  int _selectedIndex = 0;

  static final List<_ProgressTab> _tabs = [
    const _ProgressTab(icon: Icons.people, label: 'Student List'),
    const _ProgressTab(icon: Icons.bar_chart, label: 'Material Interaction'),
    const _ProgressTab(icon: Icons.timer, label: 'Time Spent'),
  ];

  // Simulated student data
  final List<Map<String, dynamic>> _students = [
    {
      'name': 'John Doe',
      'email': 'john@student.edu',
      'interactions': 12,
      'timeSpent': const Duration(hours: 3, minutes: 25),
    },
    {
      'name': 'Jane Smith',
      'email': 'jane@student.edu',
      'interactions': 8,
      'timeSpent': const Duration(hours: 2, minutes: 10),
    },
    {
      'name': 'Alex Brown',
      'email': 'alex@student.edu',
      'interactions': 15,
      'timeSpent': const Duration(hours: 4, minutes: 5),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tabs[_selectedIndex].label),
      ),
      body: _selectedIndex == 0
          ? _buildStudentList()
          : _selectedIndex == 1
              ? _buildMaterialInteraction()
              : _buildTimeSpent(),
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

  Widget _buildStudentList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _students.length,
      itemBuilder: (context, i) => Card(
        child: ListTile(
          leading: const Icon(Icons.person, color: Colors.teal),
          title: Text(_students[i]['name']),
          subtitle: Text(_students[i]['email']),
        ),
      ),
    );
  }

  Widget _buildMaterialInteraction() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _students.length,
      itemBuilder: (context, i) => Card(
        child: ListTile(
          leading: const Icon(Icons.bar_chart, color: Colors.blue),
          title: Text(_students[i]['name']),
          subtitle: Text('Interactions with materials: ${_students[i]['interactions']}'),
        ),
      ),
    );
  }

  Widget _buildTimeSpent() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _students.length,
      itemBuilder: (context, i) => Card(
        child: ListTile(
          leading: const Icon(Icons.timer, color: Colors.deepPurple),
          title: Text(_students[i]['name']),
          subtitle: Text('Total time spent: ${_formatDuration(_students[i]['timeSpent'])}'),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(d.inHours)}:${twoDigits(d.inMinutes.remainder(60))}h';
  }
}

class _ProgressTab {
  final IconData icon;
  final String label;
  const _ProgressTab({required this.icon, required this.label});
}

