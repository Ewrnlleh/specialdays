import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'pressable.dart';

/// Options side by side, of which exactly one is chosen. They wrap onto more
/// lines when there is no room.
class ChoiceTabs<T> extends StatelessWidget {
  final List<({T value, String label})> options;
  final T selected;
  final ValueChanged<T> onSelected;

  /// Whether the options hang on the wall instead of lying on paper.
  final bool onWall;

  const ChoiceTabs({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.onWall = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final (text, chosenText, chosen) =
        onWall ? (c.onWall, c.ink, c.paper) : (c.ink, c.paper, c.ink);
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final (:value, :label) in options)
          Pressable(
            onTap: () => onSelected(value),
            selected: value == selected,
            color: text,
            child: Container(
              color: value == selected ? chosen : null,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
              child: Text(
                label,
                style: AppType.label(
                  20,
                  color: value == selected ? chosenText : text,
                  strong: true,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
