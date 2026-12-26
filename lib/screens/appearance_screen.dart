import 'package:material_ui/material_ui.dart';

import '../core/theme/app_palette.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/neu_components.dart';
import '../widgets/sheet_drag_handle.dart';
import '../widgets/top_header.dart';

/// Appearance theme picker with 10 instant one-tap color palettes.
class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({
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

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final AppPalette active = ThemeController.current;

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
                                              'Appearance',
                                              style: TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.w700,
                                                height: 1.25,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Tap any palette to recolor Taski instantly.',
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
                                  _LivePreviewCard(palette: active),
                                  const SizedBox(height: 22),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          'Color combinations',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      if (active.id !=
                                          AppPalette.freshCanopy.id)
                                        BounceTap(
                                          scaleDown: 0.94,
                                          onTap: ThemeController.reset,
                                          child: NeuInset(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 5,
                                            ),
                                            child: Text(
                                              'Reset default',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.limeSprout,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  LayoutBuilder(
                                    builder: (
                                      BuildContext context,
                                      BoxConstraints constraints,
                                    ) {
                                      final int columns =
                                          constraints.maxWidth >= 560 ? 3 : 2;
                                      final double textScale =
                                          MediaQuery.textScalerOf(context)
                                              .scale(1.0);
                                      final double ratio =
                                          constraints.maxWidth < 300 ||
                                                  textScale > 1.15
                                              ? 0.96
                                              : 1.12;
                                      return GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: AppPalette.presets.length,
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: columns,
                                          crossAxisSpacing: 12,
                                          mainAxisSpacing: 12,
                                          childAspectRatio: ratio,
                                        ),
                                        itemBuilder:
                                            (BuildContext context, int index) {
                                          final AppPalette palette =
                                              AppPalette.presets[index];
                                          final bool isSelected =
                                              palette.id == active.id;
                                          return _PaletteCard(
                                            palette: palette,
                                            isSelected: isSelected,
                                            isDefault: index == 0,
                                            onTap: () =>
                                                ThemeController.select(palette),
                                          );
                                        },
                                      );
                                    },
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
                                    'Apply & Back',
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

class _LivePreviewCard extends StatelessWidget {
  const _LivePreviewCard({required this.palette});

  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return NeuInset(
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'ACTIVE THEME',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  palette.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${palette.surfaceLabel} (${palette.surfaceHex}) • ${palette.accentLabel} (${palette.accentHex})',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    height: 7,
                    color: palette.surface,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: 0.68,
                      child: Container(
                        decoration: BoxDecoration(
                          color: palette.accent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: BorderRadius.circular(18),
              boxShadow: NeuStyle.limeGlow(offset: 2, blur: 8),
            ),
            child: Text(
              palette.isDark ? 'Dark' : 'Light',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: palette.onAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaletteCard extends StatelessWidget {
  const _PaletteCard({
    required this.palette,
    required this.isSelected,
    required this.isDefault,
    required this.onTap,
  });

  final AppPalette palette;
  final bool isSelected;
  final bool isDefault;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BounceTap(
      scaleDown: 0.96,
      onTap: onTap,
      child: NeuPanel(
        shadowOffset: isSelected ? 5 : 3,
        shadowBlur: isSelected ? 12 : 8,
        useLimeRim: isSelected,
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: ColoredBox(color: palette.surface),
                        ),
                        Expanded(
                          child: ColoredBox(color: palette.accent),
                        ),
                      ],
                    ),
                    if (isSelected)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: palette.surface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: palette.accent,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: palette.accent,
                          ),
                        ),
                      ),
                    Positioned(
                      bottom: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.42),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isDefault
                              ? 'Default'
                              : (palette.isDark ? 'Dark' : 'Light'),
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              palette.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              '${palette.surfaceHex} · ${palette.accentHex}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
