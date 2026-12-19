import 'package:flutter/material.dart';

/// Reusable modal prompt dialog that owns and disposes its
/// [TextEditingController] cleanly within its [State] lifecycle so route exit
/// transitions never access a disposed controller.
class TextPromptDialog extends StatefulWidget {
  final String title;
  final String initialValue;
  final String labelText;
  final String? hintText;
  final String? suffixText;
  final String cancelLabel;
  final String confirmLabel;
  final ButtonStyle? confirmStyle;
  final TextStyle? confirmTextStyle;
  final TextInputType keyboardType;
  final bool autofocus;
  final bool barrierDismissible;
  final Widget? header;
  final String? cancelValue;
  final String? Function(String trimmed)? validator;

  const TextPromptDialog({
    super.key,
    required this.title,
    this.initialValue = '',
    required this.labelText,
    this.hintText,
    this.suffixText,
    this.cancelLabel = 'Cancel',
    required this.confirmLabel,
    this.confirmStyle,
    this.confirmTextStyle,
    this.keyboardType = TextInputType.text,
    this.autofocus = true,
    this.barrierDismissible = true,
    this.header,
    this.cancelValue,
    this.validator,
  });

  /// Shows the prompt dialog and returns the trimmed confirmed value, or `null`
  /// if dismissed/cancelled.
  static Future<String?> show(
    BuildContext context, {
    required String title,
    String initialValue = '',
    required String labelText,
    String? hintText,
    String? suffixText,
    String cancelLabel = 'Cancel',
    required String confirmLabel,
    ButtonStyle? confirmStyle,
    TextStyle? confirmTextStyle,
    TextInputType keyboardType = TextInputType.text,
    bool autofocus = true,
    bool barrierDismissible = true,
    Widget? header,
    String? cancelValue,
    String? Function(String trimmed)? validator,
  }) {
    return showDialog<String>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => TextPromptDialog(
        title: title,
        initialValue: initialValue,
        labelText: labelText,
        hintText: hintText,
        suffixText: suffixText,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        confirmStyle: confirmStyle,
        confirmTextStyle: confirmTextStyle,
        keyboardType: keyboardType,
        autofocus: autofocus,
        barrierDismissible: barrierDismissible,
        header: header,
        cancelValue: cancelValue,
        validator: validator,
      ),
    );
  }

  @override
  State<TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<TextPromptDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.header != null) widget.header!,
          TextField(
            controller: _controller,
            keyboardType: widget.keyboardType,
            autofocus: widget.autofocus,
            decoration: InputDecoration(
              labelText: widget.labelText,
              hintText: widget.hintText,
              suffixText: widget.suffixText,
              border: widget.header != null ? const OutlineInputBorder() : null,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(widget.cancelValue),
          child: Text(widget.cancelLabel),
        ),
        ElevatedButton(
          style: widget.confirmStyle,
          onPressed: () {
            final value = _controller.text.trim();
            if (widget.validator != null && widget.validator!(value) != null) {
              return;
            }
            Navigator.of(context).pop(value);
          },
          child: Text(widget.confirmLabel, style: widget.confirmTextStyle),
        ),
      ],
    );
  }
}
