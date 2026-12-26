import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/task_model.dart';
import '../theme/app_palette.dart';
import 'notification_sound_controller.dart';

/// Result returned by [LocalAuthService.register] and [LocalAuthService.login].
class AuthResult {
  const AuthResult._({
    required this.success,
    this.errorMessage,
    this.account,
  });

  const AuthResult.ok(LocalAccount account)
      : this._(success: true, account: account);

  const AuthResult.fail(String message)
      : this._(success: false, errorMessage: message);

  final bool success;
  final String? errorMessage;
  final LocalAccount? account;
}

/// Metadata loaded from `akun/<username>/akun.ini`.
class LocalAccount {
  const LocalAccount({
    required this.username,
    required this.email,
    required this.createdAt,
  });

  final String username;
  final String email;
  final String createdAt;
}

/// Immutable per-account settings mapped to `akun/<username>/settings.ini`.
class AccountSettings {
  const AccountSettings({
    required this.themeId,
    required this.notificationsEnabled,
    required this.weekStartsOnMonday,
    required this.highSoundEnabled,
    required this.highSoundId,
    required this.mediumSoundEnabled,
    required this.mediumSoundId,
    required this.lowSoundEnabled,
    required this.lowSoundId,
  });

  factory AccountSettings.defaults() {
    return const AccountSettings(
      themeId: 'fresh_canopy',
      notificationsEnabled: true,
      weekStartsOnMonday: true,
      highSoundEnabled: true,
      highSoundId: 'pulse_alarm',
      mediumSoundEnabled: true,
      mediumSoundId: 'bright_bell',
      lowSoundEnabled: true,
      lowSoundId: 'soft_pop',
    );
  }

  factory AccountSettings.fromMap(Map<String, String> map) {
    final AccountSettings def = AccountSettings.defaults();
    bool parseBool(String? v, bool fallback) {
      if (v == null) return fallback;
      final String lower = v.trim().toLowerCase();
      if (lower == 'true' || lower == '1' || lower == 'yes') return true;
      if (lower == 'false' || lower == '0' || lower == 'no') return false;
      return fallback;
    }

    String validTheme(String? id) {
      if (id == null) return def.themeId;
      final bool exists = AppPalette.presets.any((AppPalette p) => p.id == id);
      return exists ? id : def.themeId;
    }

    String validSound(String? id, String fallback) {
      if (id == null) return fallback;
      final bool exists = NotificationSoundOption.presets
          .any((NotificationSoundOption s) => s.id == id);
      return exists ? id : fallback;
    }

    return AccountSettings(
      themeId: validTheme(map['theme_id']),
      notificationsEnabled:
          parseBool(map['notifications_enabled'], def.notificationsEnabled),
      weekStartsOnMonday:
          parseBool(map['week_starts_on_monday'], def.weekStartsOnMonday),
      highSoundEnabled:
          parseBool(map['high_sound_enabled'], def.highSoundEnabled),
      highSoundId: validSound(map['high_sound_id'], def.highSoundId),
      mediumSoundEnabled:
          parseBool(map['medium_sound_enabled'], def.mediumSoundEnabled),
      mediumSoundId: validSound(map['medium_sound_id'], def.mediumSoundId),
      lowSoundEnabled:
          parseBool(map['low_sound_enabled'], def.lowSoundEnabled),
      lowSoundId: validSound(map['low_sound_id'], def.lowSoundId),
    );
  }

  final String themeId;
  final bool notificationsEnabled;
  final bool weekStartsOnMonday;
  final bool highSoundEnabled;
  final String highSoundId;
  final bool mediumSoundEnabled;
  final String mediumSoundId;
  final bool lowSoundEnabled;
  final String lowSoundId;

  Map<String, String> toMap() => <String, String>{
        'theme_id': themeId,
        'notifications_enabled': notificationsEnabled.toString(),
        'week_starts_on_monday': weekStartsOnMonday.toString(),
        'high_sound_enabled': highSoundEnabled.toString(),
        'high_sound_id': highSoundId,
        'medium_sound_enabled': mediumSoundEnabled.toString(),
        'medium_sound_id': mediumSoundId,
        'low_sound_enabled': lowSoundEnabled.toString(),
        'low_sound_id': lowSoundId,
      };

  String toIni() => LocalIniCodec.encode('settings', toMap());
}

