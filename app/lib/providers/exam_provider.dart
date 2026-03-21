import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/index.dart';
import '../services/exam_service.dart';

class ExamProvider extends ChangeNotifier {
  final ExamService _examService = ExamService();

  List<Exam> _exams = [];
  Exam? _selectedExam;
  List<Subject> _subjects = [];
  Map<String, List<Chapter>> _chaptersBySubject = {};
  Map<String, List<Topic>> _topicsByChapter = {};
  Map<String, int> _atRiskCounts = {};
  bool _isLoading = false;

  List<Exam> get exams => _exams;
  Exam? get selectedExam => _selectedExam;
  List<Subject> get subjects => _subjects;
  Map<String, List<Chapter>> get chaptersBySubject => _chaptersBySubject;
  Map<String, List<Topic>> get topicsByChapter => _topicsByChapter;
  Map<String, int> get atRiskCounts => _atRiskCounts;
  bool get isLoading => _isLoading;

  Future<void> fetchExams() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await Supabase.instance.client
          .from('exams')
          .select('*, subjects(*)')
          .eq('is_active', true)
          .order('exam_date', ascending: true);

      _exams = (response as List).map((json) => Exam.fromJson(json)).toList();

      if (response.isNotEmpty) {
        final firstExamSubjects = response.first['subjects'] as List?;
        if (firstExamSubjects != null) {
          _subjects = firstExamSubjects.map((s) => Subject.fromJson(s)).toList();
        } else {
          _subjects = [];
        }
        
        if (_selectedExam == null && _exams.isNotEmpty) {
           _selectedExam = _exams.first;
        }
      } else {
        _subjects = [];
      }
    } catch (e) {
      debugPrint('Error fetching exams: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectExam(String examId) async {
    _selectedExam = _exams.firstWhere((e) => e.id == examId, orElse: () => _selectedExam!);
    await fetchSubjectsForExam(examId);
    notifyListeners();
  }

  Future<void> fetchSubjectsForExam(String examId) async {
    try {
      _subjects = await _examService.fetchSubjects(examId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching subjects: $e');
    }
  }

  Future<void> fetchChaptersForSubject(String subjectId) async {
    try {
      final response = await Supabase.instance.client
          .from('chapters')
          .select('*, topics(*)')
          .eq('subject_id', subjectId)
          .order('display_order', ascending: true);

      final chapters = (response as List).map((json) {
        final chapter = Chapter.fromJson(json);
        final topicsList = json['topics'] as List?;
        if (topicsList != null) {
          _topicsByChapter[chapter.id] = topicsList.map((t) => Topic.fromJson(t)).toList();
        }
        return chapter;
      }).toList();

      _chaptersBySubject[subjectId] = chapters;
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching chapters: $e');
    }
  }

  Future<void> fetchTopicsForChapter(String chapterId) async {
    try {
      final topics = await _examService.fetchTopics(chapterId);
      _topicsByChapter[chapterId] = topics;
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching topics: $e');
    }
  }

  Future<Exam> createExam({
    required String name,
    required DateTime examDate,
    int targetRevisions = 2,
    String? templateId,
  }) async {
    final newExam = await _examService.createExam(
      name: name,
      examDate: examDate,
      targetRevisions: targetRevisions,
      templateId: templateId,
    );
    _exams.insert(0, newExam);
    notifyListeners();
    return newExam;
  }

  Future<Subject> addSubject({
    required String examId,
    required String name,
    String colorHex = '#6C63FF',
    double weightage = 0,
  }) async {
    final sub = await _examService.createSubject(
      examId: examId,
      name: name,
      colorHex: colorHex,
      weightage: weightage,
    );
    _subjects.add(sub);
    notifyListeners();
    return sub;
  }

  Future<Chapter> addChapter({
    required String subjectId,
    required String examId,
    required String name,
    double weightage = 0,
  }) async {
    final chap = await _examService.createChapter(
      subjectId: subjectId,
      examId: examId,
      name: name,
      weightage: weightage,
    );
    if (_chaptersBySubject.containsKey(subjectId)) {
      _chaptersBySubject[subjectId]!.add(chap);
    } else {
      _chaptersBySubject[subjectId] = [chap];
    }
    notifyListeners();
    return chap;
  }

  Future<Topic> addTopic({
    required String chapterId,
    required String subjectId,
    required String examId,
    required String name,
    double weightage = 0,
    int priority = 2,
    int estimatedMinutes = 45,
  }) async {
    final topic = await _examService.createTopic(
      chapterId: chapterId,
      subjectId: subjectId,
      examId: examId,
      name: name,
      weightage: weightage,
      priority: priority,
      estimatedMinutes: estimatedMinutes,
    );
    if (_topicsByChapter.containsKey(chapterId)) {
      _topicsByChapter[chapterId]!.add(topic);
    } else {
      _topicsByChapter[chapterId] = [topic];
    }
    notifyListeners();
    return topic;
  }

  Future<void> deleteExam(String examId) async {
    await _examService.deleteExam(examId);
    _exams.removeWhere((e) => e.id == examId);
    if (_selectedExam?.id == examId) _selectedExam = null;
    notifyListeners();
  }

  Future<Exam> applyTemplate({
    required String templateId,
    required String examName,
    required DateTime examDate,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final newExam = await _examService.applyTemplate(
        templateId: templateId,
        examName: examName,
        examDate: examDate,
      );
      _exams.insert(0, newExam);
      return newExam;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
