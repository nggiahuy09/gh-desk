import 'package:flutter/material.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';

// A segmented choice as on the design canvas: the options on a fill track, the picked one on a surface.
final class SettingsSegmentsWidget<T> extends StatelessWidget {
  const SettingsSegmentsWidget({required this.options, required this.selected, required this.onSelect, required this.labelOf, super.key});

  final List<T> options;
  final T selected;
  final void Function(T option) onSelect;
  final String Function(T option) labelOf;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: context.gdColors.fill, borderRadius: BorderRadius.circular(GDRadius.control)),
    child: Padding(
      padding: const EdgeInsets.all(GDSpacing.xs),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: _Segment(label: labelOf.call(option), isSelected: option == selected, onTap: () => onSelect.call(option)),
            ),
        ],
      ),
    ),
  );
}

final class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final void Function() onTap;

  static const double _minHeight = 32.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final borderRadius = BorderRadius.circular(GDRadius.control - GDSpacing.xs / 2);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? colors.surface : Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          borderRadius: borderRadius,
          // Picking the option already shown would only write it again.
          onTap: isSelected ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Center(
              child: Text(
                label,
                style: context.gdTextStyles.label.copyWith(color: isSelected ? colors.text : colors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
