// ignore_for_file: unused_import, prefer_typing_uninitialized_variables

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login.dart';
import 'classroom_module.dart'; // keep this import — ClassroomModule not defined in main.dart

import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

/// Global theme controller used by the app and drawer switch.
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Enable Firestore offline persistence and default settings
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  // Load saved theme preference (state persistence)
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDark') ?? false;
  themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;

  // Persist changes when theme is updated
  themeNotifier.addListener(() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', themeNotifier.value == ThemeMode.dark);
  });

  runApp(const MyApp());
}

abstract class BaseHomePage extends StatelessWidget {
  const BaseHomePage({super.key});
}

class HomePage extends BaseHomePage {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Don't wrap HomePage in MainScaffold here — AuthGate already provides the MainScaffold
    // Wrapping twice caused duplicate app bars/drawers/titles.
    return const DashboardPageView();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Kristos Global',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: false,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
            scaffoldBackgroundColor: Colors.grey[900],
            useMaterial3: false,
          ),
          themeMode: currentMode,
          home: const AuthGate(), // <- use auth-state listener
        );
      },
    );
  }
}

/// This widget wraps any page and provides the main drawer.
/// Modified: navigation will require authentication — if user is not signed in
/// the app opens the Authentication (LoginPage) first.
class MainScaffold extends StatelessWidget {
  final Widget child;
  // ignore: use_key_in_widget_constructors
  const MainScaffold({required this.child});

  void _navigateOrRequireAuth(BuildContext context, Widget targetPage) {
    final user = FirebaseAuth.instance.currentUser;
    Navigator.pop(context); // close drawer
    if (user == null) {
      // Not signed in -> open authentication first
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScaffold(child: LoginPage())),
      );
    } else {
      // Signed in -> proceed to requested page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainScaffold(child: targetPage)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kristos Global'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeNotifier,
            builder: (context, mode, _) {
              return Row(
                children: [
                  Icon(
                    mode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode,
                    color: Colors.black54,
                  ),
                  Switch(
                    value: mode == ThemeMode.dark,
                    onChanged: (v) => themeNotifier.value = v ? ThemeMode.dark : ThemeMode.light,
                    activeThumbColor: Colors.deepOrange,
                  ),
                  const SizedBox(width: 8),
                ],
              );
            },
          ),
        ],
      ),

      // Use single reusable drawer widget to avoid duplication
      drawer: _AppDrawer(
        onRequireAuthNavigate: _navigateOrRequireAuth,
        openLogin: (ctx) {
          Navigator.pop(ctx);
          Navigator.pushReplacement(ctx, MaterialPageRoute(builder: (context) => const MainScaffold(child: LoginPage())));
        },
      ),

      body: Container(
        color: Colors.orange[50],
        child: child,
      ),
    );
  }
}

/// Reusable drawer extracted to avoid duplicate drawer code in the file.
class _AppDrawer extends StatelessWidget {
  final void Function(BuildContext, Widget) onRequireAuthNavigate;
  final void Function(BuildContext) openLogin;

  const _AppDrawer({
    required this.onRequireAuthNavigate,
    required this.openLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.deepOrange,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.school, color: Colors.white, size: 48),
                SizedBox(height: 12),
                Text(
                  'Student Menu',
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  'Empowering Education Worldwide',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          // Authentication - always available
          ListTile(
            leading: const Icon(Icons.login, color: Colors.deepOrange),
            title: const Text('Authentication', style: TextStyle(fontSize: 16, color: Colors.black)),
            onTap: () => openLogin(context),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            dense: true,
          ),

          // Protected navigation entries — use the provided callback
          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.deepOrange),
            title: const Text('Dashboard', style: TextStyle(fontSize: 16, color: Colors.black)),
            onTap: () => onRequireAuthNavigate(context, const DashboardPageView()),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            dense: true,
          ),

