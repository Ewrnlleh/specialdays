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
      name: 'Açık Kağıt',
      bg: Color(0xFFFFFFFF),
      fg: Color(0xFF0F172A),
      accent: Color(0xFFB91C1C),
      border: Color(0xFFCBD5E1),
    ),
    _PosterPreset(
      name: 'Gece Mürekkebi',
      bg: Color(0xFF0F172A),
      fg: Color(0xFFF8FAFC),
      accent: Color(0xFFF87171),
      border: Color(0xFF334155),
    ),
    _PosterPreset(
      name: 'Selvi Yeşili',
      bg: Color(0xFF064E3B),
      fg: Color(0xFFF8FAFC),
      accent: Color(0xFF6EE7B7),
      border: Color(0xFF047857),
    ),
    _PosterPreset(
      name: 'Anadolu Al',
      bg: Color(0xFF7F1D1D),
      fg: Color(0xFFF8FAFC),
      accent: Color(0xFFFCA5A5),
      border: Color(0xFF991B1B),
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
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        color: ed.ink,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: ed.inkSecondary),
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
                        '${TurkishDateFormatter.fullDate(widget.day.date)}  •  Hicrî ${widget.day.effectiveHijriLabel}',
                        style: TextStyle(
                          fontFamily: ed.monoFamily,
                          color: preset.accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        widget.day.title,
                        style: TextStyle(
                          color: preset.fg,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 44,
                        height: 3,
                        color: preset.accent,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _messageController.text,
                        style: TextStyle(
                          color: preset.fg.withValues(alpha: 0.96),
                          fontSize: 16.5,
                          height: 1.6,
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
                    dotColor: p.bg == const Color(0xFFFFFFFF) ? p.accent : p.bg,
                    selected: _styleIndex == i,
                    onTap: () => setState(() => _styleIndex = i),
                  );
                }),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _messageController,
                maxLines: 3,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                  color: ed.ink,
                ),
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
                        fontSize: 15,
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
