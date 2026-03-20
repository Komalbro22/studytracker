import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile.dart';

class AdminAuthProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  Profile? _adminProfile;
  bool _isLoading = false;
  String? _errorMessage;

  Profile? get adminProfile => _adminProfile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _supabase.auth.currentUser != null;

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // Check if admin
        final data = await _supabase
            .from('profiles')
            .select('*')
            .eq('id', response.user!.id)
            .single();

        final profile = Profile.fromJson(data);
        if (!profile.isAdmin) {
          await _supabase.auth.signOut();
          _errorMessage = 'Access denied. Admin privileges required.';
          _adminProfile = null;
        } else {
          _adminProfile = profile;
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
    _adminProfile = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> checkSession() async {
    final user = _supabase.auth.currentUser;
    if (user != null) {
      try {
        final data = await _supabase
            .from('profiles')
            .select('*')
            .eq('id', user.id)
            .single();
        _adminProfile = Profile.fromJson(data);
      } catch (e) {
        await _supabase.auth.signOut();
      }
    }
    notifyListeners();
  }
}