          ListTile(
            leading: const Icon(Icons.class_, color: Colors.deepOrange),
            title: const Text('Classroom Module', style: TextStyle(fontSize: 16, color: Colors.black)),
            onTap: () {
              // prompt for student id then require auth and navigate
              showDialog(
                context: context,
                builder: (context) {
                  final controller = TextEditingController();
                  return AlertDialog(
                    title: const Text('Enter Student ID'),
                    content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Student ID')),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                      ElevatedButton(
                        onPressed: () {
                          final studentId = controller.text.trim();
                          Navigator.pop(context);
                          if (studentId.isNotEmpty) {
                            onRequireAuthNavigate(context, ClassroomModule(studentId: studentId));
                          }
                        },
                        child: const Text('Continue'),
                      ),
                    ],
                  );
                },
              );
            },
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            dense: true,
          ),

          ListTile(
            leading: const Icon(Icons.menu_book, color: Colors.deepOrange),
            title: const Text('Lesson Content Module', style: TextStyle(fontSize: 16, color: Colors.black)),
            onTap: () => onRequireAuthNavigate(context, const LessonContentModule()),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            dense: true,
          ),

          ListTile(
            leading: const Icon(Icons.assignment, color: Colors.deepOrange),
            title: const Text('Assignment & Quiz', style: TextStyle(fontSize: 16, color: Colors.black)),
            onTap: () => onRequireAuthNavigate(context, const AssignmentQuizModule()),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            dense: true,
          ),

          ListTile(
            leading: const Icon(Icons.check_circle, color: Colors.deepOrange),
            title: const Text('Attendance Tracking', style: TextStyle(fontSize: 16, color: Colors.black)),
            onTap: () => onRequireAuthNavigate(context, const AttendanceTrackingModule(courseName: 'Course Name')),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            dense: true,
          ),

          ListTile(
            leading: const Icon(Icons.notifications, color: Colors.deepOrange),
            title: const Text('Notification System', style: TextStyle(fontSize: 16, color: Colors.black)),
            onTap: () => onRequireAuthNavigate(context, const NotificationSystemModule()),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            dense: true,
          ),

          ListTile(
            leading: const Icon(Icons.person, color: Colors.deepOrange),
            title: const Text('Profile & Settings', style: TextStyle(fontSize: 16, color: Colors.black)),
            onTap: () => onRequireAuthNavigate(context, const ProfileScreen()),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            dense: true,
          ),
        ],
      ),
    );
  }
}

/// DashboardPageView displays the dashboard with navigation to viewing classes, upcoming sessions, assignments, and progress.
class DashboardPageView extends StatefulWidget {
  const DashboardPageView({super.key});

  @override
  State<DashboardPageView> createState() => _DashboardPageViewState();
}

class _DashboardPageViewState extends State<DashboardPageView> {
  int _selectedIndex = 0;

  static const List<String> _titles = [
    'View Classes',
    'Upcoming Sessions',
    'Assignments',
    'Progress',
  ];

  static const List<IconData> _icons = [
    Icons.class_,
    Icons.schedule,
    Icons.assignment,
    Icons.bar_chart,
  ];

