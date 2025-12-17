import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kristos Global',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kristos Global')),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: const Text(
                'Menu',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Authentication'),
              onTap: () {
              
              },
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dashboard'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DashboardPage(role: 'Student')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.class_),
              title: const Text('Classroom Module'),
              onTap: () {
              
              },
            ),
            ListTile(
              leading: const Icon(Icons.book),
              title: const Text('Class Module'),
              onTap: () {
              
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('Assignment & Quiz'),
              onTap: () {
              
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle),
              title: const Text('Attendance Tracking'),
              onTap: () {
            
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notification System'),
              onTap: () {
            
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile & Settings'),
              onTap: () {
            
              },
            ),
          ],
        ),
      ),
      body: const Center(
        child: Text(
          'Welcome to Kristos Global!',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  final String role;
  const DashboardPage({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$role Dashboard')),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: const Text(
                'Menu',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Authentication'),
              onTap: () {
                
              },
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dashboard'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.class_),
              title: const Text('Classroom Module'),
              onTap: () {
            
              },
            ),
            ListTile(
              leading: const Icon(Icons.book),
              title: const Text('Class Module'),
              onTap: () {
            
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('Assignment & Quiz'),
              onTap: () {
            
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle),
              title: const Text('Attendance Tracking'),
              onTap: () {
            
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notification System'),
              onTap: () {
            
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile & Settings'),
              onTap: () {
                
              },
            ),
          ],
        ),
      ),
      body: role == 'Student'
          ? const StudentDashboard()
          : const InstructorDashboard(),
    );
  }
}

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ListTile(
          leading: Icon(Icons.class_),
          title: Text('My Classes'),
          subtitle: Text('View your enrolled classes'),
        ),
        ListTile(
          leading: Icon(Icons.event),
          title: Text('Upcoming Sessions'),
          subtitle: Text('See your next sessions'),
        ),
        ListTile(
          leading: Icon(Icons.assignment),
          title: Text('Assignments'),
          subtitle: Text('Check and submit assignments'),
        ),
        ListTile(
          leading: Icon(Icons.show_chart),
          title: Text('Progress'),
          subtitle: Text('Track your learning progress'),
        ),
      ],
    );
  }
}

class InstructorDashboard extends StatelessWidget {
  const InstructorDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ListTile(
          leading: Icon(Icons.create),
          title: Text('Create/Manage Classes'),
          subtitle: Text('Set up and edit your classes'),
        ),
        ListTile(
          leading: Icon(Icons.upload_file),
          title: Text('Upload Materials'),
          subtitle: Text('Add resources for students'),
        ),
        ListTile(
          leading: Icon(Icons.people),
          title: Text('Monitor Engagement'),
          subtitle: Text('See student participation'),
        ),
      ],
    );
  }
}