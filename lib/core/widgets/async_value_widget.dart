import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/error/error_mapper.dart';
import 'package:sport_xp/core/widgets/app_error_view.dart';
import 'package:sport_xp/core/widgets/app_loading_view.dart';

/// Adaptateur uniforme pour afficher un [AsyncValue<T>] Riverpod
/// en gérant chargement, erreur typée (`AppFailure`), état vide optionnel
/// et contenu nominal.
class AsyncValueWidget<T> extends StatelessWidget {
  const AsyncValueWidget({
    required this.value,
    required this.data,
    super.key,
    this.loading,
    this.onRetry,
    this.isEmpty,
    this.emptyBuilder,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final Widget Function()? loading;
  final VoidCallback? onRetry;
  final bool Function(T data)? isEmpty;
  final Widget Function()? emptyBuilder;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => loading?.call() ?? const AppLoadingView(),
      error: (error, stackTrace) => AppErrorView(
        failure: ErrorMapper.map(error, stackTrace),
        onRetry: onRetry,
      ),
      data: (resolved) {
        if (isEmpty != null && emptyBuilder != null && isEmpty!(resolved)) {
          return emptyBuilder!();
        }
        return data(resolved);
      },
    );
  }
}