  static final List<Widget> _pages = [
    const Center(child: Text('Your enrolled classes will be shown here.')),
    const Center(child: Text('Upcoming sessions will be shown here.')),
    const Center(child: Text('Assignments will be shown here.')),
    const Center(child: Text('Progress will be shown here.')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[50], // Orange background for dashboard
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        backgroundColor: Colors.deepOrange, // Orange AppBar
        foregroundColor: Colors.white,
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        currentIndex: _selectedIndex,
        items: List.generate(_titles.length, (i) {
          return BottomNavigationBarItem(
            icon: Icon(_icons[i], color: _selectedIndex == i ? Colors.deepOrange : Colors.black),
            label: _titles[i],
          );
        }),
        selectedItemColor: Colors.deepOrange,
        unselectedItemColor: Colors.black,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(color: Colors.deepOrange),
        unselectedLabelStyle: const TextStyle(color: Colors.black),
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}

/// --- LESSON CONTENT MODULE PAGES ---
class LessonContentModule extends StatefulWidget {
  const LessonContentModule({super.key});

  @override
  State<LessonContentModule> createState() => _LessonContentModuleState();
}

class _LessonContentModuleState extends State<LessonContentModule> {
  int _selectedIndex = 0;

  static final List<_LessonTab> _tabs = [
    const _LessonTab(
      icon: Icons.ondemand_video,
      label: 'Video Lessons',
      page: VideoLessonsPage(),
    ),
    const _LessonTab(
      icon: Icons.picture_as_pdf,
      label: 'PDF/Docs/Slides',
      page: PdfDocsSlidesPage(),
    ),
    const _LessonTab(
      icon: Icons.video_call,
      label: 'Live Class',
      page: LiveClassPage(),
    ),
    const _LessonTab(
      icon: Icons.download,
      label: 'Resources',
      page: DownloadableResourcesPage(),
    ),
    const _LessonTab(
      icon: Icons.note,
      label: 'Class Notes',
      page: ClassNotesPage(),
    ),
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

class _LessonTab {
  final IconData icon;
  final String label;
  final Widget page;
  const _LessonTab({required this.icon, required this.label, required this.page});
}

// --- INDIVIDUAL PAGES ---
class VideoLessonsPage extends StatelessWidget {
  const VideoLessonsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final lessons = [
      {'title': 'Intro to Salvation', 'url': 'https://youtu.be/example_salvation_intro'},
      {'title': 'The Gospel of John - Overview', 'url': 'https://youtu.be/example_gospel_john'},
      {'title': 'Discipleship: Follow Jesus', 'url': 'https://youtu.be/example_discipleship'},
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: lessons.length,
      itemBuilder: (context, i) => Card(
        child: ListTile(
          leading: const Icon(Icons.play_circle_fill, size: 40),
          title: Text(lessons[i]['title']!),
          subtitle: const Text('Watch teaching'),
          trailing: IconButton(
            icon: const Icon(Icons.open_in_new),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Open video: ${lessons[i]['url']}')),
              );
            },
          ),
        ),
      ),
    );
  }
}

class PdfDocsSlidesPage extends StatelessWidget {
  const PdfDocsSlidesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final docs = [
      {'title': 'Sermon Notes - Week 1', 'desc': 'Understanding Salvation', 'file': 'sermon_week1.pdf'},
      {'title': 'Bible Study Guide - Romans', 'desc': 'Grace & Redemption', 'file': 'romans_study.pdf'},
      {'title': 'Devotional Plan - 4 Weeks', 'desc': 'Daily readings and prayers', 'file': 'devotional_4weeks.pdf'},
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: docs.length,
      itemBuilder: (context, i) => Card(
        child: ListTile(
          leading: const Icon(Icons.picture_as_pdf, size: 40, color: Colors.red),
          title: Text(docs[i]['title']!),
          subtitle: Text(docs[i]['desc']!),
          trailing: IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Download: ${docs[i]['file']}')),
              );
            },
          ),
        ),
      ),
    );
  }
}

class LiveClassPage extends StatelessWidget {
  const LiveClassPage({super.key});
  @override
  Widget build(BuildContext context) {
    final liveClass = {
      'title': 'Bible Study — Introduction to Salvation',
      'platform': 'Zoom',
      'time': '2025-10-30 19:00',
      'link': 'https://zoom.us/j/your_bible_study_link',
    };

    return Center(
      child: Card(
        margin: const EdgeInsets.all(32),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.video_call, size: 48, color: Colors.blue),
              const SizedBox(height: 12),
              Text(liveClass['title']!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text('Platform: ${liveClass['platform']}'),
              Text('Time: ${liveClass['time']}'),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.open_in_new),
                label: const Text('Join Live Study'),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Joining: ${liveClass['link']}')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DownloadableResourcesPage extends StatelessWidget {
  const DownloadableResourcesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final resources = [
      {'title': 'Memory Verses Pack', 'desc': 'Key verses on salvation', 'file': 'memory_verses.pdf'},
      {'title': 'Worship & Hymns', 'desc': 'Hymn sheet and chords', 'file': 'hymns_sheet.pdf'},
      {'title': 'Small Group Questions', 'desc': 'Discussion prompts', 'file': 'small_group_questions.pdf'},
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: resources.length,
      itemBuilder: (context, i) => Card(
        child: ListTile(
          leading: const Icon(Icons.download, size: 40, color: Colors.green),
          title: Text(resources[i]['title']!),
          subtitle: Text(resources[i]['desc']!),
          trailing: IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Download: ${resources[i]['file']}')),
              );
            },
          ),
        ),
      ),
    );
  }
}

