import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/profile.dart';
import 'supabase_service.dart';

class AuthService {
  final SupabaseClient _supabase = SupabaseService.client;

  Future<void> signUp(String email, String password, String fullName) async {
    try {
      await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw AuthException('An unexpected error occurred during signup: $e');
    }
  }

  Future<void> resetPasswordForEmail(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw AuthException('Failed to send reset email: $e');
    }
  }

  Future<void> updateUserPassword(String newPassword) async {
    try {
      await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw AuthException('Failed to update password: $e');
    }
  }

  Future<Profile> verifyOtp(String email, String token) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.signup,
      );

      if (response.user == null) {
        throw const AuthException('OTP verification failed: user is null');
      }

      final profile = await getCurrentProfile();
      if (profile == null) {
         throw const AuthException('Profile not found.');
      }
      return profile;
    } catch (e) {
      throw AuthException('OTP verification failed: $e');
    }
  }

  Future<Profile> signIn(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw const AuthException('Login failed: user is null');
      }

      final profile = await getCurrentProfile();
      if (profile == null) {
        throw const AuthException('Profile not found for this user.');
      }

      return profile;
    } on AuthException catch (e) {
      String message = e.message;
      if (message.contains('Invalid login credentials')) {
        message = 'Invalid email or password.';
      }
      throw AuthException(message);
    } catch (e) {
      throw AuthException('An unexpected error occurred during login: $e');
    }
  }

  Future<Profile> signInWithGoogle() async {
    try {
      final success = await _supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? null : 'studytracker://auth-callback',
        authScreenLaunchMode: LaunchMode.externalApplication,
      );
      
      if (!success) {
        throw const AuthException('OAuth sign in failed');
      }

      // Listeners via onAuthStateChange will handle caching Profile once returning to app
      // We'll return an empty profile or current here since UI will respond to authStateChanges
      final profile = await getCurrentProfile();
      return profile ?? Profile(id: '', email: '', fullName: 'Loading...');
    } catch (e) {
      throw AuthException('Google Sign-In failed: $e');
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw AuthException('Failed to send reset email: $e');
    }
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw AuthException('Failed to update password: $e');
    }
  }

  Future<Profile?> getCurrentProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final data = await _supabase
          .from(SupabaseService.profiles)
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data == null) return null;
      return Profile.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  Future<Profile> updateProfile(Map<String, dynamic> updates) async {
    final userId = currentUserId;
    if (userId == null) throw const AuthException('User not logged in');

    try {
      final data = await _supabase
          .from(SupabaseService.profiles)
          .update(updates)
          .eq('id', userId)
          .select()
          .single();

      return Profile.fromJson(data);
    } catch (e) {
      throw AuthException('Failed to update profile: $e');
    }
  }

  Future<void> updatePushToken(String token) async {
    final userId = currentUserId;
    if (userId == null) return;

    try {
      await _supabase
          .from(SupabaseService.profiles)
          .update({'push_token': token})
          .eq('id', userId);
    } catch (e) {
      debugPrint('Error updating push token: $e');
    }
  }

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;
  bool get isLoggedIn => _supabase.auth.currentUser != null;
  String? get currentUserId => _supabase.auth.currentUser?.id;
}
