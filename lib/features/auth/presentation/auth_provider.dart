import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/auth_repository.dart';
import '../domain/auth_user.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authRepository);

  final AuthRepository _authRepository;

  AuthUser? _user;
  bool _isInitializing = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  bool _isDisposed = false;

  AuthUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isInitializing => _isInitializing;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<void> restoreSession() async {
    try {
      final restoredUser = await _authRepository.restoreSession();
      if (_isDisposed) return;
      _user = restoredUser;
      _errorMessage = null;
    } on ApiException catch (e) {
      if (_isDisposed) return;
      _user = null;
      _errorMessage = e.message;
    } catch (_) {
      if (_isDisposed) return;
      _user = null;
      _errorMessage = 'Failed to restore session.';
    } finally {
      if (!_isDisposed) {
        _isInitializing = false;
        notifyListeners();
      }
    }
  }

  Future<bool> login(String email, String password) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loggedInUser = await _authRepository.login(
        email: email.trim(),
        password: password,
      );
      if (_isDisposed) return false;
      _user = loggedInUser;
      _errorMessage = null;
      return true;
    } on ApiException catch (e) {
      if (_isDisposed) return false;
      _errorMessage = e.message;
      return false;
    } catch (_) {
      if (_isDisposed) return false;
      _errorMessage = 'An unexpected error occurred during login.';
      return false;
    } finally {
      if (!_isDisposed) {
        _isSubmitting = false;
        notifyListeners();
      }
    }
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
    } finally {
      if (!_isDisposed) {
        _user = null;
        _errorMessage = null;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