class ClassNotesPage extends StatelessWidget {
  const ClassNotesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final notes = [
      {'title': 'Week 1: The Need for Salvation', 'content': 'Sin, separation, and the promise of redemption.'},
      {'title': 'Week 2: Christ\'s Work', 'content': 'Atonement, resurrection, and new life in Christ.'},
      {'title': 'Week 3: Living as a Disciple', 'content': 'Prayer, obedience, and community.'},
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: notes.length,
      itemBuilder: (context, i) => Card(
        child: ListTile(
          leading: const Icon(Icons.note, size: 40, color: Colors.orange),
          title: Text(notes[i]['title']!),
          subtitle: Text(notes[i]['content']!),
        ),
      ),
    );
  }
}

/// --- ASSIGNMENT & QUIZ MODULE PAGES ---
class AssignmentQuizModule extends StatefulWidget {
  final bool isInstructor;
  const AssignmentQuizModule({super.key, this.isInstructor = false});

  @override
  State<AssignmentQuizModule> createState() => _AssignmentQuizModuleState();
}

class _AssignmentQuizModuleState extends State<AssignmentQuizModule> {
  int _selectedIndex = 0;

  final List<Map<String, String>> _assignments = [
    {
      'title': 'Reflection: The Gospel',
      'desc': 'Write a one-page reflection on what salvation means to you.',
      'file': 'reflection_template.docx',
      'due': '2025-11-07',
    },
    {
      'title': 'Memory Verse Assignment',
      'desc': 'Memorize Romans 3:23-24 and submit a short audio recording.',
      'file': 'memory_verses.pdf',
      'due': '2025-11-14',
    },
  ];

  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String? _fileName;
  PlatformFile? _pickedFile;
  bool _isUploading = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _pickedFile = result.files.first;
        _fileName = _pickedFile!.name;
      });
    }
  }

  Future<void> _createAssignment() async {
    if (_titleController.text.trim().isEmpty ||
        _descController.text.trim().isEmpty ||
        _pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fill all fields and select a file.')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _assignments.insert(0, {
          'title': _titleController.text.trim(),
          'desc': _descController.text.trim(),
          'file': _fileName ?? '',
          'due': DateTime.now().add(const Duration(days: 7)).toString().substring(0, 10),
        });

        _isUploading = false;
        _titleController.clear();
        _descController.clear();
        _fileName = null;
        _pickedFile = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Assignment created and shared!')),
      );
    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    }
  }

  static final List<_AssignmentTab> _tabs = [
    const _AssignmentTab(
      icon: Icons.assignment_turned_in,
      label: 'Assignments',
    ),
    const _AssignmentTab(
      icon: Icons.timer,
      label: 'Time-based Quizzes',
    ),
    const _AssignmentTab(
      icon: Icons.grade,
      label: 'Grades & Feedback',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tabs[_selectedIndex].label),
      ),
      body: _selectedIndex == 0
          ? Column(
              children: [
                if (widget.isInstructor)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Create Assignment', style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _titleController,
                              decoration: const InputDecoration(labelText: 'Title'),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _descController,
                              decoration: const InputDecoration(labelText: 'Description'),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.upload_file),
                              label: const Text('Choose File'),
                              onPressed: _isUploading ? null : _pickFile,
                            ),
                            if (_fileName != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Text('Selected: $_fileName', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: _isUploading ? null : _createAssignment,
                              child: _isUploading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Text('Create Assignment'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _assignments.length,
                    itemBuilder: (context, i) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.assignment, size: 40),
                        title: Text(_assignments[i]['title']!),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_assignments[i]['desc']!),
                            Text('Due: ${_assignments[i]['due']}'),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.download),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Download: ${_assignments[i]['file']}')),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : _selectedIndex == 1
              ? const TimeBasedQuizPage()
              : const GradesFeedbackPage(),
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

