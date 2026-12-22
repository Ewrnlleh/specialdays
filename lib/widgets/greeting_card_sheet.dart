import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/greeting_messages.dart';
import '../core/utils/web_download.dart';
import '../models/special_day.dart';
import '../providers/special_days_providers.dart';
import 'modern_ui.dart';

class _PosterPreset {
  final String name;
  final Color bg;
  final Color fg;
  final Color accent;
  final Color border;

  const _PosterPreset({
    required this.name,
    required this.bg,
    required this.fg,
    required this.accent,
    required this.border,
  });

  static const List<_PosterPreset> all = [
    _PosterPreset(
      name: 'Fildişi Kağıt',
      bg: Color(0xFFFAF8F4),
      fg: Color(0xFF141413),
      accent: Color(0xFFC83A2B),
      border: Color(0xFFD6D0C4),
    ),
    _PosterPreset(
      name: 'Gece Mürekkebi',
      bg: Color(0xFF141413),
      fg: Color(0xFFFAF8F4),
      accent: Color(0xFFF06453),
      border: Color(0xFF2C2C2A),
    ),
    _PosterPreset(
      name: 'Selvi Yeşili',
      bg: Color(0xFF10382B),
      fg: Color(0xFFF4F8F6),
      accent: Color(0xFF7CE0BE),
      border: Color(0xFF1F5946),
    ),
    _PosterPreset(
      name: 'Anadolu Al',
      bg: Color(0xFF7A1D13),
      fg: Color(0xFFFAF8F4),
      accent: Color(0xFFF9B8AF),
      border: Color(0xFFA12A1D),
    ),
  ];
}

class GreetingCardSheet extends ConsumerStatefulWidget {
  final SpecialDay day;

  const GreetingCardSheet({
    super.key,
    required this.day,
  });

  static Future<void> show(BuildContext context, {required SpecialDay day}) {
    return showDialog<void>(
      context: context,
      builder: (_) => GreetingCardSheet(day: day),
    );
  }

  @override
  ConsumerState<GreetingCardSheet> createState() => _GreetingCardSheetState();
}

class _GreetingCardSheetState extends ConsumerState<GreetingCardSheet> {
  final GlobalKey _boundaryKey = GlobalKey();
  late final TextEditingController _messageController;
  int _styleIndex = 0;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final messages = GreetingHelper.messagesFor(widget.day);
    _messageController = TextEditingController(text: messages.first);
    _styleIndex = switch (widget.day.category) {
      DayCategory.religious => 2,
      DayCategory.national => 3,
      _ => 0,
    };
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);
    final preset = _PosterPreset.all[_styleIndex];

    return Dialog(
      backgroundColor: ed.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: ed.lineStrong),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Görsel Tebrik Kartı Oluştur',
                      style: TextStyle(
                        fontFamily: ed.serifFamily,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: ed.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: ed.inkMuted),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              RepaintBoundary(
                key: _boundaryKey,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: preset.bg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: preset.border, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${TurkishDateFormatter.fullDate(widget.day.date).toUpperCase()}  •  ${widget.day.effectiveHijriLabel.toUpperCase()}',
                        style: TextStyle(
                          fontFamily: ed.monoFamily,
                          color: preset.accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        widget.day.title,
                        style: TextStyle(
                          fontFamily: ed.serifFamily,
                          color: preset.fg,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 42,
                        height: 2,
                        color: preset.accent,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _messageController.text,
                        style: TextStyle(
                          color: preset.fg.withValues(alpha: 0.88),
                          fontSize: 15,
                          height: 1.55,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(_PosterPreset.all.length, (i) {
                  final p = _PosterPreset.all[i];
                  return EditorialPill(
                    label: p.name,
                    dotColor: p.bg == const Color(0xFFFAF8F4) ? p.accent : p.bg,
                    selected: _styleIndex == i,
                    onTap: () => setState(() => _styleIndex = i),
                  );
                }),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _messageController,
                maxLines: 3,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Kart Üzerindeki Mesaj',
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: _isSaving ? null : _downloadCard,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ed.ink,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _isSaving ? 'Hazırlanıyor...' : 'PNG Görsel Olarak İndir',
                      style: TextStyle(
                        color: ed.paper,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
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

  Future<void> _downloadCard() async {
    setState(() => _isSaving = true);
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final pngBytes = byteData.buffer.asUint8List();
      final ok = await WebActions.downloadPng(
        pngBytes: pngBytes,
        fileName: '${widget.day.id}_tebrik.png',
        fallbackTitle: widget.day.title,
      );
      if (ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tebrik kartı PNG olarak indirildi.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}
