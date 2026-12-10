import 'package:flutter/material.dart';
import 'package:teach_trade/models/signup_model.dart';

/// Form state, password strength and validation for the create-account screen.
/// There is no backend yet, so a successful request is simulated with a delay.
class SignUpViewModel extends ChangeNotifier {
  SignUpViewModel() {
    for (final controller in [
      nameController,
      emailController,
      passwordController,
      confirmController,
    ]) {
      controller.addListener(_onTextChanged);
    }
  }

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  SignUpModel _model = const SignUpModel();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _termsError;
  bool _disposed = false;

  SignUpModel get model => _model;
  bool get obscurePassword => _obscurePassword;
  bool get isLoading => _isLoading;
  bool get isGoogleLoading => _isGoogleLoading;
  bool get isBusy => _isLoading || _isGoogleLoading;
  String? get nameError => _nameError;
  String? get emailError => _emailError;
  String? get passwordError => _passwordError;
  String? get confirmError => _confirmError;
  String? get termsError => _termsError;

  bool get passwordsMatch =>
      _model.confirmPassword.isNotEmpty &&
      _model.confirmPassword == _model.password;

  bool get passwordsMismatch =>
      _model.confirmPassword.isNotEmpty &&
      _model.confirmPassword != _model.password;

  /// 0 = nothing typed, 1 = weak ... 4 = strong.
  int get passwordStrength {
    final p = _model.password;
    if (p.isEmpty) return 0;

    var score = 0;
    if (p.length >= 8) score++;
    if (RegExp(r'[a-z]').hasMatch(p) && RegExp(r'[A-Z]').hasMatch(p)) score++;
    if (RegExp(r'\d').hasMatch(p)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(p)) score++;
    return score == 0 ? 1 : score;
  }

  String get strengthLabel => switch (passwordStrength) {
    0 => '',
    1 => 'Weak password',
    2 => 'Fair password',
    3 => 'Good password',
    _ => 'Strong password',
  };

  void _onTextChanged() {
    final next = _model.copyWith(
      fullName: nameController.text,
      email: emailController.text,
      password: passwordController.text,
      confirmPassword: confirmController.text,
    );

    final nameChanged = next.fullName != _model.fullName;
    final emailChanged = next.email != _model.email;
    final passwordChanged = next.password != _model.password;
    final confirmChanged = next.confirmPassword != _model.confirmPassword;

    // Controllers also notify on cursor moves; ignore those.
    if (!nameChanged && !emailChanged && !passwordChanged && !confirmChanged) {
      return;
    }

    if (nameChanged) _nameError = null;
    if (emailChanged) _emailError = null;
    if (passwordChanged) _passwordError = null;
    if (passwordChanged || confirmChanged) _confirmError = null;

    _model = next;
    notifyListeners();
  }

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void toggleTerms() {
    _model = _model.copyWith(acceptedTerms: !_model.acceptedTerms);
    _termsError = null;
    notifyListeners();
  }

  /// Returns true when the account has been created.
  Future<bool> submit() async {
    if (isBusy) return false;

    final name = _model.fullName.trim();
    final email = _model.email.trim();

    _nameError = name.length < 2 ? 'Enter your full name.' : null;
    _emailError = email.isEmpty
        ? 'Enter your email address.'
        : (_emailPattern.hasMatch(email)
              ? null
              : 'Enter a valid email address.');
    _passwordError = _model.password.length < 8
        ? 'Use at least 8 characters.'
        : null;
    _confirmError = _model.confirmPassword.isEmpty
        ? 'Confirm your password.'
        : (passwordsMatch ? null : "Passwords don't match.");
    _termsError = _model.acceptedTerms
        ? null
        : 'Please accept the terms to continue.';

    final hasErrors = [
      _nameError,
      _emailError,
      _passwordError,
      _confirmError,
      _termsError,
    ].any((error) => error != null);

    if (hasErrors) {
      notifyListeners();
      return false;
    }
    return _simulateRequest(google: false);
  }

  /// Returns true when the account has been created.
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
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }
}