class _AssignmentTab {
  final IconData icon;
  final String label;
  const _AssignmentTab({required this.icon, required this.label});
}

/// --- INDIVIDUAL ASSIGNMENT/QUIZ PAGES ---
class SubmitHomeworkPage extends StatefulWidget {
  const SubmitHomeworkPage({super.key});
  @override
  State<SubmitHomeworkPage> createState() => _SubmitHomeworkPageState();
}

class _SubmitHomeworkPageState extends State<SubmitHomeworkPage> {
  String? _fileName;
  PlatformFile? _pickedFile;
  bool _isUploading = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _pickedFile = result.files.first;
        _fileName = _pickedFile!.name;
      });
    }
  }

  Future<void> _submitFile() async {
    if (_pickedFile != null) {
      setState(() {
        _isUploading = true;
      });
      // Simulate upload delay
      await Future.delayed(const Duration(seconds: 2));
      setState(() {
        _isUploading = false;
        _fileName = null;
        _pickedFile = null;
      });
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File uploaded and submitted successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a file to submit.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton.icon(
            icon: const Icon(Icons.upload_file),
            label: const Text('Choose PDF or Word Document'),
            onPressed: _isUploading ? null : _pickFile,
          ),
          const SizedBox(height: 20),
          if (_fileName != null)
            Text(
              'Selected: $_fileName',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isUploading ? null : _submitFile,
            child: _isUploading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Submit Work'),
          ),
        ],
      ),
    );
  }
}

class TimeBasedQuizPage extends StatelessWidget {
  const TimeBasedQuizPage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.timer, size: 40, color: Colors.deepPurple),
            title: const Text('Algebra Quiz'),
            subtitle: const Text('Available: 2024-07-02, 10:00-10:30 AM'),
            trailing: ElevatedButton(
              child: const Text('Start'),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Quiz starting soon!')),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class GradesFeedbackPage extends StatelessWidget {
  const GradesFeedbackPage({super.key});
  @override
  Widget build(BuildContext context) {
    final feedbacks = [
      {
        'title': 'Math Homework 1',
        'grade': 'A',
        'feedback': 'Excellent work! Keep it up.',
      },
      {
        'title': 'Algebra Quiz',
        'grade': 'B+',
        'feedback': 'Good effort. Review chapter 2.',
      },
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: feedbacks.length,
      itemBuilder: (context, i) => Card(
        child: ListTile(
          leading: const Icon(Icons.grade, size: 40, color: Colors.green),
          title: Text(feedbacks[i]['title']!),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Grade: ${feedbacks[i]['grade']}'),
              Text('Feedback: ${feedbacks[i]['feedback']}'),
            ],
          ),
        ),
      ),
    );
  }
}

/// --- ATTENDANCE TRACKING MODULE PAGE ---
class AttendanceTrackingModule extends StatefulWidget {
  final String courseName;
  const AttendanceTrackingModule({super.key, required this.courseName});

  @override
  State<AttendanceTrackingModule> createState() => _AttendanceTrackingModuleState();
}

class _AttendanceTrackingModuleState extends State<AttendanceTrackingModule> {
  DateTime? _sessionStart;
  bool _sessionActive = false;
  final List<Map<String, dynamic>> _history = [];

  void _startSession() {
    setState(() {
      _sessionStart = DateTime.now();
      _sessionActive = true;
    });
  }

  void _endSession() {
    if (_sessionActive && _sessionStart != null) {
      final sessionEnd = DateTime.now();
      final sessionDuration = sessionEnd.difference(_sessionStart!);
      setState(() {
        _history.insert(0, {
          'date': _sessionStart!.toString().substring(0, 10),
          'duration': sessionDuration,
        });
        _sessionActive = false;
        _sessionStart = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Session ended. Time spent: ${_formatDuration(sessionDuration)}')),
      );
    }
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(d.inHours)}:${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}';
  }

