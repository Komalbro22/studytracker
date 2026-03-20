import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/template_service.dart';

class TemplateProvider extends ChangeNotifier {
  final TemplateService _templateService = TemplateService();

  List<Template> _officialTemplates = [];
  List<Template> _communityTemplates = [];
  List<Template> _myTemplates = [];
  List<Template> _searchResults = [];
  bool _isLoading = false;

  List<Template> get officialTemplates => _officialTemplates;
  List<Template> get communityTemplates => _communityTemplates;
  List<Template> get myTemplates => _myTemplates;
  List<Template> get searchResults => _searchResults;
  bool get isLoading => _isLoading;

  Future<void> fetchAllTemplates() async {
    _isLoading = true;
    notifyListeners();
    try {
      _officialTemplates = await _templateService.fetchOfficialTemplates();
      _communityTemplates = await _templateService.fetchCommunityTemplates();
      _myTemplates = await _templateService.fetchMyTemplates();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchTemplates(String query) async {
    _isLoading = true;
    notifyListeners();
    try {
      if (query.isEmpty) {
        _searchResults = [];
      } else {
        _searchResults = await _templateService.searchTemplates(query);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleTemplateVisibility(String templateId, bool isPublic) async {
    final updated = await _templateService.togglePublic(templateId, isPublic);
    final index = _myTemplates.indexWhere((t) => t.id == templateId);
    if (index != -1) {
      _myTemplates[index] = updated;
      notifyListeners();
    }
  }

  Future<void> createTemplateFromExam({
    required String examId,
    required String name,
    required String examCategory,
    bool isPublic = false,
  }) async {
    final t = await _templateService.createTemplateFromExam(
      examId: examId,
      name: name,
      examCategory: examCategory,
      isPublic: isPublic,
    );
    _myTemplates.insert(0, t);
    notifyListeners();
  }
}
