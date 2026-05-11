import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../enums/auth_state.dart';
import '../enums/gender.dart';
import '../models/user.dart';

class AuthController extends ChangeNotifier {
  AuthState _authState = AuthState.unauthenticated;
  UserModel? _currentUser;
  String? _errorMessage;

  AuthState get authState => _authState;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _authState == AuthState.authenticated;

  static const _userKey = 'registered_user';
  static const _sessionKey = 'session_user';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionJson = prefs.getString(_sessionKey);
    if (sessionJson != null) {
      _currentUser = UserModel.fromMap(jsonDecode(sessionJson) as Map<String, dynamic>);
      _authState = AuthState.authenticated;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required Gender gender,
  }) async {
    _authState = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_userKey);
    if (existing != null) {
      final existingUser = UserModel.fromMap(jsonDecode(existing) as Map<String, dynamic>);
      if (existingUser.email.toLowerCase() == email.toLowerCase()) {
        _errorMessage = 'An account with this email already exists.';
        _authState = AuthState.error;
        notifyListeners();
        return false;
      }
    }

    final user = UserModel(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
      gender: gender,
    );

    await prefs.setString(_userKey, jsonEncode(user.toMap()));

    _authState = AuthState.unauthenticated;
    notifyListeners();
    return true;
  }

  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    _authState = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);

    if (userJson == null) {
      _errorMessage = 'No account found. Please register first.';
      _authState = AuthState.error;
      notifyListeners();
      return false;
    }

    final user = UserModel.fromMap(jsonDecode(userJson) as Map<String, dynamic>);

    if (user.email.toLowerCase() != email.toLowerCase() || user.password != password) {
      _errorMessage = 'Invalid email or password.';
      _authState = AuthState.error;
      notifyListeners();
      return false;
    }

    _currentUser = user;
    _authState = AuthState.authenticated;

    if (rememberMe) {
      await prefs.setString(_sessionKey, jsonEncode(user.toMap()));
    }

    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _currentUser = null;
    _authState = AuthState.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
