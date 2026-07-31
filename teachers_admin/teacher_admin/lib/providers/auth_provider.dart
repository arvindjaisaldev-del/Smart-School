import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../models/user_model.dart';
import '../../services/firebase_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = true;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;

  AuthProvider() {
    _initAuth();
  }

  Future<void> _initAuth() async {
    _isLoading = true;
    notifyListeners();
    try {
      final userId = FirebaseService.currentUserId;
      if (userId != null) {
        _currentUser = await FirebaseService.getUserProfile(userId, defaultRole: 'teacher');
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await FirebaseService.signIn(email, password);
      if (user != null) {
        if (user.role != AppConstants.roleTeacher) {
          await FirebaseService.signOut();
          throw Exception('Access Denied: Teacher privileges required.');
        }
        _currentUser = user;
      }
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUp(String email, String password, String fullName, String role) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await FirebaseService.signUp(email, password, fullName, role);
      _currentUser = user;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await FirebaseService.signOut();
    _currentUser = null;
    notifyListeners();
  }
}

