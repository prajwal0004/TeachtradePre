import 'package:flutter/material.dart';

/// Top block of every auth screen: a leading graphic (logo or icon badge),
/// the big title and a grey subtitle, followed by the gap before the form.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    this.leadingGap = 28,
  });

  final Widget leading;
  final String title;
  final String subtitle;

  /// Space between [leading] and the title.
  final double leadingGap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        leading,
        SizedBox(height: leadingGap),
        Text(
          title,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 16,
            height: 1.5,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
