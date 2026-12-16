/// What the user has entered on the create-account screen.
/// This is the payload a backend call would receive later.
class SignUpModel {
  const SignUpModel({
    this.fullName = '',
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.acceptedTerms = false,
  });

  final String fullName;
  final String email;
  final String password;
  final String confirmPassword;
  final bool acceptedTerms;

  SignUpModel copyWith({
    String? fullName,
    String? email,
    String? password,
    String? confirmPassword,
    bool? acceptedTerms,
  }) {
    return SignUpModel(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
    );
  }
}
