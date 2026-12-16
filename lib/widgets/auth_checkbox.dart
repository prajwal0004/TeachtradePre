import 'package:flutter/material.dart';

/// Rounded teal checkbox used for "Remember me" and the terms agreement.
class AuthCheckbox extends StatelessWidget {
  const AuthCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 24,
  });

  final bool value;
  final VoidCallback onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      checked: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: value ? scheme.secondary : scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: value ? scheme.secondary : scheme.outline,
              width: 1.5,
            ),
          ),
          child: value
              ? Icon(
                  Icons.check_rounded,
                  size: size * 0.7,
                  color: scheme.onSecondary,
                )
              : null,
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Google "G" logo, drawn from vector paths so no image asset is needed.
// -----------------------------------------------------------------------------
