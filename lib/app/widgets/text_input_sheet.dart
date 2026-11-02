import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'app_sheet.dart';
import 'pill_button.dart';

/// Asks for one line of text. Returns the text (possibly empty, which means
/// "clear"), or null if the owner closes the sheet.
///
/// [validate] returns an error message to show, or null if the text is fine.
/// [suggestions] appear as chips under the field, e.g. known customers.
Future<String?> showTextInputSheet(
  BuildContext context, {
  required String title,
  String? initial,
  String? hint,
  TextInputType keyboardType = TextInputType.text,
  String? Function(String text)? validate,
  List<String> suggestions = const [],
  int maxLength = 80,
}) {
  return showAppSheet<String>(
    context,
    builder: (context) => _TextInputSheet(
      title: title,
      initial: initial ?? '',
      hint: hint,
      keyboardType: keyboardType,
      validate: validate,
      suggestions: suggestions,
      maxLength: maxLength,
    ),
  );
}

class _TextInputSheet extends StatefulWidget {
  const _TextInputSheet({
    required this.title,
    required this.initial,
    required this.hint,
    required this.keyboardType,
    required this.validate,
    required this.suggestions,
    required this.maxLength,
  });

  final String title;
  final String initial;
  final String? hint;
  final TextInputType keyboardType;
  final String? Function(String text)? validate;
  final List<String> suggestions;
  final int maxLength;

  @override
  State<_TextInputSheet> createState() => _TextInputSheetState();
}

class _TextInputSheetState extends State<_TextInputSheet> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial)
        ..selection = TextSelection(
          baseOffset: 0,
          extentOffset: widget.initial.length,
        );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit([String? value]) {
    final text = (value ?? _controller.text).trim();
    final error = text.isEmpty ? null : widget.validate?.call(text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final query = _controller.text.trim().toLowerCase();
    final matches = widget.suggestions
        .where((s) => query.isEmpty || s.toLowerCase().contains(query))
        .take(8)
        .toList();

    return SheetBody(
      title: widget.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: widget.keyboardType,
            maxLength: widget.maxLength,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            style: context.text.titleLarge,
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: _submit,
            decoration: InputDecoration(
              hintText: widget.hint,
              errorText: _error,
              counterText: '',
              filled: true,
              fillColor: colors.shell,
              border: OutlineInputBorder(
                borderRadius: AppRadius.tileAll,
                borderSide: BorderSide(color: colors.hairline),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.tileAll,
                borderSide: BorderSide(color: colors.hairline),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.tileAll,
                borderSide: BorderSide(color: colors.brand, width: 1.5),
              ),
            ),
          ),
          if (matches.isNotEmpty) ...[
            const SizedBox(height: AppSpace.md),
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                for (final name in matches)
                  ActionChip(label: Text(name), onPressed: () => _submit(name)),
              ],
            ),
          ],
          const SizedBox(height: AppSpace.xl),
          PillButton(
            label: l10n.done,
            icon: RemixIcons.check_line,
            onPressed: _submit,
            expand: true,
          ),
        ],
      ),
    );
  }
}