/// Minimal safe INI reader/writer (single-line key=value, ignores comments).
abstract final class LocalIniCodec {
  static String _sanitize(String value) =>
      value.replaceAll(RegExp(r'[\r\n]'), ' ').trim();

  static String encode(String section, Map<String, String> entries) {
    final StringBuffer buf = StringBuffer()..writeln('[$section]');
    for (final MapEntry<String, String> e in entries.entries) {
      buf.writeln('${_sanitize(e.key)}=${_sanitize(e.value)}');
    }
    return buf.toString();
  }

  static Map<String, String> decode(String content) {
    final Map<String, String> out = <String, String>{};
    for (final String rawLine in content.split(RegExp(r'\r?\n'))) {
      final String line = rawLine.trim();
      if (line.isEmpty ||
          line.startsWith('#') ||
          line.startsWith(';') ||
          (line.startsWith('[') && line.endsWith(']'))) {
        continue;
      }
      final int eq = line.indexOf('=');
      if (eq <= 0) continue;
      final String key = line.substring(0, eq).trim();
      final String value = line.substring(eq + 1).trim();
      out[key] = value;
    }
    return out;
  }
}

/// Local file-based authentication, session & per-account settings manager.
///
/// Storage layout inside `<projectRoot>/akun/`:
/// ```
/// akun/
///   session.ini              (username & login timestamp only; NO password)
///   <username>/
///     akun.ini               (username, email, salted PBKDF2-HMAC-SHA256 hash)
///     settings.ini           (all per-account preferences)
/// ```
class LocalAuthService extends ChangeNotifier {
  LocalAuthService._();

  static final LocalAuthService instance = LocalAuthService._();

  static const int _hashIterations = 10000;
  static const int _saltBytes = 16;
  static const String _hashAlgo = 'pbkdf2-hmac-sha256';
  static const String _sessionFileName = 'session.ini';
  static const String _accountFileName = 'akun.ini';
  static const String _settingsFileName = 'settings.ini';
  static const String _tasksFileName = 'tasks.ini';

  static final RegExp _usernamePattern = RegExp(r'^[a-zA-Z0-9_]+$');
  static final RegExp _gmailPattern =
      RegExp(r'^[a-zA-Z0-9._%+-]+@gmail\.com$', caseSensitive: false);
  static const Set<String> _reservedWindowsNames = <String>{
    'CON',
    'PRN',
    'AUX',
    'NUL',
    'COM1',
    'COM2',
    'COM3',
    'COM4',
    'COM5',
    'COM6',
    'COM7',
    'COM8',
    'COM9',
    'LPT1',
    'LPT2',
    'LPT3',
    'LPT4',
    'LPT5',
    'LPT6',
    'LPT7',
    'LPT8',
    'LPT9',
  };

  Directory? _accountsDir;
  LocalAccount? _currentUser;
  bool _weekStartsOnMonday = true;
  List<TaskItem> _currentTasks = <TaskItem>[];
  Set<String> _currentReadIds = <String>{};
  bool _listenersAttached = false;
  bool _isApplyingSettings = false;
  bool _initialized = false;
  String? _lastSavedSettingsIni;

  LocalAccount? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get weekStartsOnMonday => _weekStartsOnMonday;
  List<TaskItem> get currentTasks => List<TaskItem>.from(_currentTasks);
  Set<String> get currentReadIds => Set<String>.from(_currentReadIds);
  bool get isInitialized => _initialized;
  Directory? get accountsDirectory => _accountsDir;

  // --- Validation helpers (reusable in UI forms & unit tests) ---

