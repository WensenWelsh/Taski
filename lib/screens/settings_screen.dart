import 'package:material_ui/material_ui.dart';

import '../core/services/notification_sound_controller.dart';
import '../core/theme/app_palette.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/neu_components.dart';
import '../widgets/sheet_drag_handle.dart';
import '../widgets/top_header.dart';
import 'about_screen.dart';
import 'appearance_screen.dart';
import 'notification_settings_screen.dart';

/// Settings screen with Appearance (live theme switcher), Notification Settings & About.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.userName,
    this.onOpenAdd,
    this.onOpenNotifications,
    this.onOpenSearch,
  });

  final String userName;
  final VoidCallback? onOpenAdd;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenSearch;

  void _openAppearance(BuildContext context) {
    Navigator.of(context).push<void>(
      TaskiPageRoute<void>(
        builder: (_) => AppearanceScreen(
          userName: userName,
          onOpenAdd: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
            onOpenAdd?.call();
          },
          onOpenNotifications: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
            onOpenNotifications?.call();
          },
          onOpenSearch: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
            onOpenSearch?.call();
          },
        ),
      ),
    );
  }

  void _openNotificationSettings(BuildContext context) {
    Navigator.of(context).push<void>(
      TaskiPageRoute<void>(
        builder: (_) => NotificationSettingsScreen(
          userName: userName,
          onOpenAdd: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
            onOpenAdd?.call();
          },
          onOpenNotifications: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
            onOpenNotifications?.call();
          },
          onOpenSearch: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
            onOpenSearch?.call();
          },
        ),
      ),
    );
  }

  void _openAbout(BuildContext context) {
    Navigator.of(context).push<void>(
      TaskiPageRoute<void>(
        builder: (_) => AboutScreen(
          userName: userName,
          onOpenAdd: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
            onOpenAdd?.call();
          },
          onOpenNotifications: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
            onOpenNotifications?.call();
          },
          onOpenSearch: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
            onOpenSearch?.call();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final AppPalette activePalette = ThemeController.current;

    return Scaffold(
      body: NeuBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: TopHeader(
                      userName: userName,
                      activeAction: HeaderAction.settings,
                      onSettingsTap: () => Navigator.of(context).pop(),
                      onAddTap: onOpenAdd,
                      onNotificationTap: onOpenNotifications,
                      onSearchTap: onOpenSearch,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: NeuPanel(
                  shadowOffset: 8,
                  shadowBlur: 20,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(34),
                  ),
                  child: Column(
                    children: <Widget>[
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 680),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const SheetDragHandle(),
                                  const SizedBox(height: 18),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              'Settings',
                                              style: TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.w700,
                                                height: 1.25,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Customize how Taski looks and feels.',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      BounceTap(
                                        scaleDown: 0.94,
                                        onTap: () =>
                                            Navigator.of(context).pop(),
                                        child: NeuPanel(
                                          shadowOffset: 3,
                                          shadowBlur: 7,
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 18,
                                            vertical: 8,
                                          ),
                                          child: Text(
                                            'Back',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.limeSprout,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),
                                  FadeSlideIn(
                                    delay: const Duration(milliseconds: 50),
                                    child: _SettingsMenuTile(
                                      icon: Icons.palette_rounded,
                                      title: 'Appearance',
                                      subtitle:
                                          '${activePalette.name} • ${activePalette.isDark ? 'Dark' : 'Light'} theme',
                                      trailing: _PaletteDotPreview(
                                        palette: activePalette,
                                      ),
                                      highlight: true,
                                      onTap: () => _openAppearance(context),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FadeSlideIn(
                                    delay: const Duration(milliseconds: 110),
                                    child: ListenableBuilder(
                                      listenable:
                                          NotificationSoundController.instance,
                                      builder: (BuildContext context, _) {
                                        final NotificationSoundController
                                            soundCtrl =
                                            NotificationSoundController
                                                .instance;
                                        final int activeCount =
                                            soundCtrl.activePriorityCount;
                                        return _SettingsMenuTile(
                                          icon: Icons
                                              .notifications_active_rounded,
                                          title: 'Notification Settings',
                                          subtitle: soundCtrl.masterEnabled
                                              ? '$activeCount of 3 priority sounds active'
                                              : 'All alert sounds muted',
                                          trailing: NeuInset(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            isFocused: soundCtrl.masterEnabled,
                                            child: Text(
                                              soundCtrl.masterEnabled
                                                  ? 'On'
                                                  : 'Muted',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: soundCtrl.masterEnabled
                                                    ? AppColors.limeSprout
                                                    : AppColors.textSecondary,
                                              ),
                                            ),
                                          ),
                                          onTap: () =>
                                              _openNotificationSettings(
                                            context,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FadeSlideIn(
                                    delay: const Duration(milliseconds: 170),
                                    child: _SettingsMenuTile(
                                      icon: Icons.info_outline_rounded,
                                      title: 'About',
                                      subtitle: 'Taski version, team & credits',
                                      trailing: NeuInset(
                                        borderRadius: BorderRadius.circular(12),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        child: Text(
                                          'v1.0.0',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      onTap: () => _openAbout(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      SafeArea(
                        top: false,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 680),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(24, 8, 24, 18),
                              child: BounceTap(
                                scaleDown: 0.97,
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  width: double.infinity,
                                  height: 52,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.limeSprout,
                                    borderRadius: BorderRadius.circular(26),
                                    boxShadow: NeuStyle.limeGlow(
                                      offset: 3,
                                      blur: 12,
                                    ),
                                  ),
                                  child: Text(
                                    'Done',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.onPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsMenuTile extends StatelessWidget {
  const _SettingsMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return BounceTap(
      scaleDown: 0.975,
      onTap: onTap,
      child: NeuPanel(
        shadowOffset: 4,
        shadowBlur: 11,
        useLimeRim: highlight,
        borderRadius: BorderRadius.circular(22),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: <Widget>[
            NeuInset(
              width: 46,
              height: 46,
              borderRadius: BorderRadius.circular(14),
              isFocused: highlight,
              child: Icon(
                icon,
                size: 22,
                color: highlight ? AppColors.limeSprout : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            trailing,
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: highlight ? AppColors.limeSprout : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _PaletteDotPreview extends StatelessWidget {
  const _PaletteDotPreview({required this.palette});

  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 22,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 0,
            top: 1,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: palette.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: palette.shadowLight,
                  width: 1.2,
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 1,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: palette.accent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: palette.surface,
                  width: 1.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
