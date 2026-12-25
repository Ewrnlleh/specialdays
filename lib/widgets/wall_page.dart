import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// A page that hangs on the wall and scrolls as a whole. [name] lets it find
/// its place again after another tab was open.
class WallPage extends StatelessWidget {
  final String name;
  final List<Widget> children;

  const WallPage({super.key, required this.name, required this.children});

  static const double maxWidth = 1280;

  /// Empty wall on either side of the content.
  static double margin(double width) => width < 600 ? 10 : 24;

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    final margin = WallPage.margin(MediaQuery.sizeOf(context).width);
    return ScrollbarTheme(
      data: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(c.onWallSoft.withValues(alpha: 0.6)),
      ),
      child: SingleChildScrollView(
        key: PageStorageKey(name),
        primary: true,
        padding: EdgeInsets.fromLTRB(margin, 14, margin, 40),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
