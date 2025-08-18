import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:login_signup/core/data/models/user_model.dart';
import 'package:login_signup/services/auth_service.dart';

class AuthViewModel with ChangeNotifier {
  final AuthService _authService;
  UserModel? _user;
  bool _isLoading = false;
  String? _error;
  bool _isProfileUpdating = false;

  AuthViewModel(this._authService) {
    _initUserStream();
  }

  Future<void> _initUserStream() async {
    _authService.currentUser.listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  // Getters
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isProfileUpdating => _isProfileUpdating;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  get userStream => null;

  // Authentication Methods
  Future<bool> signIn(String email, String password) async {
    try {
      _setLoading(true);
      _setError(null);
      await _authService.signInWithEmailAndPassword(email, password);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e));
      return false;
    } catch (e) {
      _setError('An unexpected error occurred');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String userName,
    required String bio,
  }) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final user = UserModel(
        id: '',
        fullName: fullName.trim(),
        userName: userName.trim(),
        email: email.trim(),
        bio: bio.trim(),
      );
      
      await _authService.registerWithEmailAndPassword(email, password, user);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e));
      return false;
    } catch (e) {
      _setError('Registration failed. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    try {
      _setLoading(true);
      _setError(null);
      await _authService.signOut();
      _user = null;
    } catch (e) {
      _setError('Failed to sign out. Please try again.');
    } finally {
      _setLoading(false);
    }
  }

  // Profile Management
  Future<bool> updateProfile({
    String? fullName,
    String? userName,
    String? bio,
  }) async {
    try {
      if (_user == null) return false;

      _setProfileUpdating(true);
      _setError(null);

      final updatedUser = _user!.copyWith(
        fullName: fullName?.trim() ?? _user!.fullName,
        userName: userName?.trim() ?? _user!.userName,
        bio: bio?.trim() ?? _user!.bio,
      );

      await _authService.updateUserProfile(updatedUser);
      _user = updatedUser;
      return true;
    } on FirebaseException catch (e) {
      _setError('Database error: ${e.message}');
      return false;
    } catch (e) {
      _setError('Failed to update profile');
      return false;
    } finally {
      _setProfileUpdating(false);
    }
  }

  Future<void> refreshUserData() async {
    try {
      if (_user == null) return;
      
      _setLoading(true);
      final freshData = await _authService.getUserData(_user!.id!);
      if (freshData != null) {
        _user = freshData;
      }
    } catch (e) {
      _setError('Failed to refresh user data');
    } finally {
      _setLoading(false);
    }
  }

  // State Management Helpers
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setProfileUpdating(bool value) {
    _isProfileUpdating = value;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Error Handling
  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'Email already registered';
      case 'invalid-email':
        return 'Please enter a valid email';
      case 'operation-not-allowed':
        return 'Account creation is currently disabled';
      case 'weak-password':
        return 'Password should be at least 6 characters';
      case 'too-many-requests':
        return 'Too many attempts. Try again later';
      case 'user-disabled':
        return 'This account has been disabled';
      default:
        return 'Authentication error: ${e.message}';
    }
  }
}