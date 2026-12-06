import 'package:flutter/material.dart';
import 'package:sport_xp/core/widgets/app_empty_view.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';

/// Coque de l'onglet Progression XP & Régularité (Phase fondation).
class ProgressionScreen extends StatelessWidget {
  const ProgressionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Progression XP',
      body: AppEmptyView(
        icon: Icons.insights_rounded,
        title: 'Module Progression prêt',
        subtitle:
            'Les contrats UserProgression, XpTransaction et ConsistencyStatus '
            'sont prêts pour l’intégration des phases suivantes.',
      ),
    );
  }
}
