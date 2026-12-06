import 'package:flutter/material.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';

/// Gabarit de page standardisé assurant marges cohérentes, `SafeArea`
/// et défilement optionnel.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    super.key,
    this.title,
    this.actions,
    this.floatingActionButton,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.pageHorizontal,
      vertical: AppSpacing.pageVertical,
    ),
    this.scrollable = false,
    this.showAppBar = true,
  });

  final Widget body;
  final String? title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final EdgeInsetsGeometry padding;
  final bool scrollable;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final paddedBody = Padding(padding: padding, child: body);

    return Scaffold(
      appBar: showAppBar && (title != null || actions != null)
          ? AppBar(
              title: title != null ? Text(title!) : null,
              actions: actions,
            )
          : null,
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        child: scrollable
            ? SingleChildScrollView(child: paddedBody)
            : paddedBody,
      ),
    );
  }
}
