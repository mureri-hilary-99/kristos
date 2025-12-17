import 'package:flutter/material.dart';

// --- Models ---
class LessonContent {
  final String id;
  final String title;
  final String description;
  final String type; // e.g. 'Video', 'PDF', 'Live', 'Resource', 'Note'
  final String url; // link to content or resource
  final DateTime uploadDate;
  final String uploadedBy; // instructor/admin name

  LessonContent({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.url,
    required this.uploadDate,
    required this.uploadedBy,
  });
}

// Simulated backend for lesson content (admin/instructor can update this list)
class LessonContentStore {
  static final List<LessonContent> _allContent = [
    LessonContent(
      id: 'vid1',
      title: 'Intro to Flutter',
      description: 'A video introduction to Flutter development.',
      type: 'Video',
      url: 'https://youtu.be/fq4N0hgOWzU',
      uploadDate: DateTime(2024, 7, 1, 10, 0),
      uploadedBy: 'Dr. Alice Smith',
    ),
    LessonContent(
      id: 'pdf1',
      title: 'Week 1 Slides',
      description: 'PDF slides for week 1.',
      type: 'PDF',
      url: 'https://example.com/week1.pdf',
      uploadDate: DateTime(2024, 7, 2, 9, 0),
      uploadedBy: 'Dr. Bob Lee',
    ),
    LessonContent(
      id: 'live1',
      title: 'Live Class: Calculus II',
      description: 'Join the live session on Calculus II.',
      type: 'Live',
      url: 'https://zoom.us/j/123456789',
      uploadDate: DateTime(2024, 7, 3, 14, 0),
      uploadedBy: 'Dr. Bob Lee',
    ),
    LessonContent(
      id: 'res1',
      title: 'Sample Code',
      description: 'Download the sample Flutter project.',
      type: 'Resource',
      url: 'https://example.com/flutter_code.zip',
      uploadDate: DateTime(2024, 7, 4, 8, 0),
      uploadedBy: 'Dr. Alice Smith',
    ),
    LessonContent(
      id: 'note1',
      title: 'Week 1 Recap',
      description: 'Summary and notes for week 1.',
      type: 'Note',
      url: '',
      uploadDate: DateTime(2024, 7, 5, 17, 0),
      uploadedBy: 'Dr. Alice Smith',
    ),
  ];

  static List<LessonContent> getContentByType(String type) {
    return _allContent
        .where((c) => c.type.toLowerCase() == type.toLowerCase())
        .toList()
      ..sort((a, b) => b.uploadDate.compareTo(a.uploadDate));
  }

  static List<LessonContent> getAllContent() {
    return List.from(_allContent)..sort((a, b) => b.uploadDate.compareTo(a.uploadDate));
  }
}

// Define the _LessonTab class
class _LessonTab {
  final IconData icon;
  final String label;
  final String type;
  const _LessonTab({required this.icon, required this.label, required this.type});
}

// Add this new tab for submissions
class SubmitWorkTab extends StatelessWidget {
  const SubmitWorkTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton.icon(
        icon: const Icon(Icons.upload_file),
        label: const Text('Submit PDF or Word Document'),
        onPressed: () async {
          // In a real app, use a file picker package like file_picker
          // For demo, just show a dialog
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Submit Work'),
              content: const Text('File picker integration goes here.\n(Allow PDF or Word upload from phone)'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Work submitted! (Demo)')),
                    );
                  },
                  child: const Text('Submit'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// --- Lesson Content Module ---
class LessonContentModule extends StatefulWidget {
  const LessonContentModule({super.key});

  @override
  State<LessonContentModule> createState() => _LessonContentModuleState();
}

class _LessonContentModuleState extends State<LessonContentModule> {
  late final List<_LessonTab> _tabs;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabs = [
      const _LessonTab(icon: Icons.ondemand_video, label: 'Video Lessons', type: 'Video'),
      const _LessonTab(icon: Icons.picture_as_pdf, label: 'PDF/Docs/Slides', type: 'PDF'),
      const _LessonTab(icon: Icons.video_call, label: 'Live Classes', type: 'Live'),
      const _LessonTab(icon: Icons.download, label: 'Resources', type: 'Resource'),
      const _LessonTab(icon: Icons.note, label: 'Notes & Recaps', type: 'Note'),
      const _LessonTab(icon: Icons.upload_file, label: 'Submit Work', type: 'Submit'),
      const _LessonTab(icon: Icons.update, label: 'All Updates', type: 'All'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final selectedTab = _tabs[_selectedIndex];

    Widget body;
    if (selectedTab.type == 'Submit') {
      body = const SubmitWorkTab();
    } else {
      final List<LessonContent> contentList = selectedTab.type == 'All'
          ? LessonContentStore.getAllContent()
          : LessonContentStore.getContentByType(selectedTab.type);

      body = contentList.isEmpty
          ? const Center(child: Text('No content available yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: contentList.length,
              itemBuilder: (context, i) {
                final content = contentList[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading: Icon(_iconForType(content.type), size: 36),
                    title: Text(content.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(content.description),
                        const SizedBox(height: 4),
                        Text('By: ${content.uploadedBy}'),
                        Text('Uploaded: ${content.uploadDate.toLocal().toString().split('.')[0]}'),
                      ],
                    ),
                    trailing: _actionButton(context, content),
                  ),
                );
              },
            );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(selectedTab.label),
      ),
      body: body,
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

  IconData _iconForType(String type) {
    switch (type.toLowerCase()) {
      case 'video':
        return Icons.ondemand_video;
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'live':
        return Icons.video_call;
      case 'resource':
        return Icons.download;
      case 'note':
        return Icons.note;
      default:
        return Icons.update;
    }
  }

  Widget? _actionButton(BuildContext context, LessonContent content) {
    if (content.type == 'Video' || content.type == 'Live') {
      return IconButton(
        icon: const Icon(Icons.open_in_new),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Open link: ${content.url}')),
          );
        },
      );
    } else if (content.type == 'PDF' || content.type == 'Resource') {
      return IconButton(
        icon: const Icon(Icons.download),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Download: ${content.url}')),
          );
        },
      );
    } else if (content.type == 'Note') {
      return null;
    }
    return null;
  }
}