import 'package:flutter/material.dart';
import 'package:teach_trade/viewmodels/signin_viewmodel.dart';

import '../widgets/widgets.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({
    super.key,
    required this.onBack,
    required this.onSignUp,
    required this.onForgotPassword,
    required this.onSignedIn,
  });

  final VoidCallback onBack;
  final VoidCallback onSignUp;
  final VoidCallback onForgotPassword;

  /// Called after a successful sign in. app.dart decides where to go next.
  final VoidCallback onSignedIn;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final SignInViewModel _viewModel = SignInViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final success = await _viewModel.submit();
    if (success && mounted) widget.onSignedIn();
  }

  Future<void> _continueWithGoogle() async {
    FocusScope.of(context).unfocus();
    final success = await _viewModel.continueWithGoogle();
    if (success && mounted) widget.onSignedIn();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AuthAppBar(title: 'Sign In', onBack: widget.onBack),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final vm = _viewModel;

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthHeader(
                    leading: TeachTradeLogo(size: 72),
                    title: 'Welcome back',
                    subtitle:
                        'Log in to check incoming skill trades and scheduled mentorship calls.',
                  ),
                  AuthTextField(
                    label: 'Email address',
                    controller: vm.emailController,
                    icon: Icons.mail_outline_rounded,
                    hint: 'you@example.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    errorText: vm.emailError,
                    trailingLabel: vm.isEmailValid
                        ? AuthStatusLabel(
                            icon: Icons.check_circle_outline_rounded,
                            text: 'verified peer',
                            color: scheme.secondary,
                          )
                        : null,
                    suffix: vm.hasEmailText
                        ? IconButton(
                            onPressed: vm.clearEmail,
                            tooltip: 'Clear',
                            icon: Icon(
                              Icons.cancel_outlined,
                              color: scheme.onSurfaceVariant,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 20),
                  AuthTextField(
                    label: 'Password',
                    controller: vm.passwordController,
                    icon: Icons.lock_outline_rounded,
                    hint: 'Enter your password',
                    obscureText: vm.obscurePassword,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    errorText: vm.passwordError,
                    suffix: IconButton(
                      onPressed: vm.toggleObscurePassword,
                      tooltip: vm.obscurePassword
                          ? 'Show password'
                          : 'Hide password',
                      icon: Icon(
                        vm.obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: vm.toggleRememberMe,
                        child: Row(
                          children: [
                            AuthCheckbox(
                              value: vm.model.rememberMe,
                              onChanged: vm.toggleRememberMe,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Remember me',
                              style: TextStyle(
                                fontSize: 15,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      AuthTextLink(
                        label: 'Forgot password?',
                        onPressed: widget.onForgotPassword,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        horizontalPadding: 4,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AuthPrimaryButton(
                    label: 'Log In to Teach Trade',
                    isLoading: vm.isLoading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 24),
                  const AuthDivider(label: 'OR CONTINUE WITH'),
                  const SizedBox(height: 20),
                  AuthSocialButton(
                    label: 'Continue with Google',
                    leading: const GoogleLogo(size: 22),
                    isLoading: vm.isGoogleLoading,
                    onPressed: _continueWithGoogle,
                  ),
                  const SizedBox(height: 96),
                  AuthSwitchPrompt(
                    question: "Don't have an account?",
                    actionLabel: 'Sign Up',
                    onPressed: widget.onSignUp,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