  @override
  dispose() {
    if (_sessionActive) {
      _endSession();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Attendance: ${widget.courseName}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(
                _sessionActive ? Icons.timer : Icons.access_time,
                color: _sessionActive ? Colors.green : Colors.grey,
                size: 40,
              ),
              title: Text(_sessionActive ? 'Session Active' : 'Start Attendance'),
              subtitle: Text(_sessionActive
                  ? 'Timer is running. End session when you finish.'
                  : 'Tap to start tracking your attendance for this course.'),
              trailing: _sessionActive
                  ? IconButton(
                      icon: const Icon(Icons.stop, color: Colors.red),
                      onPressed: _endSession,
                    )
                  : ElevatedButton(
                      onPressed: _startSession,
                      child: const Text('Start Session'),
                    ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Attendance History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ..._history.map((h) => ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.blue),
                title: Text(h['date']),
                subtitle: Text('Session: ${_formatDuration(h['duration'])}'),
              )),
        ],
      ),
    );
  }
}

/// --- NOTIFICATION SYSTEM MODULE PAGE ---
class NotificationSystemModule extends StatelessWidget {
  const NotificationSystemModule({super.key});

  @override
  Widget build(BuildContext context) {
    // Simulated notifications
    final notifications = [
      {
        'title': 'Push Notification (Email)',
        'content': 'You have a new message in your email inbox.',
        'time': 'Just now',
        'icon': Icons.email,
        'color': Colors.blue,
      },
      {
        'title': 'Class Reminder',
        'content': 'Math class starts in 30 minutes.',
        'time': 'Today, 9:30 AM',
        'icon': Icons.alarm,
        'color': Colors.orange,
      },
      {
        'title': 'Deadline',
        'content': 'Assignment 2 due tomorrow.',
        'time': 'Yesterday',
        'icon': Icons.event_note,
        'color': Colors.red,
      },
      {
        'title': 'Marks Released',
        'content': 'Quiz 1 marks are now available.',
        'time': '2 days ago',
        'icon': Icons.grade,
        'color': Colors.green,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification System'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) => Card(
          child: ListTile(
            leading: Icon(
              notifications[i]['icon'] as IconData,
              color: notifications[i]['color'] as Color,
              size: 36,
            ),
            title: Text(notifications[i]['title'] as String),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notifications[i]['content'] as String),
                Text(
                  notifications[i]['time'] as String,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Opened: ${notifications[i]['title']}')),
              );
            },
          ),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _bioController = TextEditingController();
  final _aboutController = TextEditingController();
  String? _profileImagePath;
  bool _emailNotifications = true;
  bool _pushNotifications = true;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _profileImagePath = picked.path;
      });
    }
  }

  @override
  void dispose() {
    _bioController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundImage: _profileImagePath != null
                        ? Image.file(
                            File(_profileImagePath!),
                          ).image
                        : null,
                    child: _profileImagePath == null
                        ? const Icon(Icons.person, size: 48)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: IconButton(
                      icon: const Icon(Icons.camera_alt, color: Colors.blue),
                      onPressed: _pickImage,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Bio', style: TextStyle(fontWeight: FontWeight.bold)),
            TextField(
              controller: _bioController,
              decoration: const InputDecoration(
                hintText: 'Enter your bio',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            const Text('About', style: TextStyle(fontWeight: FontWeight.bold)),
            TextField(
              controller: _aboutController,
              decoration: const InputDecoration(
                hintText: 'Tell us about yourself',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            const Text('Notification Preferences', style: TextStyle(fontWeight: FontWeight.bold)),
            SwitchListTile(
              title: const Text('Email Notifications'),
              value: _emailNotifications,
              onChanged: (val) => setState(() => _emailNotifications = val),
            ),
            SwitchListTile(
              title: const Text('Push Notifications'),
              value: _pushNotifications,
              onChanged: (val) => setState(() => _pushNotifications = val),
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile updated!')),
                  );
                },
                child: const Text('Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple auth-state gate: shows Home when signed in, otherwise LoginPage.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        // Use MainScaffold to keep consistent app chrome; show LoginPage when not authenticated.
        return MainScaffold(child: user == null ? const LoginPage() : const HomePage());
      },
    );
  }
}
