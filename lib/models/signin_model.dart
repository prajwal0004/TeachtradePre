/// What the user has entered on the sign-in screen.
/// This is the payload a backend call would receive later.
class SignInModel {
  const SignInModel({
    this.email = '',
    this.password = '',
    this.rememberMe = true,
  });

  final String email;
  final String password;
  final bool rememberMe;

  SignInModel copyWith({String? email, String? password, bool? rememberMe}) {
    return SignInModel(
      email: email ?? this.email,
      password: password ?? this.password,
      rememberMe: rememberMe ?? this.rememberMe,
    );
  }
}
