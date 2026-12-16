import 'package:flutter/material.dart';
import 'package:teach_trade/models/signin_model.dart';

/// Form state and validation for the sign-in screen.
/// There is no backend yet, so a successful request is simulated with a delay.
class SignInViewModel extends ChangeNotifier {
  SignInViewModel() {
    emailController.addListener(_onTextChanged);
    passwordController.addListener(_onTextChanged);
  }

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  SignInModel _model = const SignInModel();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  String? _emailError;
  String? _passwordError;
  bool _disposed = false;

  SignInModel get model => _model;
  bool get obscurePassword => _obscurePassword;
  bool get isLoading => _isLoading;
  bool get isGoogleLoading => _isGoogleLoading;
  bool get isBusy => _isLoading || _isGoogleLoading;
  String? get emailError => _emailError;
  String? get passwordError => _passwordError;
  bool get hasEmailText => _model.email.isNotEmpty;

  /// Format check only. A real "verified peer" lookup comes with the backend.
  bool get isEmailValid => _emailPattern.hasMatch(_model.email.trim());

  void _onTextChanged() {
    final email = emailController.text;
    final password = passwordController.text;
    // Controllers also notify on cursor moves; ignore those.
    if (email == _model.email && password == _model.password) return;

    if (email != _model.email) _emailError = null;
    if (password != _model.password) _passwordError = null;

    _model = _model.copyWith(email: email, password: password);
    notifyListeners();
  }

  void clearEmail() => emailController.clear();

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void toggleRememberMe() {
    _model = _model.copyWith(rememberMe: !_model.rememberMe);
    notifyListeners();
  }

  /// Returns true when the user is signed in.
  Future<bool> submit() async {
    if (isBusy) return false;

    final email = _model.email.trim();
    _emailError = email.isEmpty
        ? 'Enter your email address.'
        : (_emailPattern.hasMatch(email)
              ? null
              : 'Enter a valid email address.');
    _passwordError = _model.password.isEmpty
        ? 'Enter your password.'
        : (_model.password.length < 6
              ? 'Password must be at least 6 characters.'
              : null);

    if (_emailError != null || _passwordError != null) {
      notifyListeners();
      return false;
    }
    return _simulateRequest(google: false);
  }

  /// Returns true when the user is signed in.
  Future<bool> continueWithGoogle() => _simulateRequest(google: true);

  Future<bool> _simulateRequest({required bool google}) async {
    if (isBusy) return false;

    if (google) {
      _isGoogleLoading = true;
    } else {
      _isLoading = true;
    }
    _notify();

    await Future<void>.delayed(const Duration(milliseconds: 1200));

    _isLoading = false;
    _isGoogleLoading = false;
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
    passwordController.dispose();
    super.dispose();
  }
}
