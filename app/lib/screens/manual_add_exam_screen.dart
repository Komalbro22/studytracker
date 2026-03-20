import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../theme.dart';
import '../providers/exam_provider.dart';
import '../models/index.dart';

class ManualAddExamScreen extends StatefulWidget {
  const ManualAddExamScreen({super.key});

  @override
  State<ManualAddExamScreen> createState() => _ManualAddExamScreenState();
}

class _ManualAddExamScreenState extends State<ManualAddExamScreen> {
  int _currentStep = 0;
  
  // Step 1: Info
  final _nameController = TextEditingController();
  DateTime? _selectedDate;
  
  // Step 2-4: Hierarchy
  List<_SubjectDraft> _subjects = [];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _addSubject() {
    setState(() {
      _subjects.add(_SubjectDraft(name: '', color: AppTheme.primary));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('New Exam', style: TextStyle(fontFamily: 'DM Sans', fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (_currentStep == 2)
            TextButton(
              onPressed: _handleSave,
              child: const Text('Save Exam', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: Column(
        children: [
          _buildProgressIndicator(),
          Expanded(
            child: IndexedStack(
              index: _currentStep,
              children: [
                _buildInfoStep(),
                _buildSubjectsStep(),
                _buildHierarchyStep(),
              ],
            ),
          ),
          _buildBottomNav(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: List.generate(3, (index) {
          final isActive = index <= _currentStep;
          return Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isActive ? AppTheme.primary : AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildInfoStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Basic Information', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 32),
          _buildLabel('Exam Name'),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(hintText: 'e.g. 12th Board, University Finals'),
          ),
          const SizedBox(height: 24),
          _buildLabel('Target Exam Date'),
          InkWell(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime.now().add(const Duration(days: 90)),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
              );
              if (date != null) setState(() => _selectedDate = date);
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.surfaceElevated),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedDate != null ? DateFormat('MMMM d, y').format(_selectedDate!) : 'Select Date',
                    style: TextStyle(color: _selectedDate != null ? Colors.white : AppTheme.textSecondary),
                  ),
                  const Icon(Icons.calendar_today_rounded, color: AppTheme.primary, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectsStep() {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _subjects.length + 1,
      itemBuilder: (context, index) {
        if (index == _subjects.length) {
          return OutlinedButton.icon(
            onPressed: _addSubject,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Subject'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: AppTheme.primary, width: 1),
            ),
          );
        }
        
        final sub = _subjects[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.surfaceElevated),
          ),
          child: Row(
            children: [
              Container(width: 12, height: 40, decoration: BoxDecoration(color: sub.color, borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  onChanged: (val) => sub.name = val,
                  decoration: const InputDecoration(hintText: 'Subject Name', border: InputBorder.none, filled: false),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _subjects.removeAt(index)),
                icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.warning),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHierarchyStep() {
    if (_subjects.isEmpty) {
      return const Center(child: Text('No subjects added.', style: TextStyle(color: AppTheme.textSecondary)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _subjects.length,
      itemBuilder: (context, sIdx) {
        final sub = _subjects[sIdx];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sub.name.isEmpty ? 'Untitled Subject' : sub.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primary)),
            const SizedBox(height: 16),
            ...sub.chapters.map((chap) => _buildChapterRow(sub, chap)).toList(),
            TextButton.icon(
              onPressed: () => setState(() => sub.chapters.add(_ChapterDraft(name: ''))),
              icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
              label: const Text('Add Chapter'),
            ),
            const Divider(height: 40, color: Colors.white10),
          ],
        );
      },
    );
  }

  Widget _buildChapterRow(_SubjectDraft sub, _ChapterDraft chap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.only(left: 12),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: AppTheme.surfaceElevated, width: 2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (val) => chap.name = val,
                  decoration: const InputDecoration(hintText: 'Chapter Name', border: InputBorder.none, filled: false, isDense: true),
                ),
              ),
              IconButton(onPressed: () => setState(() => sub.chapters.remove(chap)), icon: const Icon(Icons.close_rounded, size: 16)),
            ],
          ),
          ...chap.topics.map((top) => _buildTopicRow(chap, top)).toList(),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => chap.topics.add(_TopicDraft(name: ''))),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Add Topic', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicRow(_ChapterDraft chap, _TopicDraft top) {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Row(
        children: [
          const Icon(Icons.radio_button_unchecked_rounded, size: 14, color: AppTheme.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              onChanged: (val) => top.name = val,
              decoration: const InputDecoration(hintText: 'Topic Name', border: InputBorder.none, filled: false, isDense: true),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          IconButton(onPressed: () => setState(() => chap.topics.remove(top)), icon: const Icon(Icons.close_rounded, size: 14)),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(color: AppTheme.surface, border: Border(top: BorderSide(color: Colors.white10))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            TextButton(
              onPressed: () => setState(() => _currentStep--),
              child: const Text('Back'),
            )
          else
            const SizedBox.shrink(),
          
          ElevatedButton(
            onPressed: () {
              if (_currentStep < 2) {
                setState(() => _currentStep++);
              } else {
                _handleSave();
              }
            },
            child: Text(_currentStep == 2 ? 'Finish & Save' : 'Continue →'),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textSecondary)),
    );
  }

  Future<void> _handleSave() async {
    if (_nameController.text.isEmpty || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name and Date are required.')));
      setState(() => _currentStep = 0);
      return;
    }

    final examProv = context.read<ExamProvider>();
    
    try {
      final exam = await examProv.createExam(
        name: _nameController.text.trim(),
        examDate: _selectedDate!,
      );

      for (var sDraft in _subjects) {
        final sub = await examProv.addSubject(examId: exam.id, name: sDraft.name);
        for (var cDraft in sDraft.chapters) {
          final chap = await examProv.addChapter(subjectId: sub.id, examId: exam.id, name: cDraft.name);
          for (var tDraft in cDraft.topics) {
            await examProv.addTopic(chapterId: chap.id, subjectId: sub.id, examId: exam.id, name: tDraft.name);
          }
        }
      }

      if (mounted) {
        context.go('/home');
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exam created successfully! ✨'), backgroundColor: AppTheme.accent));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.warning));
    }
  }
}

class _SubjectDraft {
  String name;
  Color color;
  List<_ChapterDraft> chapters = [];
  _SubjectDraft({required this.name, required this.color});
}

class _ChapterDraft {
  String name;
  List<_TopicDraft> topics = [];
  _ChapterDraft({required this.name});
}

class _TopicDraft {
  String name;
  _TopicDraft({required this.name});
}
