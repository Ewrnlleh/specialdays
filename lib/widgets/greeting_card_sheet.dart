import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/greeting_messages.dart';
import '../core/utils/turkish_text.dart';
import '../core/utils/web_download.dart';
import '../models/special_day.dart';
import 'choice_tabs.dart';
import 'paper_dialog.dart';

/// Colours of a greeting card. They stay the same in the dark theme, because
/// the card leaves the site as a picture.
enum CardStyle {
  white('Beyaz', Color(0xFFFFFFFF), Color(0xFF123C40), Color(0xFFE30A17)),
  night('Gece', Color(0xFF0D2D31), Color(0xFFEFF8F7), Color(0xFFFFD66B)),
  green('Yeşil', Color(0xFF14593A), Color(0xFFFFFFFF), Color(0xFFFFD66B)),
  red('Kırmızı', Color(0xFFC20812), Color(0xFFFFFFFF), Color(0xFFFFFFFF));

  final String label;
  final Color paper;
  final Color ink;
  final Color numeral;
  const CardStyle(this.label, this.paper, this.ink, this.numeral);

  static CardStyle suiting(SpecialDay day) {
    if (GreetingHelper.isMemorial(day)) return night;
    return switch (day.category) {
      DayCategory.religious => green,
      DayCategory.national => red,
      _ => white,
    };
  }
}

/// Lets the visitor write a card for a day and keep it as a picture.
class GreetingCardSheet extends StatefulWidget {
  final SpecialDay day;

  const GreetingCardSheet({super.key, required this.day});

  static Future<void> show(BuildContext context, {required SpecialDay day}) =>
      showDialog<void>(
        context: context,
        builder: (_) => GreetingCardSheet(day: day),
      );

  @override
  State<GreetingCardSheet> createState() => _GreetingCardSheetState();
}

class _GreetingCardSheetState extends State<GreetingCardSheet> {
  final GlobalKey _picture = GlobalKey();
  late final _message = TextEditingController(
    text: GreetingHelper.messagesFor(widget.day).first,
  );
  late CardStyle _style = CardStyle.suiting(widget.day);
  bool _saving = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PaperDialog(
      title:
          GreetingHelper.isMemorial(widget.day) ? 'Anma kartı' : 'Tebrik kartı',
      width: 560,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RepaintBoundary(
            key: _picture,
            child: ValueListenableBuilder(
              valueListenable: _message,
              builder: (context, message, _) => GreetingCardPreview(
                day: widget.day,
                message: message.text,
                style: _style,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ChoiceTabs<CardStyle>(
            options: [
              for (final style in CardStyle.values)
                (value: style, label: style.label),
            ],
            selected: _style,
            onSelected: (style) => setState(() => _style = style),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _message,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Karttaki yazı'),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Hazırlanıyor…' : 'Resim olarak indir'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final boundary =
          _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final saved = data != null &&
          await WebActions.downloadPng(
            pngBytes: data.buffer.asUint8List(),
            fileName: '${widget.day.id}_kart.png',
            fallbackTitle: widget.day.title,
          );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            saved
                ? 'Kart indirildi.'
                : 'Kart indirilemedi. Tarayıcının indirme iznini denetle.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

/// The card itself: the day's leaf on the left, the greeting beside it.
class GreetingCardPreview extends StatelessWidget {
  final SpecialDay day;
  final String message;
  final CardStyle style;

  const GreetingCardPreview({
    super.key,
    required this.day,
    required this.message,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final date = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${day.date.day}',
            style: AppType.numeral(132, color: style.numeral)),
        const SizedBox(height: 12),
        Text(
          TurkishDateFormatter.monthAndYear(day.date),
          style: AppType.label(21, color: style.ink, strong: true),
        ),
        Text(
          day.effectiveHijriLabel,
          style: AppType.label(17, color: style.ink),
        ),
      ],
    );
    final greeting = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(day.title, style: AppType.heading(33, color: style.ink)),
        const SizedBox(height: 10),
        Text(
          keepSuffixes(message),
          style: AppType.body(17, color: style.ink),
        ),
      ],
    );

    // A picture has one size of its own, whatever text size the visitor uses.
    return MediaQuery.withNoTextScaling(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: style.paper,
          border: Border.all(color: CalendarColors.of(context).line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: LayoutBuilder(
            builder: (context, box) => box.maxWidth < 380
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [date, const SizedBox(height: 20), greeting],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      date,
                      const SizedBox(width: 28),
                      Expanded(child: greeting),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
