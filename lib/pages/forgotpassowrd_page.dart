import 'package:flutter/material.dart';
import 'package:teach_trade/viewmodels/forgotpassword_viewmodel.dart';

import '../widgets/widgets.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({
    super.key,
    required this.onBack,
    required this.onCodeSent,
  });

  /// Used by both the app bar arrow and the "Back to Log In" link.
  final VoidCallback onBack;

  /// Called with the trimmed email address once the reset code has been sent.
  /// app.dart decides where to go next.
  final ValueChanged<String> onCodeSent;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final ForgotPasswordViewModel _viewModel = ForgotPasswordViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    FocusScope.of(context).unfocus();
    final success = await _viewModel.sendResetCode();
    if (success && mounted) {
      widget.onCodeSent(_viewModel.model.email.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AuthAppBar(title: 'Reset Password', onBack: widget.onBack),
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
                  AuthHeader(
                    leading: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.secondary.withValues(alpha: 0.12),
                      ),
                      child: Icon(
                        Icons.lock_reset_rounded,
                        size: 34,
                        color: scheme.secondary,
                      ),
                    ),
                    title: 'Forgot password?',
                    subtitle:
                        "Enter the email linked to your account and we'll send you a code to reset your password.",
                  ),
                  AuthTextField(
                    label: 'Email address',
                    controller: vm.emailController,
                    icon: Icons.mail_outline_rounded,
                    hint: 'you@example.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _sendCode(),
                    errorText: vm.emailError,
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
                  const SizedBox(height: 28),
                  AuthPrimaryButton(
                    label: 'Send Reset Code',
                    isLoading: vm.isLoading,
                    onPressed: _sendCode,
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: AuthTextLink(
                      label: 'Back to Log In',
                      icon: Icons.arrow_back_rounded,
                      onPressed: widget.onBack,
                    ),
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
