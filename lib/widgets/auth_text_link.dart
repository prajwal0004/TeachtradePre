import 'package:flutter/material.dart';

/// Teal text button used for inline auth links such as "Sign Up",
/// "Forgot password?" and "Back to Log In". Pass [icon] for a leading icon.
class AuthTextLink extends StatelessWidget {
  const AuthTextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w800,
    this.horizontalPadding = 8,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final double fontSize;
  final FontWeight fontWeight;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final style = TextButton.styleFrom(
      foregroundColor: scheme.secondary,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      minimumSize: const Size(0, 40),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: TextStyle(fontSize: fontSize, fontWeight: fontWeight),
    );

    if (icon != null) {
      return TextButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: style,
      );
    }
    return TextButton(onPressed: onPressed, style: style, child: Text(label));
  }
}
