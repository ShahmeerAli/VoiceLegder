import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

import '../theme/app_theme.dart';

class SheetOption<T> {
  const SheetOption({
    required this.value,
    required this.label,
    this.detail,
    this.badge,
  });

  final T value;
  final String label;
  final String? detail;

  /// Short text shown in a circle before the label, e.g. a currency symbol.
  final String? badge;
}

/// Bottom sheet with large, easy-to-hit rows. Returns the chosen value,
/// or null if the owner closes the sheet.
Future<T?> showOptionSheet<T>(
  BuildContext context, {
  required String title,
  required List<SheetOption<T>> options,
  required T selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.bezelOuter),
      ),
    ),
    builder: (context) =>
        _OptionSheet(title: title, options: options, selected: selected),
  );
}

class _OptionSheet<T> extends StatefulWidget {
  const _OptionSheet({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final List<SheetOption<T>> options;
  final T selected;

  @override
  State<_OptionSheet<T>> createState() => _OptionSheetState<T>();
}

class _OptionSheetState<T> extends State<_OptionSheet<T>> {
  late final int _selectedIndex = widget.options.indexWhere(
    (o) => o.value == widget.selected,
  );

  // Open with the current choice in view on long lists.
  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: _selectedIndex > 4 ? (_selectedIndex - 2) * 72.0 : 0,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpace.md),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: ShapeDecoration(
                color: colors.hairline,
                shape: const StadiumBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.xl,
              AppSpace.xl,
              AppSpace.xl,
              AppSpace.md,
            ),
            child: Text(widget.title, style: context.text.titleLarge),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: AppSpace.xl),
              controller: _scroll,
              itemCount: widget.options.length,
              itemBuilder: (context, i) => _OptionRow(
                option: widget.options[i],
                selected: i == _selectedIndex,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionRow<T> extends StatelessWidget {
  const _OptionRow({required this.option, required this.selected});

  final SheetOption<T> option;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: () => Navigator.of(context).pop(option.value),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.xl,
            vertical: AppSpace.sm,
          ),
          child: Row(
            children: [
              if (option.badge != null) ...[
                Container(
                  width: AppSize.minTouch,
                  height: AppSize.minTouch,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.shell,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.hairline),
                  ),
                  child: FittedBox(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpace.sm),
                      child: Text(
                        option.badge!,
                        style: context.text.labelLarge,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.lg),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(option.label, style: context.text.titleMedium),
                    if (option.detail != null)
                      Text(option.detail!, style: context.text.bodySmall),
                  ],
                ),
              ),
              if (selected)
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: colors.brand,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    RemixIcons.check_line,
                    size: 16,
                    color: colors.onBrand,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
