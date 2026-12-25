import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/special_day.dart';

/// A sheet torn off a pad: small teeth along the top, square elsewhere.
class TornPaper extends ShapeBorder {
  static const double toothDepth = 4;
  static const double _toothWidth = 8;

  const TornPaper();

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.only(top: toothDepth);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final teeth = (rect.width / _toothWidth).ceil();
    final half = rect.width / teeth / 2;
    final path = Path()..moveTo(rect.left, rect.top + toothDepth);
    for (var i = 0; i < teeth; i++) {
      path
        ..relativeLineTo(half, -toothDepth)
        ..relativeLineTo(half, toothDepth);
    }
    return path
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}

/// The pad on the wall: its binding, the leaf of the day, and below it the
/// edges of the leaves still to come. When [leafKey] changes, the old leaf is
/// torn off and the new one is already lying underneath.
class LeafPad extends StatelessWidget {
  final Object leafKey;
  final Widget child;

  const LeafPad({super.key, required this.leafKey, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 14, child: ColoredBox(color: c.wallDeep)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // What earlier leaves left behind under the binding.
              SizedBox(height: 7, child: ColoredBox(color: c.paper)),
              ColoredBox(
                color: c.paperEdge,
                child: _TearOff(
                  leafKey: leafKey,
                  child: Material(
                    color: c.paper,
                    shape: const TornPaper(),
                    clipBehavior: Clip.antiAlias,
                    child: child,
                  ),
                ),
              ),
              for (var page = 1; page <= 3; page++)
                Container(
                  height: 4,
                  margin: EdgeInsets.symmetric(horizontal: page * 3),
                  decoration: BoxDecoration(
                    color: c.paper,
                    border: Border(
                      top: BorderSide(color: c.paperEdge, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TearOff extends StatelessWidget {
  final Object leafKey;
  final Widget child;

  const _TearOff({required this.leafKey, required this.child});

  @override
  Widget build(BuildContext context) {
    final leaf = KeyedSubtree(key: ValueKey(leafKey), child: child);
    if (MediaQuery.disableAnimationsOf(context)) return leaf;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          if (current != null) current,
          for (final old in previous)
            Positioned(top: 0, left: 0, right: 0, child: old),
        ],
      ),
      transitionBuilder: (child, animation) => AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          final leaving = animation.status == AnimationStatus.reverse;
          final t = leaving ? 1 - animation.value : 0.0;
          final fall = Curves.easeInCubic.transform(t);
          return IgnorePointer(
            ignoring: leaving,
            child: ExcludeSemantics(
              excluding: leaving,
              child: Opacity(
                opacity: 1 - Curves.easeInQuad.transform(t),
                child: Transform.translate(
                  offset: Offset(-24 * t, 420 * fall),
                  child: Transform.rotate(
                    alignment: Alignment.topLeft,
                    angle: 0.24 * Curves.easeOut.transform(t),
                    child: child,
                  ),
                ),
              ),
            ),
          );
        },
      ),
      child: leaf,
    );
  }
}

/// The day of the month, as large as [size]: red on a day off, red in its
/// lower half when the day off starts at 13.00.
class LeafNumeral extends StatelessWidget {
  final int day;
  final double size;
  final HolidayDuration duration;

  const LeafNumeral({
    super.key,
    required this.day,
    required this.size,
    this.duration = HolidayDuration.none,
  });

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final numeral = Padding(
      padding: EdgeInsets.symmetric(vertical: size * 0.03),
      child: Text(
        '$day',
        textScaler: TextScaler.noScaling,
        style: AppType.numeral(
          size,
          color: duration == HolidayDuration.fullDay ? c.holiday : c.ink,
        ),
      ),
    );
    if (duration != HolidayDuration.halfDay) return numeral;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [c.ink, c.ink, c.holiday, c.holiday],
        stops: const [0, 0.5, 0.5, 1],
      ).createShader(bounds),
      child: numeral,
    );
  }
}
