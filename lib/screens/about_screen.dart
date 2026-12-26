import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_assets.dart';
import '../core/theme/app_palette.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/neu_components.dart';
import '../widgets/sheet_drag_handle.dart';
import '../widgets/top_header.dart';

/// About screen showcasing Taski identity, highlights, team credits & tech info.
class AboutScreen extends StatelessWidget {
  const AboutScreen({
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

  static const String _repoUrl = 'https://github.com/WensenWelsh/Taski';
  static const String _appVersion = 'v1.0.0';

  void _copyRepoUrl(BuildContext context) {
    Clipboard.setData(const ClipboardData(text: _repoUrl));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('GitHub repository link copied to clipboard.'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: ThemeController.current.barrierColor,
      builder: (BuildContext dialogContext) {
        Theme.of(dialogContext);
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: NeuPanel(
              shadowOffset: 8,
              shadowBlur: 18,
              borderRadius: BorderRadius.circular(28),
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Privacy & Data',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Taski currently stores your tasks, selected color palette, and alert sound preferences locally in your active app session. No personal data is sent to external servers.',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.48,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: BounceTap(
                      scaleDown: 0.94,
                      onTap: () => Navigator.of(dialogContext).pop(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.limeSprout,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: NeuStyle.limeGlow(offset: 2, blur: 8),
                        ),
                        child: Text(
                          'Got it',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final AppPalette palette = ThemeController.current;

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
                                              'About',
                                              style: TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.w700,
                                                height: 1.25,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Learn more about Taski & our team.',
                                              style: TextStyle(
                                                fontSize: 13.5,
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
                                  const SizedBox(height: 20),
                                  FadeSlideIn(
                                    delay: const Duration(milliseconds: 50),
                                    child: AmbientPurpleCard(
                                      padding: const EdgeInsets.all(20),
                                      child: Row(
                                        children: <Widget>[
                                          Container(
                                            width: 68,
                                            height: 68,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: palette.surface,
                                              boxShadow: NeuStyle.softRaised(
                                                offset: 4,
                                                blur: 10,
                                              ),
                                            ),
                                            padding: const EdgeInsets.all(8),
                                            child: Image.asset(
                                              AppAssets.mascotOpening,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Row(
                                                  children: <Widget>[
                                                    Flexible(
                                                      child: Text(
                                                        'Taski',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 24,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: AppColors
                                                              .textPrimary,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 8,
                                                        vertical: 3,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: AppColors
                                                            .limeSprout,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                      ),
                                                      child: Text(
                                                        _appVersion,
                                                        style: TextStyle(
                                                          fontSize: 10.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: AppColors
                                                              .onPrimary,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  'Smart Task & Priority Reminder',
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                    color: AppColors.limeSprout,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  'Neumorphism • ${palette.name}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  FadeSlideIn(
                                    delay: const Duration(milliseconds: 100),
                                    child: NeuPanel(
                                      shadowOffset: 4,
                                      shadowBlur: 10,
                                      borderRadius: BorderRadius.circular(22),
                                      padding: const EdgeInsets.all(16),
                                      child: Text(
                                        'Taski helps students and everyday planners organize coursework, track deadlines by priority, customize alert sounds per urgency level, and switch effortlessly between 10 curated dark and light themes.',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          height: 1.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  Text(
                                    'Highlights',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  LayoutBuilder(
                                    builder: (
                                      BuildContext context,
                                      BoxConstraints constraints,
                                    ) {
                                      final int cols =
                                          constraints.maxWidth >= 520 ? 4 : 2;
                                      final double textScale =
                                          MediaQuery.textScalerOf(context)
                                              .scale(1.0);
                                      final double ratio = textScale > 1.15
                                          ? (cols == 4 ? 0.92 : 1.25)
                                          : (cols == 4 ? 1.1 : 1.42);
                                      return GridView.count(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        crossAxisCount: cols,
                                        crossAxisSpacing: 10,
                                        mainAxisSpacing: 10,
                                        childAspectRatio: ratio,
                                        children: const <Widget>[
                                          _HighlightTile(
                                            value: '14+',
                                            label: 'Screens',
                                            icon: Icons.layers_rounded,
                                          ),
                                          _HighlightTile(
                                            value: '10',
                                            label: 'Color Themes',
                                            icon: Icons.palette_rounded,
                                          ),
                                          _HighlightTile(
                                            value: '6',
                                            label: 'Alert Tones',
                                            icon: Icons.music_note_rounded,
                                          ),
                                          _HighlightTile(
                                            value: 'Multi',
                                            label: 'Device Ready',
                                            icon: Icons.devices_rounded,
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 22),
                                  Text(
                                    'Meet the Team',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  NeuPanel(
                                    shadowOffset: 4,
                                    shadowBlur: 11,
                                    borderRadius: BorderRadius.circular(22),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 14,
                                    ),
                                    child: Column(
                                      children: <Widget>[
                                        const _TeamMemberRow(
                                          initials: 'C',
                                          name: 'Cahya',
                                          role:
                                              'Auth, Welcome, Neumorphism Redesign, Appearance & Settings',
                                          accent: Color(0xFF6FD98B),
                                        ),
                                        Divider(
                                          height: 22,
                                          color: AppColors.divider,
                                        ),
                                        const _TeamMemberRow(
                                          initials: 'D',
                                          name: 'Dafa',
                                          role:
                                              'Main Dashboard, Statistics, Schedule & Account',
                                          accent: Color(0xFFFFD15C),
                                        ),
                                        Divider(
                                          height: 22,
                                          color: AppColors.divider,
                                        ),
                                        const _TeamMemberRow(
                                          initials: 'R',
                                          name: 'Rheka',
                                          role:
                                              'Task CRUD, Notifications Center & Search',
                                          accent: Color(0xFFFF7A6B),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  Text(
                                    'App Information',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  NeuInset(
                                    borderRadius: BorderRadius.circular(20),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    child: Column(
                                      children: <Widget>[
                                        const _InfoRow(
                                          label: 'Version',
                                          value: '1.0.0 (Build 1)',
                                        ),
                                        Divider(
                                          height: 18,
                                          color: AppColors.divider,
                                        ),
                                        const _InfoRow(
                                          label: 'Framework',
                                          value: 'Flutter & Dart',
                                        ),
                                        Divider(
                                          height: 18,
                                          color: AppColors.divider,
                                        ),
                                        const _InfoRow(
                                          label: 'Audio Engine',
                                          value: 'audioplayers 6.8',
                                        ),
                                        Divider(
                                          height: 18,
                                          color: AppColors.divider,
                                        ),
                                        const _InfoRow(
                                          label: 'Project',
                                          value: 'Semester 5 UAS',
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: BounceTap(
                                          scaleDown: 0.96,
                                          onTap: () => _copyRepoUrl(context),
                                          child: NeuPanel(
                                            shadowOffset: 3,
                                            shadowBlur: 8,
                                            borderRadius:
                                                BorderRadius.circular(18),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 12,
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: <Widget>[
                                                Icon(
                                                  Icons.code_rounded,
                                                  size: 17,
                                                  color: AppColors.limeSprout,
                                                ),
                                                const SizedBox(width: 6),
                                                Flexible(
                                                  child: Text(
                                                    'Copy GitHub',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: BounceTap(
                                          scaleDown: 0.96,
                                          onTap: () =>
                                              _showPrivacyDialog(context),
                                          child: NeuPanel(
                                            shadowOffset: 3,
                                            shadowBlur: 8,
                                            borderRadius:
                                                BorderRadius.circular(18),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 12,
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: <Widget>[
                                                Icon(
                                                  Icons.shield_outlined,
                                                  size: 17,
                                                  color: AppColors.limeSprout,
                                                ),
                                                const SizedBox(width: 6),
                                                Flexible(
                                                  child: Text(
                                                    'Privacy & Data',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 18),
                                  Center(
                                    child: Text(
                                      'Built by Taski Team • © 2026',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textMuted,
                                      ),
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
                                    'Back to Settings',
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

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return NeuInset(
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.limeSprout),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamMemberRow extends StatelessWidget {
  const _TeamMemberRow({
    required this.initials,
    required this.name,
    required this.role,
    required this.accent,
  });

  final String initials;
  final String name;
  final String role;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Row(
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(13),
            boxShadow: NeuStyle.softRaised(offset: 2, blur: 6),
          ),
          child: Text(
            initials,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.cardDarkText,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                name,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                role,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
