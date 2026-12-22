import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../models/countdown_snapshot.dart';
import '../providers/special_days_providers.dart';

class LiveCountdownCard extends ConsumerWidget {
  final CountdownSnapshot snapshot;
  final VoidCallback? onTap;

  const LiveCountdownCard({
    super.key,
    required this.snapshot,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final day = snapshot.targetDay;

    // Inverted architectural poster: deep obsidian ink surface in light mode,
    // crisp elevated dark slate with vermilion rule in dark mode.
    final bg = isDark ? const Color(0xFF16181E) : const Color(0xFF141413);
    const fg = Color(0xFFFAF8F4);
    final muted = Colors.white.withValues(alpha: 0.65);
    final hairline = Colors.white.withValues(alpha: 0.14);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? ed.lineStrong : const Color(0xFF141413),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 28),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 740;

              final infoBlock = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE05241),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'SIRADAKİ ÖZEL GÜN • ${day.category.label.toUpperCase()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: ed.monoFamily,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: const Color(0xFFF28B7E),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    day.title,
                    style: TextStyle(
                      fontFamily: ed.serifFamily,
                      fontSize: isWide ? 36 : 28,
                      fontWeight: FontWeight.w700,
                      color: fg,
                      height: 1.12,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${TurkishDateFormatter.fullDateWithWeekday(day.date)}  •  '
                    'Hicrî: ${day.effectiveHijriLabel}'
                    '${day.holidayDuration.isOfficial ? '  •  ${day.holidayDuration.label}' : ''}',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: muted,
                    ),
                  ),
                ],
              );

              final clockBlock = snapshot.isToday
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: hairline),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'BUGÜN KUTLANIYOR',
                        style: TextStyle(
                          fontFamily: ed.monoFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: fg,
                        ),
                      ),
                    )
                  : Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 18 : 10,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: hairline),
                      ),
                      child: Row(
                        mainAxisSize:
                            isWide ? MainAxisSize.min : MainAxisSize.max,
                        children: [
                          _ClockCell(
                            value: snapshot.days.toString().padLeft(2, '0'),
                            label: 'GÜN',
                            monoFamily: ed.monoFamily,
                            isWide: isWide,
                          ),
                          _ClockDivider(color: hairline, compact: !isWide),
                          _ClockCell(
                            value: snapshot.hours.toString().padLeft(2, '0'),
                            label: 'SAAT',
                            monoFamily: ed.monoFamily,
                            isWide: isWide,
                          ),
                          _ClockDivider(color: hairline, compact: !isWide),
                          _ClockCell(
                            value: snapshot.minutes.toString().padLeft(2, '0'),
                            label: 'DAKİKA',
                            monoFamily: ed.monoFamily,
                            isWide: isWide,
                          ),
                          _ClockDivider(color: hairline, compact: !isWide),
                          _ClockCell(
                            value: snapshot.seconds.toString().padLeft(2, '0'),
                            label: 'SANİYE',
                            monoFamily: ed.monoFamily,
                            isWide: isWide,
                          ),
                        ],
                      ),
                    );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: infoBlock),
                    const SizedBox(width: 28),
                    clockBlock,
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  infoBlock,
                  const SizedBox(height: 22),
                  SizedBox(width: double.infinity, child: clockBlock),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ClockDivider extends StatelessWidget {
  final Color color;
  final bool compact;

  const _ClockDivider({
    required this.color,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: compact ? 34 : 44,
      margin: EdgeInsets.symmetric(horizontal: compact ? 6 : 14),
      color: color,
    );
  }
}

class _ClockCell extends StatelessWidget {
  final String value;
  final String label;
  final String? monoFamily;
  final bool isWide;

  const _ClockCell({
    required this.value,
    required this.label,
    required this.monoFamily,
    required this.isWide,
  });

  @override
  Widget build(BuildContext context) {
    final cell = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: monoFamily,
            color: const Color(0xFFFAF8F4),
            fontSize: isWide ? 36 : 26,
            fontWeight: FontWeight.w800,
            height: 1.05,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontFamily: monoFamily,
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );

    if (isWide) {
      return SizedBox(width: 64, child: cell);
    }
    return Expanded(child: cell);
  }
}
