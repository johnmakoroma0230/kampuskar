import 'package:flutter/material.dart';

/// Generic, validated dropdown used for campus, pickup point, destination,
/// vehicle type, complaint category and more.
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.label,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.value,
    this.icon,
    this.validator,
    this.isItemEnabled,
  });

  final String label;
  final List<T> items;
  final String Function(T item) itemLabel;
  final ValueChanged<T?> onChanged;
  final T? value;
  final IconData? icon;
  final FormFieldValidator<T>? validator;
  final bool Function(T item)? isItemEnabled;

  String? _defaultValidator(T? v) =>
      v == null ? 'Please select ${label.toLowerCase()}' : null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<T>(
        // Key on the value so the field updates when the parent changes it.
        key: ValueKey<Object?>(value),
        initialValue: value,
        isExpanded: true,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: validator ?? _defaultValidator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon == null ? null : Icon(icon),
        ),
        items: items
            .map((item) => DropdownMenuItem<T>(
                  value: item,
                  enabled: isItemEnabled?.call(item) ?? true,
                  child: Text(
                    itemLabel(item),
                    overflow: TextOverflow.ellipsis,
                    style: (isItemEnabled?.call(item) ?? true)
                        ? null
                        : const TextStyle(color: Colors.grey),
                  ),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
