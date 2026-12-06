import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/utils/formatters.dart';
import 'package:sport_xp/core/xp/xp_progress_stats.dart';

/// Graphique en barres des points XP cumulés jour par jour sur les 7 derniers jours.
class XpTimelineChart extends StatelessWidget {
  const XpTimelineChart({
    required this.points,
    super.key,
  });

  final List<DailyXpPoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final maxXp = points.fold<int>(0, (m, p) => math.max(m, p.xp));
    final safeMax = math.max(maxXp, 50);

    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: points.map((point) {
          final ratio = (point.xp / safeMax).clamp(0.0, 1.0);
          final barHeight = point.xp > 0 ? math.max(12.0, 92.0 * ratio) : 6.0;
          final barColor = point.xp > 0
              ? theme.colorScheme.primary
              : sportTheme.surfaceElevated;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Text(
                    point.xp > 0 ? '${point.xp}' : '',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: sportTheme.xpAccent,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AnimatedContainer(
                    duration: AppSpacing.animNormal,
                    curve: Curves.easeOutCubic,
                    height: barHeight,
                    width: 22,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    AppFormatters.weekdayShort(point.date),
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          );
        }).toList(growable: false),
      ),
    );
  }
}
