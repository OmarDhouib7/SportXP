import 'package:flutter/material.dart';
import 'package:sport_xp/core/theme/app_colors.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';

/// Avatar sportif prédéfini stocké sous forme `preset:<id>` dans `avatarUrl`.
class AvatarPreset {
  const AvatarPreset({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;

  String get storageValue => 'preset:$id';

  static const List<AvatarPreset> all = <AvatarPreset>[
    AvatarPreset(
      id: 'bolt',
      label: 'Énergie',
      icon: Icons.bolt_rounded,
      color: AppColors.xpGoldDark,
    ),
    AvatarPreset(
      id: 'runner',
      label: 'Running',
      icon: Icons.directions_run_rounded,
      color: AppColors.sportRunning,
    ),
    AvatarPreset(
      id: 'cycling',
      label: 'Vélo',
      icon: Icons.directions_bike_rounded,
      color: AppColors.sportCycling,
    ),
    AvatarPreset(
      id: 'strength',
      label: 'Force',
      icon: Icons.fitness_center_rounded,
      color: AppColors.sportStrength,
    ),
    AvatarPreset(
      id: 'swimming',
      label: 'Natation',
      icon: Icons.pool_rounded,
      color: AppColors.sportSwimming,
    ),
    AvatarPreset(
      id: 'mobility',
      label: 'Yoga',
      icon: Icons.self_improvement_rounded,
      color: AppColors.sportMobility,
    ),
  ];

  static AvatarPreset? tryParse(String? avatarUrl) {
    if (avatarUrl == null || !avatarUrl.startsWith('preset:')) {
      return null;
    }
    final id = avatarUrl.substring('preset:'.length);
    for (final preset in all) {
      if (preset.id == id) {
        return preset;
      }
    }
    return null;
  }
}

/// Widget réutilisable affichant la photo de profil :
/// - image distante si [avatarUrl] est une URL HTTP(S),
/// - badge sportif si [avatarUrl] correspond à un [AvatarPreset],
/// - initiales de l'utilisateur en repli.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    required this.initials,
    super.key,
    this.avatarUrl,
    this.radius = 34,
    this.onTap,
  });

  final String initials;
  final String? avatarUrl;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preset = AvatarPreset.tryParse(avatarUrl);
    final isNetworkUrl = avatarUrl != null &&
        (avatarUrl!.startsWith('http://') || avatarUrl!.startsWith('https://'));

    Widget avatarContent;
    if (preset != null) {
      avatarContent = CircleAvatar(
        radius: radius,
        backgroundColor: preset.color.withValues(alpha: 0.16),
        child: Icon(
          preset.icon,
          size: radius * 0.95,
          color: preset.color,
        ),
      );
    } else if (isNetworkUrl) {
      avatarContent = ClipOval(
        child: SizedBox(
          width: radius * 2,
          height: radius * 2,
          child: Image.network(
            avatarUrl!,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _InitialsAvatar(
              initials: initials,
              radius: radius,
              theme: theme,
            ),
          ),
        ),
      );
    } else {
      avatarContent = _InitialsAvatar(
        initials: initials,
        radius: radius,
        theme: theme,
      );
    }

    if (onTap == null) {
      return avatarContent;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          avatarContent,
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: theme.colorScheme.surface,
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.camera_alt_outlined,
                size: 14,
                color: theme.colorScheme.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({
    required this.initials,
    required this.radius,
    required this.theme,
  });

  final String initials;
  final double radius;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.14),
      child: Text(
        initials,
        style: theme.textTheme.headlineSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontSize: radius * 0.65,
        ),
      ),
    );
  }
}
