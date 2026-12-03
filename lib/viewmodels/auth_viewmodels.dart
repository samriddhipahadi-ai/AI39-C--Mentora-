
import 'package:flutter/foundation.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> createAccount({
    required String email,
    required String password,
    required String role,
  }) async {
    _setLoading(true);

    final success = await _repository.createAccount(
      email: email,
      password: password,
      role: role,
    );

    if (!success) {
      _errorMessage = _repository.lastError;
    }

    _setLoading(false);
    return success;
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);

    final success = await _repository.signIn(
      email: email,
      password: password,
    );

    if (!success) {
      _errorMessage = _repository.lastError;
    }

    _setLoading(false);
    return success;
  }

  Future<bool> resetPassword(String contact) async {
    _setLoading(true);

    final success = await _repository.resetPassword(contact);

    if (!success) {
      _errorMessage = _repository.lastError;
    }

    _setLoading(false);
    return success;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
