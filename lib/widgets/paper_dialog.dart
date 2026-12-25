import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// The frame every dialog shares: a heading, a way out, and the content.
class PaperDialog extends StatelessWidget {
  final String title;
  final double width;

  /// Whether [child] scrolls by itself and so fills the dialog's height.
  final bool fills;
  final Widget child;

  const PaperDialog({
    super.key,
    required this.title,
    required this.child,
    this.width = 440,
    this.fills = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: width,
          maxHeight: fills ? 640 : double.infinity,
        ),
        child: Column(
          mainAxisSize: fills ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppType.heading(30, color: c.ink),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Kapat',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            if (fills)
              Expanded(child: child)
            else
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                  child: child,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
