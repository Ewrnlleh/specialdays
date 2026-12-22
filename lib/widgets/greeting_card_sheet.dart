import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/greeting_messages.dart';
import '../models/special_day.dart';

class _CardVisualStyle {
  final String name;
  final List<Color> gradient;
  final Color accent;

  const _CardVisualStyle({
    required this.name,
    required this.gradient,
    required this.accent,
  });

  static const List<_CardVisualStyle> presets = [
    _CardVisualStyle(
      name: 'Zümrüt',
      gradient: [Color(0xFF065F46), Color(0xFF022C22)],
      accent: Color(0xFF6EE7B7),
    ),
    _CardVisualStyle(
      name: 'Cumhuriyet',
      gradient: [Color(0xFFB91C1C), Color(0xFF450A0A)],
      accent: Color(0xFFFCA5A5),
    ),
    _CardVisualStyle(
      name: 'Lacivert',
      gradient: [Color(0xFF1E3A8A), Color(0xFF0F172A)],
      accent: Color(0xFF93C5FD),
    ),
    _CardVisualStyle(
      name: 'Kehribar',
      gradient: [Color(0xFFB45309), Color(0xFF451A03)],
      accent: Color(0xFFFCD34D),
    ),
  ];
}

class GreetingCardSheet extends StatefulWidget {
  final SpecialDay day;

  const GreetingCardSheet({
    super.key,
    required this.day,
  });

  static Future<void> show(BuildContext context, {required SpecialDay day}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => GreetingCardSheet(day: day),
    );
  }

  @override
  State<GreetingCardSheet> createState() => _GreetingCardSheetState();
}

class _GreetingCardSheetState extends State<GreetingCardSheet> {
  final GlobalKey _boundaryKey = GlobalKey();
  late final TextEditingController _messageController;
  late int _styleIndex;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    final messages = GreetingHelper.messagesFor(widget.day);
    _messageController = TextEditingController(text: messages.first);
    _styleIndex = switch (widget.day.category) {
      DayCategory.national => 1,
      DayCategory.religious => 0,
      DayCategory.publicHoliday => 3,
      _ => 2,
    };
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = _CardVisualStyle.presets[_styleIndex];
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Görsel Tebrik Kartı Oluştur',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              RepaintBoundary(
                key: _boundaryKey,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: style.gradient,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${TurkishDateFormatter.fullDate(widget.day.date)} • ${widget.day.effectiveHijriLabel}',
                          style: TextStyle(
                            color: style.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.day.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _messageController.text,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 14,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 14,
                            color: style.accent,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Özel Günler Takvimi',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: List.generate(_CardVisualStyle.presets.length, (i) {
                  final preset = _CardVisualStyle.presets[i];
                  return ChoiceChip(
                    avatar: CircleAvatar(
                      backgroundColor: preset.gradient.first,
                      radius: 8,
                    ),
                    label: Text(preset.name),
                    selected: _styleIndex == i,
                    onSelected: (_) => setState(() => _styleIndex = i),
                  );
                }),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _messageController,
                maxLines: 3,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Kart Mesajı',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSharing ? null : _shareAsImage,
                  icon: _isSharing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.ios_share_rounded),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _isSharing ? 'Hazırlanıyor...' : 'Görsel Olarak Paylaş',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareAsImage() async {
    setState(() => _isSharing = true);
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final pngBytes = byteData.buffer.asUint8List();
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              pngBytes,
              mimeType: 'image/png',
            ),
          ],
          fileNameOverrides: ['${widget.day.id}_tebrik.png'],
          subject: widget.day.title,
        ),
      );
    } catch (_) {
      await SharePlus.instance.share(
        ShareParams(
          text: '${widget.day.title}\n\n${_messageController.text}',
          subject: widget.day.title,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }
}
