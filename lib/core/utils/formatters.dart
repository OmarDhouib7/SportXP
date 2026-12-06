import 'package:intl/intl.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/sports/sport_definition.dart';

/// Utilitaires centralisés de formatage des durées, dates et métriques sportives.
abstract final class AppFormatters {
  static String duration(Duration duration) {
    final totalMinutes = duration.inMinutes;
    if (totalMinutes < 60) {
      return '$totalMinutes min';
    }
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (minutes == 0) {
      return '${hours}h';
    }
    return '${hours}h ${minutes.toString().padLeft(2, '0')}';
  }

  static String shortDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    return DateFormat('dd/MM/yyyy').format(local);
  }

  static String dateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    return DateFormat('dd/MM/yyyy · HH:mm').format(local);
  }

  static String weekdayShort(DateTime dateTime) {
    final local = dateTime.toLocal();
    return switch (local.weekday) {
      DateTime.monday => 'Lun',
      DateTime.tuesday => 'Mar',
      DateTime.wednesday => 'Mer',
      DateTime.thursday => 'Jeu',
      DateTime.friday => 'Ven',
      DateTime.saturday => 'Sam',
      DateTime.sunday => 'Dim',
      _ => '',
    };
  }

  static String metricValue(double value, SportMetricDefinition metric) {
    final formatted = metric.allowsDecimal && value % 1 != 0
        ? value.toStringAsFixed(1)
        : value.round().toString();
    return '$formatted ${metric.unitSymbol}';
  }

  /// Résume en une ligne lisible les données spécifiques d'une séance.
  static String activitySpecificSummary(
    ActivitySession session,
    SportDefinition sport,
  ) {
    if (sport.supportsStructuredExercises) {
      final exercises = session.strengthExercises;
      final sets = session.metrics['sets']?.round();
      final reps = session.metrics['repetitions']?.round();
      if (exercises.isNotEmpty) {
        final parts = <String>[
          '${exercises.length} ex.',
          if (sets != null && sets > 0) '$sets séries',
          if (reps != null && reps > 0) '$reps reps',
        ];
        return parts.join(' · ');
      }
    }

    final sessionType = session.sessionType;
    if (sessionType != null) {
      return sessionType;
    }

    final primary = sport.primaryMetric;
    if (primary != null) {
      final value = session.metrics[primary.id];
      if (value != null && value > 0) {
        return metricValue(value, primary);
      }
    }

    return session.effort.label;
  }
}
