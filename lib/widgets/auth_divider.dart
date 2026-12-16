import 'package:flutter/material.dart';

/// A hairline with a small caption in the middle ("OR CONTINUE WITH").
class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final line = Expanded(
      child: Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
    );

    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.2,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        line,
      ],
    );
  }
}
