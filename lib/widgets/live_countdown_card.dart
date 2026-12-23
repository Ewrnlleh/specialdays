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

    final bg = isDark ? const Color(0xFF151E2E) : const Color(0xFF0F172A);
    const fg = Color(0xFFFFFFFF);
    const subtitleColor = Color(0xFFE2E8F0);
    final hairline = Colors.white.withValues(alpha: 0.22);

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
              color: isDark ? ed.lineStrong : const Color(0xFF0F172A),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 28),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 760;

              final infoBlock = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF87171),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'Sıradaki Özel Gün • ${day.category.label}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFCA5A5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    day.title,
                    style: TextStyle(
                      fontSize: isWide ? 34 : 26,
                      fontWeight: FontWeight.w800,
                      color: fg,
                      height: 1.18,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${TurkishDateFormatter.fullDateWithWeekday(day.date)}  •  '
                    'Hicrî: ${day.effectiveHijriLabel}'
                    '${day.holidayDuration.isOfficial ? '  •  ${day.holidayDuration.label}' : ''}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: subtitleColor,
                      height: 1.4,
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
                      child: const Text(
                        'Bugün Kutlanıyor!',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: fg,
                        ),
                      ),
                    )
                  : Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 20 : 10,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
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
      height: compact ? 36 : 46,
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
            color: Colors.white,
            fontSize: isWide ? 36 : 26,
            fontWeight: FontWeight.w800,
            height: 1.05,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFCBD5E1),
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );

    if (isWide) {
      return SizedBox(width: 66, child: cell);
    }
    return Expanded(child: cell);
  }
}
