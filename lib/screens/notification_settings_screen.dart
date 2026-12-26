import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/services/notification_sound_controller.dart';
import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/neu_components.dart';
import '../widgets/sheet_drag_handle.dart';
import '../widgets/top_header.dart';

/// Notification Settings screen for choosing alert sounds per task priority.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({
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
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  final NotificationSoundController _controller =
      NotificationSoundController.instance;
  TaskPriority _selectedPriority = TaskPriority.high;

  @override
  void dispose() {
    unawaited(_controller.stopPreview());
    super.dispose();
  }

  void _handleSelectSound(NotificationSoundOption option) {
    _controller.selectSound(_selectedPriority, option);
    unawaited(_controller.playPreview(option));
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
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
                      userName: widget.userName,
                      activeAction: HeaderAction.settings,
                      onSettingsTap: () => Navigator.of(context).pop(),
                      onAddTap: widget.onOpenAdd,
                      onNotificationTap: widget.onOpenNotifications,
                      onSearchTap: widget.onOpenSearch,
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
                  child: ListenableBuilder(
                    listenable: _controller,
                    builder: (BuildContext context, _) {
                      final bool masterOn = _controller.masterEnabled;
                      final bool priorityOn =
                          _controller.isSoundEnabledFor(_selectedPriority);
                      final NotificationSoundOption currentSound =
                          _controller.soundFor(_selectedPriority);

                      return Column(
                        children: <Widget>[
                          Expanded(
                            child: SingleChildScrollView(
                              padding:
                                  const EdgeInsets.fromLTRB(24, 18, 24, 24),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 680),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                                  'Notification Settings',
                                                  style: TextStyle(
                                                    fontSize: 25,
                                                    fontWeight: FontWeight.w700,
                                                    height: 1.22,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  'Set alert sounds for each task priority.',
                                                  style: TextStyle(
                                                    fontSize: 13.5,
                                                    color:
                                                        AppColors.textSecondary,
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
                                              padding:
                                                  const EdgeInsets.symmetric(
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
                                      _MasterSoundToggleCard(
                                        enabled: masterOn,
                                        activeCount:
                                            _controller.activePriorityCount,
                                        onToggle: () => _controller
                                            .setMasterEnabled(!masterOn),
                                      ),
                                      const SizedBox(height: 22),
                                      Text(
                                        'Schedule priority',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      _PrioritySelectorBar(
                                        selected: _selectedPriority,
                                        controller: _controller,
                                        onSelect: (TaskPriority next) {
                                          setState(
                                            () => _selectedPriority = next,
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 14),
                                      _ActivePrioritySummaryCard(
                                        priority: _selectedPriority,
                                        sound: currentSound,
                                        masterEnabled: masterOn,
                                        enabled: priorityOn,
                                        isPlaying:
                                            _controller.playingSoundId ==
                                                currentSound.id,
                                        onToggleEnabled: () =>
                                            _controller.setPriorityEnabled(
                                          _selectedPriority,
                                          !priorityOn,
                                        ),
                                        onTestTap: () => unawaited(
                                          _controller
                                              .togglePreview(currentSound),
                                        ),
                                      ),
                                      const SizedBox(height: 22),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          Expanded(
                                            child: Text(
                                              'Choose alert sound',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                          BounceTap(
                                            scaleDown: 0.94,
                                            onTap: _controller.resetDefaults,
                                            child: NeuInset(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 5,
                                              ),
                                              child: Text(
                                                'Reset',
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
                                      const SizedBox(height: 12),
                                      AnimatedOpacity(
                                        opacity:
                                            masterOn && priorityOn ? 1.0 : 0.52,
                                        duration:
                                            const Duration(milliseconds: 220),
                                        child: Column(
                                          children: NotificationSoundOption
                                              .presets
                                              .map(
                                            (NotificationSoundOption option) {
                                              final bool isSelected =
                                                  currentSound.id == option.id;
                                              final bool isPlaying =
                                                  _controller.playingSoundId ==
                                                      option.id;
                                              final List<TaskPriority> usedBy =
                                                  _controller
                                                      .prioritiesUsing(option);
                                              return Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 12,
                                                ),
                                                child: _SoundOptionCard(
                                                  option: option,
                                                  isSelected: isSelected,
                                                  isPlaying: isPlaying,
                                                  accentColor:
                                                      _selectedPriority.color,
                                                  usedBy: usedBy,
                                                  onSelect: () =>
                                                      _handleSelectSound(
                                                    option,
                                                  ),
                                                  onPlayToggle: () => unawaited(
                                                    _controller
                                                        .togglePreview(option),
                                                  ),
                                                ),
                                              );
                                            },
                                          ).toList(),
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
                                constraints:
                                    const BoxConstraints(maxWidth: 680),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(24, 8, 24, 18),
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
                                        'Save & Back',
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
                      );
                    },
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

class _MasterSoundToggleCard extends StatelessWidget {
  const _MasterSoundToggleCard({
    required this.enabled,
    required this.activeCount,
    required this.onToggle,
  });

  final bool enabled;
  final int activeCount;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return BounceTap(
      scaleDown: 0.985,
      onTap: onToggle,
      child: NeuPanel(
        shadowOffset: 4,
        shadowBlur: 11,
        useLimeRim: enabled,
        borderRadius: BorderRadius.circular(22),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: <Widget>[
            NeuInset(
              width: 44,
              height: 44,
              borderRadius: BorderRadius.circular(14),
              isFocused: enabled,
              child: Icon(
                enabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                size: 22,
                color: enabled ? AppColors.limeSprout : AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Alert sounds',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    enabled
                        ? '$activeCount of 3 priority alerts active'
                        : 'All alert sounds are muted',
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
            _NeuSwitchPill(value: enabled),
          ],
        ),
      ),
    );
  }
}

class _PrioritySelectorBar extends StatelessWidget {
  const _PrioritySelectorBar({
    required this.selected,
    required this.controller,
    required this.onSelect,
  });

  final TaskPriority selected;
  final NotificationSoundController controller;
  final ValueChanged<TaskPriority> onSelect;

  static const List<TaskPriority> _order = <TaskPriority>[
    TaskPriority.high,
    TaskPriority.medium,
    TaskPriority.low,
  ];

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final int selectedIdx = _order.indexOf(selected);
    return NeuInset(
      height: 48,
      padding: const EdgeInsets.all(4),
      borderRadius: BorderRadius.circular(24),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double tabWidth = constraints.maxWidth / _order.length;
          return Stack(
            children: <Widget>[
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                left: selectedIdx * tabWidth,
                width: tabWidth,
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: _order[selectedIdx].color,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: NeuStyle.softRaised(offset: 2, blur: 6),
                  ),
                ),
              ),
              Row(
                children: _order.map((TaskPriority priority) {
                  final bool isSelected = priority == selected;
                  final bool isOn = controller.isSoundEnabledFor(priority);
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(priority),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.cardDarkText
                                        : priority.color
                                            .withValues(alpha: isOn ? 1 : 0.4),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  priority.label,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? AppColors.cardDarkText
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ActivePrioritySummaryCard extends StatelessWidget {
  const _ActivePrioritySummaryCard({
    required this.priority,
    required this.sound,
    required this.masterEnabled,
    required this.enabled,
    required this.isPlaying,
    required this.onToggleEnabled,
    required this.onTestTap,
  });

  final TaskPriority priority;
  final NotificationSoundOption sound;
  final bool masterEnabled;
  final bool enabled;
  final bool isPlaying;
  final VoidCallback onToggleEnabled;
  final VoidCallback onTestTap;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final bool effectiveOn = masterEnabled && enabled;
    return NeuInset(
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: <Widget>[
          Container(
            width: 5,
            height: 44,
            decoration: BoxDecoration(
              color: priority.color.withValues(alpha: effectiveOn ? 1 : 0.35),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${priority.label} priority tone',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  effectiveOn
                      ? '${sound.name} (${sound.durationLabel})'
                      : (masterEnabled ? 'Muted for this priority' : 'Alerts muted'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          BounceTap(
            scaleDown: 0.92,
            onTap: onTestTap,
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isPlaying ? priority.color : AppColors.limeSprout,
                borderRadius: BorderRadius.circular(17),
                boxShadow: NeuStyle.limeGlow(offset: 2, blur: 6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
                    size: 16,
                    color: isPlaying
                        ? AppColors.cardDarkText
                        : AppColors.onPrimary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isPlaying ? 'Stop' : 'Test',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isPlaying
                          ? AppColors.cardDarkText
                          : AppColors.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onToggleEnabled,
            child: _NeuSwitchPill(value: enabled),
          ),
        ],
      ),
    );
  }
}

class _SoundOptionCard extends StatelessWidget {
  const _SoundOptionCard({
    required this.option,
    required this.isSelected,
    required this.isPlaying,
    required this.accentColor,
    required this.usedBy,
    required this.onSelect,
    required this.onPlayToggle,
  });

  final NotificationSoundOption option;
  final bool isSelected;
  final bool isPlaying;
  final Color accentColor;
  final List<TaskPriority> usedBy;
  final VoidCallback onSelect;
  final VoidCallback onPlayToggle;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return BounceTap(
      scaleDown: 0.98,
      onTap: onSelect,
      child: NeuPanel(
        shadowOffset: isSelected ? 5 : 3,
        shadowBlur: isSelected ? 12 : 8,
        useLimeRim: isSelected || isPlaying,
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: <Widget>[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPlayToggle,
              child: NeuCircleButton(
                size: 40,
                isActive: isPlaying,
                child: Icon(
                  isPlaying
                      ? Icons.stop_rounded
                      : Icons.play_arrow_rounded,
                  size: 20,
                  color: isPlaying
                      ? AppColors.onPrimary
                      : (isSelected ? AppColors.limeSprout : AppColors.textPrimary),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          option.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.canopyInset,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          option.durationLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    option.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (usedBy.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: usedBy.map((TaskPriority p) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: p.color.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: p.color.withValues(alpha: 0.55),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            p.shortLabel,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? accentColor : Colors.transparent,
                border: Border.all(
                  color: isSelected ? accentColor : AppColors.textMuted,
                  width: 1.8,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: AppColors.cardDarkText,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _NeuSwitchPill extends StatelessWidget {
  const _NeuSwitchPill({required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return NeuInset(
      width: 46,
      height: 26,
      padding: const EdgeInsets.all(3),
      borderRadius: BorderRadius.circular(14),
      isFocused: value,
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: value ? AppColors.limeSprout : AppColors.textMuted,
            boxShadow: value
                ? NeuStyle.limeGlow(offset: 1, blur: 4)
                : const <BoxShadow>[],
          ),
        ),
      ),
    );
  }
}