  static String? validateUsername(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Username wajib diisi';
    }
    if (trimmed.length > 32) {
      return 'Username maksimal 32 karakter';
    }
    if (!_usernamePattern.hasMatch(trimmed)) {
      return 'Username hanya boleh huruf, angka, dan garis bawah (_)';
    }
    if (_reservedWindowsNames.contains(trimmed.toUpperCase())) {
      return 'Username tersebut tidak diizinkan';
    }
    return null;
  }

  static String? validateGmail(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Alamat Gmail wajib diisi';
    }
    if (!_gmailPattern.hasMatch(trimmed)) {
      return 'Gunakan alamat Gmail yang valid (@gmail.com)';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password wajib diisi';
    }
    if (value.length < 6) {
      return 'Password minimal 6 karakter';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi';
    }
    if (value != password) {
      return 'Konfirmasi password tidak sama';
    }
    return null;
  }

  // --- Initialization & directory resolution ---

  Future<void> initialize({Directory? baseDirectory}) async {
    _attachSettingsListeners();
    _accountsDir = await _resolveAccountsDir(baseDirectory);
    if (!_accountsDir!.existsSync()) {
      _accountsDir!.createSync(recursive: true);
    }

    // Always start from clean defaults before checking saved session.
    _resetInMemorySettings();
    _currentTasks = <TaskItem>[];
    _currentReadIds = <String>{};
    _currentUser = null;
    _lastSavedSettingsIni = null;

    _restoreSession();
    _initialized = true;
    notifyListeners();
  }

  /// For isolated unit/widget tests to swap the `akun/` root cleanly.
  Future<void> reinitializeForTest(Directory baseDirectory) async {
    _initialized = false;
    await initialize(baseDirectory: baseDirectory);
  }

  Future<Directory> _resolveAccountsDir(Directory? overrideBase) async {
    if (overrideBase != null) {
      return Directory('${overrideBase.path}${Platform.pathSeparator}akun');
    }

    if (Platform.isAndroid || Platform.isIOS) {
      final Directory docs = await getApplicationDocumentsDirectory();
      return Directory('${docs.path}${Platform.pathSeparator}akun');
    }

    // Desktop (Windows / macOS / Linux): store `akun/` inside the project root.
    final Directory? projectRoot = _findProjectRoot(Directory.current) ??
        _findProjectRoot(File(Platform.resolvedExecutable).parent);
    final Directory root = projectRoot ?? Directory.current;
    return Directory('${root.path}${Platform.pathSeparator}akun');
  }

  Directory? _findProjectRoot(Directory start) {
    Directory dir = start.absolute;
    for (int i = 0; i < 8; i++) {
      final File pubspec = File('${dir.path}${Platform.pathSeparator}pubspec.yaml');
      if (pubspec.existsSync()) {
        return dir;
      }
      final Directory parent = dir.parent;
      if (parent.path == dir.path) break;
      dir = parent;
    }
    return null;
  }

  Directory _ensureDirSync() {
    final Directory? dir = _accountsDir;
    if (dir == null) {
      throw StateError('LocalAuthService.initialize() must be called first.');
    }
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  File get _sessionFile =>
      File('${_ensureDirSync().path}${Platform.pathSeparator}$_sessionFileName');

  Directory _userFolder(String username) =>
      Directory('${_ensureDirSync().path}${Platform.pathSeparator}$username');

  File _accountFile(String username) =>
      File('${_userFolder(username).path}${Platform.pathSeparator}$_accountFileName');

  File _settingsFile(String username) =>
      File('${_userFolder(username).path}${Platform.pathSeparator}$_settingsFileName');

  File _tasksFile(String username) =>
      File('${_userFolder(username).path}${Platform.pathSeparator}$_tasksFileName');

  // --- Password hashing (PBKDF2-HMAC-SHA256 with random 16-byte salt) ---

  String _generateSaltHex() {
    final Random rng = Random.secure();
    final List<int> bytes =
        List<int>.generate(_saltBytes, (_) => rng.nextInt(256));
    return _bytesToHex(bytes);
  }

  String _hashPassword(
    String password,
    String saltHex, {
    int iterations = _hashIterations,
  }) {
    final List<int> passwordBytes = utf8.encode(password);
    final List<int> saltBytes = _hexToBytes(saltHex);
    // PBKDF2 single 32-byte block (INT(1) = [0, 0, 0, 1]) using HMAC-SHA256.
    final Hmac hmac = Hmac(sha256, passwordBytes);
    List<int> u = hmac.convert(<int>[...saltBytes, 0, 0, 0, 1]).bytes;
    final List<int> result = List<int>.from(u);
    for (int i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (int j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }
    return _bytesToHex(result);
  }

  bool _constantTimeEquals(String a, String b) {
    final List<int> ab = utf8.encode(a);
    final List<int> bb = utf8.encode(b);
    if (ab.length != bb.length) return false;
    int diff = 0;
    for (int i = 0; i < ab.length; i++) {
      diff |= ab[i] ^ bb[i];
    }
    return diff == 0;
  }

  String _bytesToHex(List<int> bytes) =>
      bytes.map((int b) => b.toRadixString(16).padLeft(2, '0')).join();

  List<int> _hexToBytes(String hex) {
    final List<int> out = <int>[];
    for (int i = 0; i + 1 < hex.length; i += 2) {
      out.add(int.parse(hex.substring(i, i + 2), radix: 16));
    }
    return out;
  }

  // --- Account scanning helpers ---

  List<Map<String, String>> _readAllAccounts() {
    final Directory root = _ensureDirSync();
    final List<Map<String, String>> accounts = <Map<String, String>>[];
    for (final FileSystemEntity entity in root.listSync()) {
      if (entity is! Directory) continue;
      final File file =
          File('${entity.path}${Platform.pathSeparator}$_accountFileName');
      if (!file.existsSync()) continue;
      final Map<String, String> data =
          LocalIniCodec.decode(file.readAsStringSync());
      if ((data['username'] ?? '').isNotEmpty) {
        accounts.add(data);
      }
    }
    return accounts;
  }

  Map<String, String>? _findAccountByUsername(String username) {
    final String target = username.trim().toLowerCase();
    for (final Map<String, String> acc in _readAllAccounts()) {
      if ((acc['username'] ?? '').toLowerCase() == target) {
        return acc;
      }
    }
    return null;
  }

  // --- Public Auth API ---

  Future<AuthResult> register({
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final String cleanUser = username.trim();
    final String cleanEmail = email.trim().toLowerCase();

    final String? userErr = validateUsername(cleanUser);
    if (userErr != null) return AuthResult.fail(userErr);

    final String? emailErr = validateGmail(cleanEmail);
    if (emailErr != null) return AuthResult.fail(emailErr);

    final String? passErr = validatePassword(password);
    if (passErr != null) return AuthResult.fail(passErr);

    final String? confirmErr =
        validateConfirmPassword(confirmPassword, password);
    if (confirmErr != null) return AuthResult.fail(confirmErr);

    for (final Map<String, String> existing in _readAllAccounts()) {
      if ((existing['username'] ?? '').toLowerCase() ==
          cleanUser.toLowerCase()) {
        return const AuthResult.fail('Username sudah digunakan');
      }
      if ((existing['email'] ?? '').toLowerCase() == cleanEmail) {
        return const AuthResult.fail('Alamat Gmail sudah terdaftar');
      }
    }

    final Directory folder = _userFolder(cleanUser);
    folder.createSync(recursive: true);

    final String saltHex = _generateSaltHex();
    final String hashHex = _hashPassword(password, saltHex);
    final String createdAt = DateTime.now().toIso8601String();

    final String akunIni = LocalIniCodec.encode('account', <String, String>{
      'username': cleanUser,
      'email': cleanEmail,
      'password_salt': saltHex,
      'password_hash': hashHex,
      'hash_iterations': _hashIterations.toString(),
      'hash_algo': _hashAlgo,
      'created_at': createdAt,
    });
    _accountFile(cleanUser).writeAsStringSync(akunIni, flush: true);

    // Every new account ALWAYS receives a brand-new default settings.ini
    // and an empty tasks.ini (no inherited demo schedules).
    final AccountSettings defaultSettings = AccountSettings.defaults();
    _settingsFile(cleanUser)
        .writeAsStringSync(defaultSettings.toIni(), flush: true);
    _tasksFile(cleanUser).writeAsStringSync(
      _encodeTasksIni(const <TaskItem>[], const <String>{}),
      flush: true,
    );

    return AuthResult.ok(
      LocalAccount(
        username: cleanUser,
        email: cleanEmail,
        createdAt: createdAt,
      ),
    );
  }

  Future<AuthResult> login({
    required String username,
    required String password,
  }) async {
    final String cleanUser = username.trim();
    if (cleanUser.isEmpty || password.isEmpty) {
      return const AuthResult.fail('Username dan password wajib diisi');
    }

    final Map<String, String>? data = _findAccountByUsername(cleanUser);
    if (data == null) {
      return const AuthResult.fail('Username atau password salah');
    }

    final String saltHex = data['password_salt'] ?? '';
    final String storedHash = data['password_hash'] ?? '';
    final int iterations =
        int.tryParse(data['hash_iterations'] ?? '') ?? _hashIterations;
    if (saltHex.isEmpty || storedHash.isEmpty) {
      return const AuthResult.fail('Data akun tidak valid');
    }

    final String computedHash =
        _hashPassword(password, saltHex, iterations: iterations);
    if (!_constantTimeEquals(computedHash, storedHash)) {
      return const AuthResult.fail('Username atau password salah');
    }

    final String resolvedUsername = data['username']!;
    final LocalAccount account = LocalAccount(
      username: resolvedUsername,
      email: data['email'] ?? '',
      createdAt: data['created_at'] ?? '',
    );

    // Clear previous account's in-memory settings BEFORE loading next account.
    _resetInMemorySettings();
    _currentUser = account;

    // Save session WITHOUT password/hash/salt.
    final String sessionIni = LocalIniCodec.encode('session', <String, String>{
      'username': resolvedUsername,
      'logged_in_at': DateTime.now().toIso8601String(),
    });
    _sessionFile.writeAsStringSync(sessionIni, flush: true);

    _loadSettingsForUser(resolvedUsername);
    _loadTasksForUser(resolvedUsername);
    notifyListeners();
    return AuthResult.ok(account);
  }

  Future<void> logout() async {
    unawaited(NotificationSoundController.instance.stopPreview());

    if (_sessionFile.existsSync()) {
      _sessionFile.deleteSync();
    }

    _currentUser = null;
    _lastSavedSettingsIni = null;
    _currentTasks = <TaskItem>[];
    _currentReadIds = <String>{};
    _resetInMemorySettings();
    notifyListeners();
  }

  // --- Session restore ---

  void _restoreSession() {
    final File file = _sessionFile;
    if (!file.existsSync()) return;

    final Map<String, String> sessionData =
        LocalIniCodec.decode(file.readAsStringSync());
    final String savedUser = sessionData['username'] ?? '';
    if (savedUser.isEmpty) {
      file.deleteSync();
      return;
    }

    final Map<String, String>? accountData = _findAccountByUsername(savedUser);
    if (accountData == null) {
      file.deleteSync();
      return;
    }

    final String resolvedUsername = accountData['username']!;
    _currentUser = LocalAccount(
      username: resolvedUsername,
      email: accountData['email'] ?? '',
      createdAt: accountData['created_at'] ?? '',
    );
    _loadSettingsForUser(resolvedUsername);
    _loadTasksForUser(resolvedUsername);
  }

  // --- Per-account settings load / save / reset ---

  void _attachSettingsListeners() {
    if (_listenersAttached) return;
    _listenersAttached = true;
    ThemeController.instance.addListener(_onExternalSettingsChanged);
    NotificationSoundController.instance
        .addListener(_onExternalSettingsChanged);
  }

  void _onExternalSettingsChanged() {
    if (_isApplyingSettings || _currentUser == null) return;
    _persistCurrentSettingsIfChanged();
  }

  void setWeekStartsOnMonday(bool value) {
    if (_weekStartsOnMonday == value) return;
    _weekStartsOnMonday = value;
    notifyListeners();
    if (!_isApplyingSettings && _currentUser != null) {
      _persistCurrentSettingsIfChanged();
    }
  }

  AccountSettings _captureCurrentSettings() {
    final NotificationSoundController sound =
        NotificationSoundController.instance;
    return AccountSettings(
      themeId: ThemeController.current.id,
      notificationsEnabled: sound.masterEnabled,
      weekStartsOnMonday: _weekStartsOnMonday,
      highSoundEnabled: sound.isSoundEnabledFor(TaskPriority.high),
      highSoundId: sound.soundFor(TaskPriority.high).id,
      mediumSoundEnabled: sound.isSoundEnabledFor(TaskPriority.medium),
      mediumSoundId: sound.soundFor(TaskPriority.medium).id,
      lowSoundEnabled: sound.isSoundEnabledFor(TaskPriority.low),
      lowSoundId: sound.soundFor(TaskPriority.low).id,
    );
  }

  void _persistCurrentSettingsIfChanged() {
    final LocalAccount? user = _currentUser;
    if (user == null) return;
    // Guard: if the user manually deleted their account folder while logged in,
    // do not recreate a ghost folder containing only settings.ini.
    if (!_accountFile(user.username).existsSync()) return;

    final String encoded = _captureCurrentSettings().toIni();
    if (encoded == _lastSavedSettingsIni) return;
    _lastSavedSettingsIni = encoded;

    final File file = _settingsFile(user.username);
    if (!file.parent.existsSync()) {
      file.parent.createSync(recursive: true);
    }
    file.writeAsStringSync(encoded, flush: true);
  }

  // --- Per-account tasks / schedule persistence (tasks.ini) ---

  void saveTasks(List<TaskItem> tasks, Set<String> readNotificationIds) {
    _currentTasks = List<TaskItem>.from(tasks);
    _currentReadIds = Set<String>.from(readNotificationIds);

    final LocalAccount? user = _currentUser;
    if (user == null) return;
    if (!_accountFile(user.username).existsSync()) return;

    final File file = _tasksFile(user.username);
    if (!file.parent.existsSync()) {
      file.parent.createSync(recursive: true);
    }
    file.writeAsStringSync(
      _encodeTasksIni(_currentTasks, _currentReadIds),
      flush: true,
    );
  }

  void _loadTasksForUser(String username) {
    final File file = _tasksFile(username);
    if (!file.existsSync()) {
      _currentTasks = <TaskItem>[];
      _currentReadIds = <String>{};
      if (_accountFile(username).existsSync()) {
        file.writeAsStringSync(
          _encodeTasksIni(const <TaskItem>[], const <String>{}),
          flush: true,
        );
      }
      return;
    }

    final (List<TaskItem> tasks, Set<String> readIds) =
        _decodeTasksIni(file.readAsStringSync());
    _currentTasks = tasks;
    _currentReadIds = readIds;
  }

  static String _escapeField(String value) => value
      .replaceAll('\\', '\\\\')
      .replaceAll('\r', '')
      .replaceAll('\n', '\\n');

  static String _unescapeField(String value) {
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < value.length; i++) {
      if (value[i] == '\\' && i + 1 < value.length) {
        final String next = value[i + 1];
        if (next == 'n') {
          out.write('\n');
          i++;
          continue;
        }
        if (next == '\\') {
          out.write('\\');
          i++;
          continue;
        }
      }
      out.write(value[i]);
    }
    return out.toString();
  }

  static String _encodeTasksIni(List<TaskItem> tasks, Set<String> readIds) {
    final StringBuffer buf = StringBuffer()
      ..writeln('[meta]')
      ..writeln('read_notification_ids=${readIds.join(',')}')
      ..writeln();

    for (int i = 0; i < tasks.length; i++) {
      final TaskItem t = tasks[i];
      final String dateStr =
          '${t.dueDate.year.toString().padLeft(4, '0')}-${t.dueDate.month.toString().padLeft(2, '0')}-${t.dueDate.day.toString().padLeft(2, '0')}';
      final String timeStr = t.dueTime == null
          ? ''
          : '${t.dueTime!.hour.toString().padLeft(2, '0')}:${t.dueTime!.minute.toString().padLeft(2, '0')}';

      buf
        ..writeln('[task.$i]')
        ..writeln('id=${_escapeField(t.id)}')
        ..writeln('number=${t.number}')
        ..writeln('title=${_escapeField(t.title)}')
        ..writeln('subject=${_escapeField(t.subject)}')
        ..writeln('priority=${t.priority.name}')
        ..writeln('status=${t.status.name}')
        ..writeln('due_date=$dateStr')
        ..writeln('due_time=$timeStr')
        ..writeln();
    }
    return buf.toString();
  }

  static (List<TaskItem>, Set<String>) _decodeTasksIni(String content) {
    final Map<String, Map<String, String>> sections =
        <String, Map<String, String>>{};
    String? activeSection;

    for (final String rawLine in content.split(RegExp(r'\r?\n'))) {
      final String line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#') || line.startsWith(';')) {
        continue;
      }
      if (line.startsWith('[') && line.endsWith(']')) {
        activeSection = line.substring(1, line.length - 1).trim();
        sections.putIfAbsent(activeSection, () => <String, String>{});
        continue;
      }
      if (activeSection == null) continue;
      final int eq = line.indexOf('=');
      if (eq <= 0) continue;
      sections[activeSection]![line.substring(0, eq).trim()] =
          line.substring(eq + 1).trim();
    }

    final Set<String> readIds = (sections['meta']?['read_notification_ids'] ?? '')
        .split(',')
        .map((String s) => s.trim())
        .where((String s) => s.isNotEmpty)
        .toSet();

    final List<String> taskKeys = sections.keys
        .where((String k) => k.startsWith('task.'))
        .toList()
      ..sort((String a, String b) {
        final int ai = int.tryParse(a.substring(5)) ?? 0;
        final int bi = int.tryParse(b.substring(5)) ?? 0;
        return ai.compareTo(bi);
      });

    final List<TaskItem> tasks = <TaskItem>[];
    for (final String key in taskKeys) {
      final Map<String, String> m = sections[key]!;
      final String id = _unescapeField(m['id'] ?? '');
      final String title = _unescapeField(m['title'] ?? '');
      if (id.isEmpty || title.isEmpty) continue;

      final int number = int.tryParse(m['number'] ?? '') ?? (tasks.length + 1);
      final String subject = _unescapeField(m['subject'] ?? '');
      final TaskPriority priority = TaskPriority.values.firstWhere(
        (TaskPriority p) => p.name == m['priority'],
        orElse: () => TaskPriority.medium,
      );
      final TaskStatus status = TaskStatus.values.firstWhere(
        (TaskStatus s) => s.name == m['status'],
        orElse: () => TaskStatus.undone,
      );
      final DateTime dueDate =
          DateTime.tryParse(m['due_date'] ?? '') ?? DateTime.now();

      TimeOfDay? dueTime;
      final String rawTime = m['due_time'] ?? '';
      if (rawTime.contains(':')) {
        final List<String> parts = rawTime.split(':');
        final int? h = int.tryParse(parts[0]);
        final int? min = int.tryParse(parts[1]);
        if (h != null && min != null && h >= 0 && h < 24 && min >= 0 && min < 60) {
          dueTime = TimeOfDay(hour: h, minute: min);
        }
      }

      tasks.add(
        TaskItem(
          id: id,
          number: number,
          title: title,
          subject: subject,
          priority: priority,
          status: status,
          dueDate: DateTime(dueDate.year, dueDate.month, dueDate.day),
          dueTime: dueTime,
        ),
      );
    }

    return (tasks, readIds);
  }

  void _loadSettingsForUser(String username) {
    final File file = _settingsFile(username);
    AccountSettings settings = AccountSettings.defaults();
    if (file.existsSync()) {
      final Map<String, String> data =
          LocalIniCodec.decode(file.readAsStringSync());
      settings = AccountSettings.fromMap(data);
    } else {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(settings.toIni(), flush: true);
    }

    _applySettings(settings);
    _lastSavedSettingsIni = settings.toIni();
  }

  void _resetInMemorySettings() {
    _applySettings(AccountSettings.defaults());
  }

  void _applySettings(AccountSettings settings) {
    _isApplyingSettings = true;
    try {
      final AppPalette palette = AppPalette.presets.firstWhere(
        (AppPalette p) => p.id == settings.themeId,
        orElse: () => AppPalette.freshCanopy,
      );
      ThemeController.select(palette);

      NotificationSoundOption findSound(
        String id,
        NotificationSoundOption fallback,
      ) {
        return NotificationSoundOption.presets.firstWhere(
          (NotificationSoundOption s) => s.id == id,
          orElse: () => fallback,
        );
      }

      final NotificationSoundController sound =
          NotificationSoundController.instance;
      sound.setMasterEnabled(settings.notificationsEnabled);
      sound.setPriorityEnabled(TaskPriority.high, settings.highSoundEnabled);
      sound.selectSound(
        TaskPriority.high,
        findSound(settings.highSoundId, NotificationSoundOption.pulseAlarm),
      );
      sound.setPriorityEnabled(
        TaskPriority.medium,
        settings.mediumSoundEnabled,
      );
      sound.selectSound(
        TaskPriority.medium,
        findSound(settings.mediumSoundId, NotificationSoundOption.brightBell),
      );
      sound.setPriorityEnabled(TaskPriority.low, settings.lowSoundEnabled);
      sound.selectSound(
        TaskPriority.low,
        findSound(settings.lowSoundId, NotificationSoundOption.softPop),
      );

      _weekStartsOnMonday = settings.weekStartsOnMonday;
    } finally {
      _isApplyingSettings = false;
    }
  }
}
