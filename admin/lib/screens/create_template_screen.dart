import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/admin_provider.dart';
import '../theme.dart';

class CreateTemplateScreen extends StatefulWidget {
  const CreateTemplateScreen({super.key});

  @override
  State<CreateTemplateScreen> createState() => _CreateTemplateScreenState();
}

class _CreateTemplateScreenState extends State<CreateTemplateScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  String _category = 'CA';
  bool _isFeatured = false;

  final List<Map<String, dynamic>> _subjects = [];

  void _addSubject() {
    setState(() {
      _subjects.add({
        'name': 'New Subject',
        'chapters': [],
      });
    });
  }

  void _addChapter(int subjectIndex) {
    setState(() {
      _subjects[subjectIndex]['chapters'].add({
        'name': 'New Chapter',
        'topics': [],
      });
    });
  }

  void _addTopic(int subjectIndex, int chapterIndex) {
    setState(() {
      _subjects[subjectIndex]['chapters'][chapterIndex]['topics'].add({
        'name': 'New Topic',
        'estimated_minutes': '45',
        'priority': 2,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Create Official Template'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            // Basic Info
            _buildCard('Template Information', [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Template Name (e.g. CA Final Group 1)'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _category,
                items: ['CA', 'UPSC', 'NEET', 'JEE', 'CMA', 'CS', 'Custom'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _category = v!),
                decoration: const InputDecoration(labelText: 'Exam Category'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description (optional)'),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Mark as Featured', style: TextStyle(color: Colors.white)),
                  const Spacer(),
                  Switch(value: _isFeatured, activeColor: AppTheme.primary, onChanged: (v) => setState(() => _isFeatured = v)),
                ],
              ),
            ]),

            const SizedBox(height: 32),

            // Subjects
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Subjects & Structure', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                ElevatedButton.icon(onPressed: _addSubject, icon: const Icon(Icons.add), label: const Text('Add Subject')),
              ],
            ),
            const SizedBox(height: 16),
            ..._subjects.asMap().entries.map((entry) => _buildSubjectRow(entry.key, entry.value)),

            const SizedBox(height: 64),
            
            // Actions
            SizedBox(
              width: 300,
              height: 56,
              child: ElevatedButton(
                onPressed: _publish,
                child: const Text('Publish Template', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppTheme.sidebar, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.surfaceElevated)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSubjectRow(int index, Map<String, dynamic> subject) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => subject['name'] = v,
                  controller: TextEditingController(text: subject['name']),
                  decoration: const InputDecoration(hintText: 'Subject Name', isDense: true),
                ),
              ),
              IconButton(icon: const Icon(Icons.add_circle_outline, color: AppTheme.accent), onPressed: () => _addChapter(index), tooltip: 'Add Chapter'),
              IconButton(icon: const Icon(Icons.delete_outline, color: AppTheme.warning), onPressed: () => setState(() => _subjects.removeAt(index)), tooltip: 'Remove Subject'),
            ],
          ),
          const SizedBox(height: 8),
          ...((subject['chapters'] as List).asMap().entries.map((cEntry) => _buildChapterRow(index, cEntry.key, cEntry.value))),
        ],
      ),
    );
  }

  Widget _buildChapterRow(int subIndex, int chapIndex, Map<String, dynamic> chapter) {
    return Container(
      margin: const EdgeInsets.only(left: 32, bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppTheme.sidebar, borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => chapter['name'] = v,
                  controller: TextEditingController(text: chapter['name']),
                  decoration: const InputDecoration(hintText: 'Chapter Name', isDense: true),
                ),
              ),
              IconButton(icon: const Icon(Icons.add_task, color: AppTheme.primary, size: 20), onPressed: () => _addTopic(subIndex, chapIndex), tooltip: 'Add Topic'),
              IconButton(icon: const Icon(Icons.remove_circle_outline, size: 18), onPressed: () => setState(() => (subjectIndex) => _subjects[subIndex]['chapters'].removeAt(chapIndex)), tooltip: 'Remove Chapter'),
            ],
          ),
          ...((chapter['topics'] as List).asMap().entries.map((tEntry) => _buildTopicRow(subIndex, chapIndex, tEntry.key, tEntry.value))),
        ],
      ),
    );
  }

  Widget _buildTopicRow(int subIndex, int chapIndex, int topicIndex, Map<String, dynamic> topic) {
    return Padding(
      padding: const EdgeInsets.only(left: 32, top: 4),
      child: Row(
        children: [
          Expanded(child: TextField(onChanged: (v) => topic['name'] = v, controller: TextEditingController(text: topic['name']), decoration: const InputDecoration(hintText: 'Topic Name', isDense: true, contentPadding: EdgeInsets.all(8)))),
          const SizedBox(width: 8),
          SizedBox(width: 60, child: TextField(onChanged: (v) => topic['estimated_minutes'] = v, controller: TextEditingController(text: topic['estimated_minutes']), decoration: const InputDecoration(hintText: 'Mins', isDense: true), keyboardType: TextInputType.number)),
          IconButton(icon: const Icon(Icons.close, size: 16), onPressed: () => setState(() => _subjects[subIndex]['chapters'][chapIndex]['topics'].removeAt(topicIndex))),
        ],
      ),
    );
  }

  void _publish() async {
    if (_nameController.text.isEmpty || _subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name and at least one subject required')));
      return;
    }

    try {
      await context.read<AdminProvider>().createOfficialTemplate(
        name: _nameController.text,
        category: _category,
        description: _descController.text,
        isFeatured: _isFeatured,
        subjects: _subjects,
      );
      if (mounted) {
        context.go('/templates');
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Template Published successfully!')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error publishing: $e')));
    }
  }
}
