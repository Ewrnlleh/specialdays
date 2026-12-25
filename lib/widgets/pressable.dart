import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Makes [child] a button: hand cursor, keyboard support, and a double ring
/// when it is reached with the keyboard.
class Pressable extends StatefulWidget {
  final VoidCallback? onTap;
  final Widget child;
  final BorderRadius borderRadius;

  /// Colour of the focus ring and the hover tint; the ink colour by default.
  final Color? color;

  /// Read out instead of the text inside [child].
  final String? label;
  final bool? selected;

  const Pressable({
    super.key,
    required this.onTap,
    required this.child,
    this.borderRadius = AppTheme.corners,
    this.color,
    this.label,
    this.selected,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _focused = false;

  /// Two lines with a gap between them: they show on every ground, and nobody
  /// takes them for the frame of the chosen day.
  ShapeBorder _ring(Color line, Color gap) {
    ShapeBorder border(Color color) => RoundedRectangleBorder(
          side: BorderSide(color: color, width: 2),
          borderRadius: widget.borderRadius,
        );
    return border(line) + border(gap) + border(line);
  }

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final color = widget.color ?? c.ink;
    final showRing = _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

    return Semantics(
      container: true,
      button: true,
      enabled: widget.onTap != null,
      selected: widget.selected,
      label: widget.label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: widget.borderRadius,
          hoverColor: color.withValues(alpha: 0.07),
          splashColor: color.withValues(alpha: 0.12),
          highlightColor: Colors.transparent,
          focusColor: Colors.transparent,
          onFocusChange: (focused) => setState(() => _focused = focused),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: showRing
                ? ShapeDecoration(
                    shape: _ring(
                      color,
                      widget.color == null ? c.paper : c.wallDeep,
                    ),
                  )
                : const BoxDecoration(),
            child: ExcludeSemantics(
              excluding: widget.label != null,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
