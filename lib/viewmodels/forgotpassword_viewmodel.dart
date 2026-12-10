import 'package:flutter/material.dart';
import 'package:teach_trade/models/forgotpassword_model.dart';

/// Form state and validation for the forgot-password screen.
/// There is no backend yet, so sending the code is simulated with a delay.
class ForgotPasswordViewModel extends ChangeNotifier {
  ForgotPasswordViewModel() {
    emailController.addListener(_onTextChanged);
  }

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final TextEditingController emailController = TextEditingController();

  ForgotPasswordModel _model = const ForgotPasswordModel();
  bool _isLoading = false;
  String? _emailError;
  bool _disposed = false;

  ForgotPasswordModel get model => _model;
  bool get isLoading => _isLoading;
  String? get emailError => _emailError;
  bool get hasEmailText => _model.email.isNotEmpty;

  void _onTextChanged() {
    final email = emailController.text;
    if (email == _model.email) return;

    _emailError = null;
    _model = _model.copyWith(email: email);
    notifyListeners();
  }

  void clearEmail() => emailController.clear();

  /// Returns true when the reset code has been sent.
  Future<bool> sendResetCode() async {
    if (_isLoading) return false;

    final email = _model.email.trim();
    _emailError = email.isEmpty
        ? 'Enter your registered email.'
        : (_emailPattern.hasMatch(email)
              ? null
              : 'Enter a valid email address.');

    if (_emailError != null) {
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _notify();

    await Future<void>.delayed(const Duration(milliseconds: 1200));

    _isLoading = false;
    _notify();
    return true;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    emailController.dispose();
    super.dispose();
  }
}
