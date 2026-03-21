import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/ai_planner_service.dart';

class PlanProvider extends ChangeNotifier {
  final AiPlannerService _aiPlannerService = AiPlannerService();

  DailyPlan? _todaysPlan;
  List<DailyPlanItem> _planItems = [];
  bool _isGenerating = false;
  bool _isLoading = false;
  String? _errorMessage;

  DailyPlan? get todaysPlan => _todaysPlan;
  List<DailyPlanItem> get planItems => _planItems;
  bool get isGenerating => _isGenerating;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get completedCount => _planItems.where((i) => i.isCompleted).length;
  int get totalCount => _planItems.length;
  double get completionRate => totalCount > 0 ? (completedCount / totalCount) : 0.0;

  Future<void> loadOrGeneratePlan() async {
    final today = DateTime.now();
    await fetchPlanForDate(today);
  }

  Future<void> fetchPlanForDate(DateTime date) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final dateStr = date.toIso8601String().substring(0, 10);
      final todayStr = DateTime.now().toIso8601String().substring(0, 10);
      
      DailyPlan? fetchedPlan = await _aiPlannerService.fetchPlanByDate(dateStr);
      
      // Only auto-generate if it's today's date
      if (fetchedPlan == null && dateStr == todayStr) {
        _isGenerating = true;
        notifyListeners();
        fetchedPlan = await _aiPlannerService.generateDailyPlan();
      }

      if (fetchedPlan != null) {
        _planItems = await _aiPlannerService.fetchPlanItems(fetchedPlan.id);
        if (dateStr == todayStr) _todaysPlan = fetchedPlan;
      } else {
        _planItems = [];
        if (dateStr == todayStr) _todaysPlan = null;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      _isGenerating = false;
      notifyListeners();
    }
  }

  Future<void> generateFreshPlan() async {
    _isGenerating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _todaysPlan = await _aiPlannerService.generateDailyPlan();
      if (_todaysPlan != null) {
        _planItems = await _aiPlannerService.fetchPlanItems(_todaysPlan!.id);
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  Future<void> completePlanItem(String planItemId, String topicId, String examId) async {
    // Note: SessionService usually calls topic completion.
    // This is a direct shortcut if needed.
    // For now, let's assume UI updates this after some service call.
    final index = _planItems.indexWhere((i) => i.id == planItemId);
    if (index != -1) {
      _planItems[index] = _planItems[index].copyWith(
        isCompleted: true,
        completedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  Future<void> reschedulePlan() async {
    _isGenerating = true;
    notifyListeners();
    try {
      _todaysPlan = await _aiPlannerService.reschedulePlan();
      _planItems = await _aiPlannerService.fetchPlanItems(_todaysPlan!.id);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }
}
