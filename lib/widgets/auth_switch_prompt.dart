import 'package:flutter/material.dart';

import 'auth_text_link.dart';

/// Centred "Don't have an account? Sign Up" / "Already have an account?
/// Log In" row at the bottom of the sign-in and sign-up forms.
class AuthSwitchPrompt extends StatelessWidget {
  const AuthSwitchPrompt({
    super.key,
    required this.question,
    required this.actionLabel,
    required this.onPressed,
  });

  final String question;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            question,
            style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
          ),
          AuthTextLink(label: actionLabel, onPressed: onPressed),
        ],
      ),
    );
  }
}
