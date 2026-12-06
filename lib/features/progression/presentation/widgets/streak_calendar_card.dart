import 'package:flutter/material.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/utils/formatters.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/xp/streak_calculator.dart';

/// Carte interactive combinant le suivi des streaks bienveillants
/// et le calendrier mensuel d'activité.
class StreakCalendarCard extends StatefulWidget {
  const StreakCalendarCard({
    required this.streakStatus,
    super.key,
  });

  final StreakStatus streakStatus;

  @override
  State<StreakCalendarCard> createState() => _StreakCalendarCardState();
}

class _StreakCalendarCardState extends State<StreakCalendarCard> {
  static const List<String> _monthNames = <String>[
    'Janvier',
    'Février',
    'Mars',
    'Avril',
    'Mai',
    'Juin',
    'Juillet',
    'Août',
    'Septembre',
    'Octobre',
    'Novembre',
    'Décembre',
  ];

  static const List<String> _weekdayHeaders = <String>[
    'L',
    'M',
    'M',
    'J',
    'V',
    'S',
    'D',
  ];

  late DateTime _visibleMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _visibleMonth = DateTime(now.year, now.month);
  }

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final status = widget.streakStatus;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysInMonth =
        DateUtils.getDaysInMonth(_visibleMonth.year, _visibleMonth.month);
    final firstWeekdayOffset =
        DateTime(_visibleMonth.year, _visibleMonth.month).weekday - 1;
    final totalCells = firstWeekdayOffset + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    final selectedSummary = status.daysByDate[_selectedDate];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.local_fire_department_rounded,
                color: sportTheme.streakAccent,
                size: AppSpacing.iconLg,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Régularité & Calendrier',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            status.encouragementMessage,
            style: theme.textTheme.bodySmall?.copyWith(
              color: sportTheme.recoveryAccent,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: _StreakMetricPill(
                  label: 'Série active',
                  value: '${status.currentDayStreak} j',
                  color: sportTheme.streakAccent,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StreakMetricPill(
                  label: 'Record',
                  value: '${status.bestDayStreak} j',
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StreakMetricPill(
                  label: 'Semaines saines',
                  value: '${status.healthyWeekStreak}',
                  color: sportTheme.recoveryAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              IconButton(
                onPressed: () => _changeMonth(-1),
                tooltip: 'Mois précédent',
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Text(
                '${_monthNames[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                style: theme.textTheme.titleSmall,
              ),
              IconButton(
                onPressed: () => _changeMonth(1),
                tooltip: 'Mois suivant',
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: _weekdayHeaders
                .map(
                  (label) => Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: theme.textTheme.labelSmall,
                      ),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.xs),
          ...List<Widget>.generate(rowCount, (row) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                children: List<Widget>.generate(7, (col) {
                  final cellIndex = row * 7 + col;
                  final dayNumber = cellIndex - firstWeekdayOffset + 1;
                  if (dayNumber < 1 || dayNumber > daysInMonth) {
                    return const Expanded(child: SizedBox(height: 36));
                  }

                  final date = DateTime(
                    _visibleMonth.year,
                    _visibleMonth.month,
                    dayNumber,
                  );
                  final summary = status.daysByDate[date];
                  final isToday = date == today;
                  final isSelected = date == _selectedDate;

                  Color? fill;
                  Color textColor = theme.colorScheme.onSurface;
                  if (summary != null) {
                    if (summary.hasStandardSession) {
                      fill = theme.colorScheme.primary;
                      textColor = theme.colorScheme.onPrimary;
                    } else if (summary.hasRecoverySession) {
                      fill = sportTheme.recoveryAccent;
                      textColor = Colors.white;
                    }
                  }

                  return Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _selectedDate = date),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      child: Container(
                        height: 36,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: fill ??
                              (isSelected
                                  ? sportTheme.surfaceElevated
                                  : Colors.transparent),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusSm),
                          border: isSelected
                              ? Border.all(
                                  color: theme.colorScheme.primary,
                                  width: 1.6,
                                )
                              : isToday
                                  ? Border.all(
                                      color: sportTheme.xpAccent,
                                      width: 1.2,
                                    )
                                  : null,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            Text(
                              '$dayNumber',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: textColor,
                              ),
                            ),
                            if (summary != null &&
                                summary.hasRecoverySession &&
                                summary.hasStandardSession)
                              Positioned(
                                bottom: 3,
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: sportTheme.recoveryBackground,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              _LegendDot(
                color: theme.colorScheme.primary,
                label: 'Séance sportive',
              ),
              const SizedBox(width: AppSpacing.md),
              _LegendDot(
                color: sportTheme.recoveryAccent,
                label: 'Mobilité / Récupération',
              ),
            ],
          ),
          const Divider(height: AppSpacing.lg),
          if (selectedSummary != null)
            Text(
              '${AppFormatters.shortDate(_selectedDate)} : '
              '${selectedSummary.sessionsCount} séance${selectedSummary.sessionsCount > 1 ? 's' : ''} · '
              '${AppFormatters.duration(selectedSummary.totalDuration)} · '
              '+${selectedSummary.totalXp} XP',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            )
          else
            Text(
              '${AppFormatters.shortDate(_selectedDate)} : Jour de repos — la récupération fait partie de votre progression.',
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _StreakMetricPill extends StatelessWidget {
  const _StreakMetricPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(color: color),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
