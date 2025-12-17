// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class InstructorContentModule extends StatefulWidget {
  const InstructorContentModule({super.key});

  @override
  State<InstructorContentModule> createState() => _InstructorContentModuleState();
}

class _InstructorContentModuleState extends State<InstructorContentModule> {
  int _selectedIndex = 0;

  static final List<_InstructorContentTab> _tabs = [
    const _InstructorContentTab(icon: Icons.ondemand_video, label: 'Upload Video Lesson'),
    const _InstructorContentTab(icon: Icons.picture_as_pdf, label: 'Upload PDF/Docs/Slides'),
    const _InstructorContentTab(icon: Icons.video_call, label: 'Share Live Class Link'),
    const _InstructorContentTab(icon: Icons.download, label: 'Upload Resource'),
    const _InstructorContentTab(icon: Icons.note, label: 'Update Notes/Recaps'),
    const _InstructorContentTab(icon: Icons.update, label: 'All Uploaded Content'),
  ];

  // Simulated uploaded content list
  final List<Map<String, String>> _uploadedContent = [];

  // Controllers for form fields
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _linkController = TextEditingController();
  String? _fileName;
  PlatformFile? _pickedFile;
  bool _isUploading = false;

  Future<void> _pickFile(List<String> allowedExtensions) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _pickedFile = result.files.first;
        _fileName = _pickedFile!.name;
      });
    }
  }

  Future<void> _uploadContent(String type) async {
    if ((_titleController.text.trim().isEmpty && type != 'Live') ||
        (_descController.text.trim().isEmpty && type != 'Live') ||
        ((type == 'Video' || type == 'PDF' || type == 'Resource') && _pickedFile == null) ||
        (type == 'Live' && _linkController.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields.')),
      );
      return;
    }
    setState(() {
      _isUploading = true;
    });
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _uploadedContent.insert(0, {
        'type': type,
        'title': type == 'Live' ? _linkController.text.trim() : _titleController.text.trim(),
        'desc': type == 'Live' ? 'Live class link' : _descController.text.trim(),
        'file': _fileName ?? '',
        'date': DateTime.now().toString().substring(0, 16),
        'link': type == 'Live' ? _linkController.text.trim() : '',
      });
      _isUploading = false;
      _titleController.clear();
      _descController.clear();
      _linkController.clear();
      _fileName = null;
      _pickedFile = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$type uploaded!')),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedTab = _tabs[_selectedIndex];
    return Scaffold(
      appBar: AppBar(
        title: Text(selectedTab.label),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _selectedIndex == 0
            ? _buildUploadForm('Video', ['mp4', 'mov', 'avi'])
            : _selectedIndex == 1
                ? _buildUploadForm('PDF', ['pdf', 'doc', 'docx', 'ppt'])
                : _selectedIndex == 2
                    ? _buildLiveClassForm()
                    : _selectedIndex == 3
                        ? _buildUploadForm('Resource', ['zip', 'pdf', 'doc', 'docx', 'ppt', 'mp4'])
                        : _selectedIndex == 4
                            ? _buildNotesForm()
                            : _buildAllUploads(),
      ),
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

  Widget _buildUploadForm(String type, List<String> allowedExtensions) {
    return SingleChildScrollView(
      child: Column(
        children: [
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
            label: Text('Choose File (${allowedExtensions.join(', ')})'),
            onPressed: _isUploading ? null : () => _pickFile(allowedExtensions),
          ),
          if (_fileName != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text('Selected: $_fileName', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _isUploading ? null : () => _uploadContent(type),
            child: _isUploading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text('Upload $type'),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveClassForm() {
    return SingleChildScrollView(
      child: Column(
        children: [
          TextField(
            controller: _linkController,
            decoration: const InputDecoration(labelText: 'Live Class Link (Zoom/Meet)'),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _isUploading ? null : () => _uploadContent('Live'),
            child: _isUploading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Share Live Class Link'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesForm() {
    return SingleChildScrollView(
      child: Column(
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Note Title'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _descController,
            decoration: const InputDecoration(labelText: 'Note Content'),
            maxLines: 4,
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _isUploading ? null : () => _uploadContent('Note'),
            child: _isUploading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Update Notes'),
          ),
        ],
      ),
    );
  }

  Widget _buildAllUploads() {
    return _uploadedContent.isEmpty
        ? const Center(child: Text('No content uploaded yet.'))
        : ListView.builder(
            itemCount: _uploadedContent.length,
            itemBuilder: (context, i) => Card(
              child: ListTile(
                leading: Icon(_iconForType(_uploadedContent[i]['type'] ?? ''), size: 36),
                title: Text(_uploadedContent[i]['title'] ?? ''),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_uploadedContent[i]['desc'] ?? ''),
                    Text(_uploadedContent[i]['date'] ?? ''),
                  ],
                ),
                trailing: (_uploadedContent[i]['file']?.isNotEmpty ?? false)
                    ? IconButton(
                        icon: const Icon(Icons.download),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Download: ${_uploadedContent[i]['file']}')),
                          );
                        },
                      )
                    : (_uploadedContent[i]['link']?.isNotEmpty ?? false)
                        ? IconButton(
                            icon: const Icon(Icons.open_in_new),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Open link: ${_uploadedContent[i]['link']}')),
                              );
                            },
                          )
                        : null,
              ),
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
}

class _InstructorContentTab {
  final IconData icon;
  final String label;
  const _InstructorContentTab({required this.icon, required this.label});
}