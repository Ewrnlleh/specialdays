import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../models/countdown_snapshot.dart';
import '../providers/special_days_providers.dart';

class LiveCountdownCard extends ConsumerWidget {
  final CountdownSnapshot snapshot;
  final VoidCallback? onTap;
  final VoidCallback? onPrevTarget;
  final VoidCallback? onNextTarget;
  final String? targetPositionLabel;

  const LiveCountdownCard({
    super.key,
    required this.snapshot,
    this.onTap,
    this.onPrevTarget,
    this.onNextTarget,
    this.targetPositionLabel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useFonts = ref.watch(useGoogleFontsProvider);
    final ed = EditorialStyle.of(context, useGoogleFonts: useFonts);
    final day = snapshot.targetDay;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F172A),
            Color(0xFF17223B),
          ],
        ),
        border: Border.all(color: const Color(0xFF283652)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.16),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -80,
            top: -80,
            width: 280,
            height: 280,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFEF4444).withValues(alpha: 0.18),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 26,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 780;

                    final topEyebrow = Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFFEF4444).withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFFF87171)
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            'Sıradaki • ${day.category.label}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFFCA5A5),
                            ),
                          ),
                        ),
                        if (onPrevTarget != null || onNextTarget != null) ...[
                          const Spacer(),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _StepperBtn(
                                  icon: Icons.chevron_left_rounded,
                                  tooltip: 'Önceki Yaklaşan Gün',
                                  onTap: onPrevTarget,
                                ),
                                if (targetPositionLabel != null)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    child: Text(
                                      targetPositionLabel!,
                                      style: TextStyle(
                                        fontFamily: ed.monoFamily,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFFCBD5E1),
                                      ),
                                    ),
                                  ),
                                _StepperBtn(
                                  icon: Icons.chevron_right_rounded,
                                  tooltip: 'Sonraki Yaklaşan Gün',
                                  onTap: onNextTarget,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    );

                    final infoBlock = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isWide) ...[
                          topEyebrow,
                          const SizedBox(height: 14),
                        ] else ...[
                          topEyebrow,
                          const SizedBox(height: 14),
                        ],
                        Text(
                          day.title,
                          style: TextStyle(
                            fontSize: isWide ? 34 : 25,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.16,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${TurkishDateFormatter.fullDateWithWeekday(day.date)}  •  '
                          'Hicrî ${day.effectiveHijriLabel}'
                          '${day.holidayDuration.isOfficial ? '  •  ${day.holidayDuration.label}' : ''}',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFCBD5E1),
                            height: 1.4,
                          ),
                        ),
                      ],
                    );

                    final clockBlock = snapshot.isToday
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 18,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18),
                              ),
                            ),
                            child: const Text(
                              'Bugün Kutlanıyor',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : Row(
                            mainAxisSize:
                                isWide ? MainAxisSize.min : MainAxisSize.max,
                            children: [
                              _ClockTile(
                                value: snapshot.days.toString().padLeft(2, '0'),
                                label: 'GÜN',
                                monoFamily: ed.monoFamily,
                                isWide: isWide,
                              ),
                              const SizedBox(width: 8),
                              _ClockTile(
                                value:
                                    snapshot.hours.toString().padLeft(2, '0'),
                                label: 'SAAT',
                                monoFamily: ed.monoFamily,
                                isWide: isWide,
                              ),
                              const SizedBox(width: 8),
                              _ClockTile(
                                value:
                                    snapshot.minutes.toString().padLeft(2, '0'),
                                label: 'DAKİKA',
                                monoFamily: ed.monoFamily,
                                isWide: isWide,
                              ),
                              const SizedBox(width: 8),
                              _ClockTile(
                                value:
                                    snapshot.seconds.toString().padLeft(2, '0'),
                                label: 'SANİYE',
                                monoFamily: ed.monoFamily,
                                isWide: isWide,
                              ),
                            ],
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
                        const SizedBox(height: 20),
                        SizedBox(width: double.infinity, child: clockBlock),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const _StepperBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 32,
          height: 30,
          child: Icon(
            icon,
            size: 18,
            color: onTap == null
                ? Colors.white.withValues(alpha: 0.25)
                : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _ClockTile extends StatelessWidget {
  final String value;
  final String label;
  final String? monoFamily;
  final bool isWide;

  const _ClockTile({
    required this.value,
    required this.label,
    required this.monoFamily,
    required this.isWide,
  });

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      padding: EdgeInsets.symmetric(
        vertical: isWide ? 14 : 12,
        horizontal: isWide ? 12 : 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: monoFamily,
              color: Colors.white,
              fontSize: isWide ? 34 : 24,
              fontWeight: FontWeight.w800,
              height: 1.05,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );

    if (isWide) {
      return SizedBox(width: 78, child: tile);
    }
    return Expanded(child: tile);
  }
}
