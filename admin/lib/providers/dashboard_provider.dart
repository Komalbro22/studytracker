import 'package:flutter/material.dart';
import '../services/admin_service.dart';

class DashboardProvider extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  Map<String, dynamic> _stats = {};
  List<Map<String, dynamic>> _recentActivity = [];
  bool _isLoading = false;
  String _errorMessage = '';

  Map<String, dynamic> get stats => _stats;
  List<Map<String, dynamic>> get recentActivity => _recentActivity;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> fetchDashboardStats() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final results = await Future.wait([
        _adminService.fetchStats(),
        _adminService.fetchRecentActivity(),
      ]);
      
      _stats = results[0] as Map<String, dynamic>;
      _recentActivity = List<Map<String, dynamic>>.from(results[1] as List);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => fetchDashboardStats();
}
