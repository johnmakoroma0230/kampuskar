import 'package:flutter/material.dart';

enum ButtonVariant { filled, outlined, text }

/// Full-width button used for every main action in the app.
/// Shows a spinner and blocks taps while [isLoading] is true.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.variant = ButtonVariant.filled,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final ButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final callback = isLoading ? null : onPressed;
    final Widget child = isLoading
        ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    switch (variant) {
      case ButtonVariant.filled:
        return FilledButton(onPressed: callback, child: child);
      case ButtonVariant.outlined:
        return OutlinedButton(onPressed: callback, child: child);
      case ButtonVariant.text:
        return TextButton(onPressed: callback, child: child);
    }
  }
}
