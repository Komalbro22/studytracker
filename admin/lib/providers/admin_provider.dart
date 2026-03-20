import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/admin_service.dart';

class AdminProvider extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  List<Template> _templates = [];
  List<Profile> _users = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<Template> get templates => _templates;
  List<Profile> get users => _users;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // ── TEMPLATES ──

  Future<void> filterTemplates(String status, {String? query}) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      _templates = await _adminService.fetchTemplates(status: status, query: query);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> approveTemplate(String id) async {
    try {
      await _adminService.approveTemplate(id);
      _templates = _templates.map((t) => t.id == id ? t.copyWith(status: 'published') : t).toList();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> rejectTemplate(String id, String reason) async {
    try {
      await _adminService.rejectTemplate(id, reason);
      _templates = _templates.map((t) => t.id == id ? t.copyWith(status: 'rejected') : t).toList();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> featureTemplate(String id, bool featured) async {
    try {
      await _adminService.featureTemplate(id, featured);
      _templates = _templates.map((t) => t.id == id ? t.copyWith(isFeatured: featured) : t).toList();
      notifyListeners();
    } catch (e) {
       _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteTemplate(String id) async {
    try {
      await _adminService.deleteTemplate(id);
      _templates.removeWhere((t) => t.id == id);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> createOfficialTemplate({
    required String name,
    required String category,
    required String description,
    required List<Map<String, dynamic>> subjects,
    bool isFeatured = false,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _adminService.createOfficialTemplate(
        name: name,
        category: category,
        description: description,
        subjects: subjects,
        isFeatured: isFeatured,
      );
      await filterTemplates('official');
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── USERS ──

  Future<void> searchUsers(String query, {String? status}) async {
    _isLoading = true;
    notifyListeners();
    try {
      _users = await _adminService.fetchUsers(query: query, status: status);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleAdmin(String userId, bool isAdmin) async {
    try {
      await _adminService.toggleAdmin(userId, isAdmin);
      _users = _users.map((u) => u.id == userId ? u.copyWith(isAdmin: isAdmin) : u).toList();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      await _adminService.deleteUser(userId);
      _users.removeWhere((u) => u.id == userId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
