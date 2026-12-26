import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/task_model.dart';

/// Metadata for a bundled notification sound asset in `assets/sounds/`.
class NotificationSoundOption {
  const NotificationSoundOption({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.assetPath,
    required this.durationLabel,
    required this.icon,
  });

  final String id;
  final String name;
  final String subtitle;
  final String assetPath;
  final String durationLabel;
  final IconData icon;

  static const NotificationSoundOption warmChime = NotificationSoundOption(
    id: 'warm_chime',
    name: 'Warm Chime',
    subtitle: 'Calm harmonic chime',
    assetPath: 'sounds/warm_chime.wav',
    durationLabel: '1.4s',
    icon: Icons.music_note_rounded,
  );

  static const NotificationSoundOption brightBell = NotificationSoundOption(
    id: 'bright_bell',
    name: 'Bright Bell',
    subtitle: 'Clear rising bell tone',
    assetPath: 'sounds/bright_bell.wav',
    durationLabel: '2.0s',
    icon: Icons.notifications_active_rounded,
  );

  static const NotificationSoundOption softPop = NotificationSoundOption(
    id: 'soft_pop',
    name: 'Soft Pop',
    subtitle: 'Subtle crisp pop',
    assetPath: 'sounds/soft_pop.wav',
    durationLabel: '0.3s',
    icon: Icons.bubble_chart_rounded,
  );

  static const NotificationSoundOption quickBlip = NotificationSoundOption(
    id: 'quick_blip',
    name: 'Quick Blip',
    subtitle: 'Snappy minimal blip',
    assetPath: 'sounds/quick_blip.wav',
    durationLabel: '0.4s',
    icon: Icons.graphic_eq_rounded,
  );

  static const NotificationSoundOption pulseAlarm = NotificationSoundOption(
    id: 'pulse_alarm',
    name: 'Pulse Alarm',
    subtitle: 'Repeating alert pulses',
    assetPath: 'sounds/pulse_alarm.wav',
    durationLabel: '9.5s',
    icon: Icons.alarm_rounded,
  );

  static const NotificationSoundOption urgentAlert = NotificationSoundOption(
    id: 'urgent_alert',
    name: 'Urgent Alert',
    subtitle: 'Intense continuous alarm',
    assetPath: 'sounds/urgent_alert.wav',
    durationLabel: '22.6s',
    icon: Icons.warning_amber_rounded,
  );

  static const List<NotificationSoundOption> presets =
      <NotificationSoundOption>[
    warmChime,
    brightBell,
    softPop,
    quickBlip,
    pulseAlarm,
    urgentAlert,
  ];
}

/// Manages per-priority notification alert sounds and live audio previews.
class NotificationSoundController extends ChangeNotifier {
  NotificationSoundController._() {
    _resetMaps();
  }

  static final NotificationSoundController instance =
      NotificationSoundController._();

  AudioPlayer? _player;
  StreamSubscription<void>? _completeSub;

  bool _masterEnabled = true;
  late Map<TaskPriority, bool> _priorityEnabled;
  late Map<TaskPriority, NotificationSoundOption> _prioritySounds;
  String? _playingSoundId;
  bool _playerUnavailable = false;

  bool get masterEnabled => _masterEnabled;
  String? get playingSoundId => _playingSoundId;

  int get activePriorityCount {
    if (!_masterEnabled) return 0;
    return TaskPriority.values
        .where((TaskPriority p) => _priorityEnabled[p] ?? true)
        .length;
  }

  void _resetMaps() {
    _masterEnabled = true;
    _priorityEnabled = <TaskPriority, bool>{
      TaskPriority.high: true,
      TaskPriority.medium: true,
      TaskPriority.low: true,
    };
    _prioritySounds = <TaskPriority, NotificationSoundOption>{
      TaskPriority.high: NotificationSoundOption.pulseAlarm,
      TaskPriority.medium: NotificationSoundOption.brightBell,
      TaskPriority.low: NotificationSoundOption.softPop,
    };
  }

  bool isSoundEnabledFor(TaskPriority priority) =>
      _priorityEnabled[priority] ?? true;

  NotificationSoundOption soundFor(TaskPriority priority) =>
      _prioritySounds[priority] ?? NotificationSoundOption.warmChime;

  List<TaskPriority> prioritiesUsing(NotificationSoundOption option) {
    return TaskPriority.values
        .where((TaskPriority p) => soundFor(p).id == option.id)
        .toList();
  }

  void setMasterEnabled(bool enabled) {
    if (_masterEnabled == enabled) return;
    _masterEnabled = enabled;
    if (!enabled) {
      unawaited(stopPreview());
    }
    notifyListeners();
  }

  void setPriorityEnabled(TaskPriority priority, bool enabled) {
    if (_priorityEnabled[priority] == enabled) return;
    _priorityEnabled[priority] = enabled;
    notifyListeners();
  }

  void selectSound(TaskPriority priority, NotificationSoundOption option) {
    _prioritySounds[priority] = option;
    notifyListeners();
  }

  void resetDefaults() {
    _resetMaps();
    unawaited(stopPreview());
    notifyListeners();
  }

  AudioPlayer? _ensurePlayer() {
    if (_playerUnavailable) return null;
    if (_player != null) return _player;
    try {
      final AudioPlayer player = AudioPlayer();
      _completeSub = player.onPlayerComplete.listen((_) {
        _playingSoundId = null;
        notifyListeners();
      });
      _player = player;
      return player;
    } catch (_) {
      _playerUnavailable = true;
      return null;
    }
  }

  Future<void> togglePreview(NotificationSoundOption option) async {
    if (_playingSoundId == option.id) {
      await stopPreview();
      return;
    }
    await playPreview(option);
  }

  Future<void> playPreview(NotificationSoundOption option) async {
    _playingSoundId = option.id;
    notifyListeners();

    final AudioPlayer? player = _ensurePlayer();
    if (player == null) {
      return;
    }

    try {
      await player.stop();
      await player.setReleaseMode(ReleaseMode.stop);
      await player.play(AssetSource(option.assetPath));
    } catch (_) {
      // Gracefully keep UI responsive in headless test environments.
      _playingSoundId = null;
      notifyListeners();
    }
  }

  Future<void> playForPriority(TaskPriority priority) async {
    if (!_masterEnabled || !isSoundEnabledFor(priority)) return;
    await playPreview(soundFor(priority));
  }

  Future<void> stopPreview() async {
    final bool wasPlaying = _playingSoundId != null;
    _playingSoundId = null;
    try {
      await _player?.stop();
    } catch (_) {
      // Ignore stop errors if backend is unavailable.
    }
    if (wasPlaying) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_completeSub?.cancel());
    unawaited(_player?.dispose());
    super.dispose();
  }
}
