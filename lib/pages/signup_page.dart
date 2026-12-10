import 'package:flutter/material.dart';
import 'package:teach_trade/viewmodels/signup_viewmodel.dart';

import '../widgets/widgets.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({
    super.key,
    required this.onBack,
    required this.onSignIn,
    required this.onSignedUp,
  });

  final VoidCallback onBack;
  final VoidCallback onSignIn;

  /// Called after the account is created. app.dart decides where to go next.
  final VoidCallback onSignedUp;

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final SignUpViewModel _viewModel = SignUpViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final success = await _viewModel.submit();
    if (success && mounted) widget.onSignedUp();
  }

  Future<void> _continueWithGoogle() async {
    FocusScope.of(context).unfocus();
    final success = await _viewModel.continueWithGoogle();
    if (success && mounted) widget.onSignedUp();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AuthAppBar(title: 'Create Account', onBack: widget.onBack),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final vm = _viewModel;

            // Both password fields share one show/hide state in the viewmodel.
            final visibilityToggle = IconButton(
              onPressed: vm.toggleObscurePassword,
              tooltip: vm.obscurePassword ? 'Show password' : 'Hide password',
              icon: Icon(
                vm.obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: scheme.onSurfaceVariant,
              ),
            );

            // Live feedback next to the "Confirm password" label. The mismatch
            // hint waits until the confirmation is as long as the password, so
            // it does not nag while the person is still typing.
            Widget? confirmLabel;
            if (vm.passwordsMatch) {
              confirmLabel = AuthStatusLabel(
                icon: Icons.check_circle_outline_rounded,
                text: 'passwords match',
                color: scheme.secondary,
              );
            } else if (vm.passwordsMismatch &&
                vm.confirmError == null &&
                vm.model.confirmPassword.length >= vm.model.password.length) {
              confirmLabel = AuthStatusLabel(
                icon: Icons.error_outline_rounded,
                text: "doesn't match",
                color: scheme.error,
              );
            }

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthHeader(
                    leading: TeachTradeLogo(size: 56),
                    leadingGap: 24,
                    title: 'Create your account',
                    subtitle:
                        'Join Teach Trade to swap skills and book mentorship calls with peers.',
                  ),
                  AuthTextField(
                    label: 'Full name',
                    controller: vm.nameController,
                    icon: Icons.person_outline_rounded,
                    hint: 'Your name',
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    errorText: vm.nameError,
                  ),
                  const SizedBox(height: 20),
                  AuthTextField(
                    label: 'Email address',
                    controller: vm.emailController,
                    icon: Icons.mail_outline_rounded,
                    hint: 'you@example.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    errorText: vm.emailError,
                  ),
                  const SizedBox(height: 20),
                  AuthTextField(
                    label: 'Password',
                    controller: vm.passwordController,
                    icon: Icons.lock_outline_rounded,
                    hint: 'At least 8 characters',
                    obscureText: vm.obscurePassword,
                    textInputAction: TextInputAction.next,
                    errorText: vm.passwordError,
                    suffix: visibilityToggle,
                  ),
                  if (vm.passwordStrength > 0) ...[
                    const SizedBox(height: 12),
                    _PasswordStrengthMeter(
                      strength: vm.passwordStrength,
                      label: vm.strengthLabel,
                    ),
                  ],
                  const SizedBox(height: 20),
                  AuthTextField(
                    label: 'Confirm password',
                    controller: vm.confirmController,
                    icon: Icons.lock_outline_rounded,
                    hint: 'Re-enter your password',
                    obscureText: vm.obscurePassword,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    errorText: vm.confirmError,
                    trailingLabel: confirmLabel,
                    suffix: visibilityToggle,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: AuthCheckbox(
                          value: vm.model.acceptedTerms,
                          onChanged: vm.toggleTerms,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: vm.toggleTerms,
                          child: Text.rich(
                            TextSpan(
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                color: scheme.onSurfaceVariant,
                              ),
                              children: [
                                const TextSpan(text: 'I agree to the '),
                                TextSpan(
                                  text: 'Terms of Service',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.secondary,
                                  ),
                                ),
                                const TextSpan(text: ' and '),
                                TextSpan(
                                  text: 'Privacy Policy',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.secondary,
                                  ),
                                ),
                                const TextSpan(text: '.'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (vm.termsError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 36),
                      child: Text(
                        vm.termsError!,
                        style: TextStyle(fontSize: 12.5, color: scheme.error),
                      ),
                    ),
                  const SizedBox(height: 24),
                  AuthPrimaryButton(
                    label: 'Create Account',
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
                  const SizedBox(height: 32),
                  AuthSwitchPrompt(
                    question: 'Already have an account?',
                    actionLabel: 'Log In',
                    onPressed: widget.onSignIn,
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

/// Four-segment bar plus a short label, driven by the viewmodel's 1-4 score.
class _PasswordStrengthMeter extends StatelessWidget {
  const _PasswordStrengthMeter({required this.strength, required this.label});

  final int strength;
  final String label;

  Color _activeColor(ColorScheme scheme) => switch (strength) {
    1 => scheme.error,
    2 => const Color(0xFFF59E0B),
    _ => scheme.secondary,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = _activeColor(scheme);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 1; i <= 4; i++) ...[
              if (i > 1) const SizedBox(width: 6),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= strength ? active : scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: active,
          ),
        ),
      ],
    );
  }
}
