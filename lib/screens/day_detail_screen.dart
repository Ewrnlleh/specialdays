import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../widgets/day_leaf.dart';
import '../widgets/leaf.dart';

/// Opens the leaf of [date]: over the page on a wide screen, as a page of its
/// own on a phone.
Future<void> openDay(BuildContext context, DateTime date) {
  if (MediaQuery.sizeOf(context).width < 720) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => DayDetailScreen(date: date)),
    );
  }
  return showDialog<void>(
    context: context,
    builder: (_) => _DayWindow(date: date),
  );
}

/// The leaf over the darkened page, with the way out beside it.
class _DayWindow extends StatelessWidget {
  final DateTime date;

  const _DayWindow({required this.date});

  static const double _beside = 56;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440 + 2 * _beside),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(width: _beside),
            Expanded(
              child: SingleChildScrollView(
                child: _OpenLeaf(date: date, numeralSize: 220),
              ),
            ),
            SizedBox(
              width: _beside,
              child: Align(
                alignment: Alignment.topRight,
                heightFactor: 1,
                child: IconButton(
                  tooltip: 'Kapat',
                  onPressed: () => Navigator.of(context).pop(),
                  style: AppTheme.wallButton(CalendarColors.of(context)),
                  icon: const Icon(Icons.close_rounded, size: 28),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DayDetailScreen extends StatelessWidget {
  final DateTime date;

  const DayDetailScreen({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    final c = CalendarColors.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.wall,
        surfaceTintColor: Colors.transparent,
        foregroundColor: c.onWall,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: _OpenLeaf(date: date, numeralSize: 240),
          ),
        ),
      ),
    );
  }
}

/// A leaf that turns when one of its links leads to another date.
class _OpenLeaf extends StatefulWidget {
  final DateTime date;
  final double numeralSize;

  const _OpenLeaf({required this.date, required this.numeralSize});

  @override
  State<_OpenLeaf> createState() => _OpenLeafState();
}

class _OpenLeafState extends State<_OpenLeaf> {
  late DateTime _date = widget.date;

  @override
  Widget build(BuildContext context) {
    return LeafPad(
      leafKey: _date,
      child: DayLeaf(
        date: _date,
        numeralSize: widget.numeralSize,
        onTurn: (date) => setState(() => _date = date),
      ),
    );
  }
}
