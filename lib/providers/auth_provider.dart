import 'package:flutter/foundation.dart';

// TODO (Commit 1 & Commit 2): Wire AuthProvider to AuthService and FirebaseAuth authStateChanges
class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
