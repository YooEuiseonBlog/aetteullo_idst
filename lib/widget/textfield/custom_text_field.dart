import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A reusable text field wrapped in a styled container.
///
/// Matches the look & feel of the previous inline builder:
/// fixed height, rounded grey border, zero padding, vertical center align.
class CustomTextField extends StatelessWidget {
  /// Controller for the text input.
  final TextEditingController controller;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Placeholder text.
  final String? hintText;

  /// Whether the field is enabled.
  final bool? enabled;

  /// Input formatters (e.g. phone, digits only).
  final List<TextInputFormatter>? inputFormatters;

  /// Keyboard type.
  final TextInputType? keyboardType;

  final ValueChanged<String>? onChanged;

  final ValueChanged<String>? onSubmitted;

  final VoidCallback? onRefresh;

  final bool? readOnly;

  const CustomTextField({
    super.key,
    required this.controller,
    this.focusNode,
    this.hintText,
    this.enabled,
    this.inputFormatters,
    this.keyboardType,
    this.onChanged,
    this.onSubmitted,
    this.onRefresh,
    this.readOnly,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        onSubmitted: onSubmitted,
        readOnly: readOnly ?? false,
        onChanged: onChanged,
        inputFormatters: inputFormatters,
        keyboardType: keyboardType,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: hintText,
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          suffixIcon: (onRefresh != null && controller.text.trim().isNotEmpty)
              ? GestureDetector(
                  onTap: onRefresh,
                  child: const Icon(Icons.refresh, size: 20),
                )
              : null,
        ),
      ),
    );
  }
}
