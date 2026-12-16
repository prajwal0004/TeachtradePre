/// What the user has entered on the forgot-password screen.
class ForgotPasswordModel {
  const ForgotPasswordModel({this.email = ''});

  final String email;

  ForgotPasswordModel copyWith({String? email}) {
    return ForgotPasswordModel(email: email ?? this.email);
  }
}
