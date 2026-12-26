import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:taski/core/services/local_auth_service.dart';
import 'package:taski/core/services/notification_sound_controller.dart';
import 'package:taski/core/theme/app_palette.dart';
import 'package:taski/models/task_model.dart';

void main() {
  late Directory tempRoot;
  late LocalAuthService auth;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('taski_auth_test_');
    auth = LocalAuthService.instance;
    await auth.reinitializeForTest(tempRoot);
  });

  tearDown(() async {
    if (tempRoot.existsSync()) {
      await tempRoot.delete(recursive: true);
    }
  });

  test('Validation rejects empty, bad Gmail, mismatch, unsafe username & duplicates',
      () async {
    expect(
      (await auth.register(
        username: '',
        email: 'a@gmail.com',
        password: 'password1',
        confirmPassword: 'password1',
      ))
          .success,
      isFalse,
    );

    expect(
      (await auth.register(
        username: 'user_bad space',
        email: 'a@gmail.com',
        password: 'password1',
        confirmPassword: 'password1',
      ))
          .success,
      isFalse,
    );

    expect(
      (await auth.register(
        username: '../escape',
        email: 'a@gmail.com',
        password: 'password1',
        confirmPassword: 'password1',
      ))
          .success,
      isFalse,
    );

    expect(
      (await auth.register(
        username: 'CON',
        email: 'a@gmail.com',
        password: 'password1',
        confirmPassword: 'password1',
      ))
          .success,
      isFalse,
    );

    expect(
      (await auth.register(
        username: 'user_1',
        email: 'notgmail@yahoo.com',
        password: 'password1',
        confirmPassword: 'password1',
      ))
          .success,
      isFalse,
    );

    expect(
      (await auth.register(
        username: 'user_1',
        email: 'user1@gmail.com',
        password: 'password1',
        confirmPassword: 'password2',
      ))
          .success,
      isFalse,
    );

    // Valid registration
    expect(
      (await auth.register(
        username: 'User_One',
        email: 'user1@gmail.com',
        password: 'secretPassword1',
        confirmPassword: 'secretPassword1',
      ))
          .success,
      isTrue,
    );

    // Duplicate username (case-insensitive)
    expect(
      (await auth.register(
        username: 'user_one',
        email: 'other@gmail.com',
        password: 'secretPassword1',
        confirmPassword: 'secretPassword1',
      ))
          .success,
      isFalse,
    );

    // Duplicate Gmail (case-insensitive)
    expect(
      (await auth.register(
        username: 'User_Two',
        email: 'USER1@GMAIL.COM',
        password: 'secretPassword1',
        confirmPassword: 'secretPassword1',
      ))
          .success,
      isFalse,
    );
  });

  test('Full requirement #6 flow: per-account isolation, persistence, invalid login & logout',
      () async {
    final NotificationSoundController sound =
        NotificationSoundController.instance;

    // 1. Create Account A
    final AuthResult regA = await auth.register(
      username: 'Akun_A',
      email: 'akuna@gmail.com',
      password: 'PasswordA123',
      confirmPassword: 'PasswordA123',
    );
    expect(regA.success, isTrue);

    final File akunAFile =
        File('${tempRoot.path}/akun/Akun_A/akun.ini');
    final File settingsAFile =
        File('${tempRoot.path}/akun/Akun_A/settings.ini');
    expect(akunAFile.existsSync(), isTrue);
    expect(settingsAFile.existsSync(), isTrue);

    // Password MUST be hashed with salt, never stored in plaintext.
    final String akunAContent = await akunAFile.readAsString();
    expect(akunAContent.contains('PasswordA123'), isFalse);
    expect(akunAContent.contains('password_salt='), isTrue);
    expect(akunAContent.contains('password_hash='), isTrue);
    expect(akunAContent.contains('pbkdf2-hmac-sha256'), isTrue);

    // Invalid login rejected
    expect(
      (await auth.login(username: 'Akun_A', password: 'WrongPassword')).success,
      isFalse,
    );
    expect(
      (await auth.login(username: 'NoSuchUser', password: 'PasswordA123'))
          .success,
      isFalse,
    );
    expect(auth.isLoggedIn, isFalse);

    // Login to Account A and change every setting
    expect(
      (await auth.login(username: 'Akun_A', password: 'PasswordA123')).success,
      isTrue,
    );
    ThemeController.select(AppPalette.truePink);
    sound.setMasterEnabled(false);
    sound.setPriorityEnabled(TaskPriority.high, false);
    sound.selectSound(TaskPriority.high, NotificationSoundOption.urgentAlert);
    sound.selectSound(TaskPriority.medium, NotificationSoundOption.warmChime);
    sound.selectSound(TaskPriority.low, NotificationSoundOption.quickBlip);
    auth.setWeekStartsOnMonday(false);

    // Session file exists and holds NO password/hash/salt.
    final File sessionFile = File('${tempRoot.path}/akun/session.ini');
    expect(sessionFile.existsSync(), isTrue);
    final String sessionContent = await sessionFile.readAsString();
    expect(sessionContent.contains('PasswordA123'), isFalse);
    expect(sessionContent.contains('password_hash'), isFalse);
    expect(sessionContent.contains('password_salt'), isFalse);

    // Logout from Account A -> session deleted & in-memory reset to defaults
    await auth.logout();
    expect(auth.isLoggedIn, isFalse);
    expect(sessionFile.existsSync(), isFalse);
    expect(ThemeController.current.id, 'fresh_canopy');
    expect(sound.masterEnabled, isTrue);
    expect(auth.weekStartsOnMonday, isTrue);

    // 2. Create Account B -> MUST receive strictly default settings, NOT inherit A
    final AuthResult regB = await auth.register(
      username: 'Akun_B',
      email: 'akunb@gmail.com',
      password: 'PasswordB123',
      confirmPassword: 'PasswordB123',
    );
    expect(regB.success, isTrue);

    final String akunBContent =
        await File('${tempRoot.path}/akun/Akun_B/akun.ini').readAsString();
    final String settingsBContent =
        await File('${tempRoot.path}/akun/Akun_B/settings.ini').readAsString();
    expect(akunBContent.contains('PasswordB123'), isFalse);
    expect(settingsBContent.contains('theme_id=fresh_canopy'), isTrue);
    expect(settingsBContent.contains('notifications_enabled=true'), isTrue);
    expect(settingsBContent.contains('week_starts_on_monday=true'), isTrue);
    expect(settingsBContent.contains('high_sound_id=pulse_alarm'), isTrue);

    // Login to B -> confirm defaults in memory
    expect(
      (await auth.login(username: 'Akun_B', password: 'PasswordB123')).success,
      isTrue,
    );
    expect(ThemeController.current.id, 'fresh_canopy');
    expect(sound.masterEnabled, isTrue);
    expect(auth.weekStartsOnMonday, isTrue);
    expect(sound.soundFor(TaskPriority.high).id, 'pulse_alarm');
    await auth.logout();

    // 3. Login again to Account A -> settings MUST still match what A changed
    expect(
      (await auth.login(username: 'Akun_A', password: 'PasswordA123')).success,
      isTrue,
    );
    expect(ThemeController.current.id, 'true_pink');
    expect(sound.masterEnabled, isFalse);
    expect(sound.isSoundEnabledFor(TaskPriority.high), isFalse);
    expect(sound.soundFor(TaskPriority.high).id, 'urgent_alert');
    expect(sound.soundFor(TaskPriority.medium).id, 'warm_chime');
    expect(sound.soundFor(TaskPriority.low).id, 'quick_blip');
    expect(auth.weekStartsOnMonday, isFalse);

    // 4. Simulate closing & reopening app -> MUST stay logged in with A's settings
    await auth.reinitializeForTest(tempRoot);
    expect(auth.isLoggedIn, isTrue);
    expect(auth.currentUser?.username, 'Akun_A');
    expect(ThemeController.current.id, 'true_pink');
    expect(sound.masterEnabled, isFalse);
    expect(sound.isSoundEnabledFor(TaskPriority.high), isFalse);
    expect(sound.soundFor(TaskPriority.high).id, 'urgent_alert');
    expect(sound.soundFor(TaskPriority.medium).id, 'warm_chime');
    expect(sound.soundFor(TaskPriority.low).id, 'quick_blip');
    expect(auth.weekStartsOnMonday, isFalse);

    // 5. Logout -> reopen app -> MUST stay on logged-out state
    await auth.logout();
    await auth.reinitializeForTest(tempRoot);
    expect(auth.isLoggedIn, isFalse);
    expect(ThemeController.current.id, 'fresh_canopy');
  });

  test('Tasks and schedules persist strictly per account without demo leakage',
      () async {
    // Register & login Account A -> must start with 0 tasks (no demo tasks!)
    await auth.register(
      username: 'User_A',
      email: 'usera@gmail.com',
      password: 'Password123',
      confirmPassword: 'Password123',
    );
    await auth.login(username: 'User_A', password: 'Password123');
    expect(auth.currentTasks, isEmpty);
    expect(File('${tempRoot.path}/akun/User_A/tasks.ini').existsSync(), isTrue);

    // Save 2 tasks & 1 read notification for Account A
    final TaskItem taskA1 = TaskItem(
      id: 'a1',
      number: 1,
      title: 'UAS Mobile',
      subject: 'Informatika',
      priority: TaskPriority.high,
      status: TaskStatus.process,
      dueDate: DateTime(2026, 12, 29),
      dueTime: const TimeOfDay(hour: 14, minute: 30),
    );
    final TaskItem taskA2 = TaskItem(
      id: 'a2',
      number: 2,
      title: 'Presentasi',
      subject: 'UI/UX',
      priority: TaskPriority.low,
      status: TaskStatus.done,
      dueDate: DateTime(2026, 12, 30),
    );
    auth.saveTasks(<TaskItem>[taskA1, taskA2], <String>{'a1'});

    // Logout -> Register & login Account B -> must start with 0 tasks!
    await auth.logout();
    expect(auth.currentTasks, isEmpty);

    await auth.register(
      username: 'User_B',
      email: 'userb@gmail.com',
      password: 'Password456',
      confirmPassword: 'Password456',
    );
    await auth.login(username: 'User_B', password: 'Password456');
    expect(auth.currentTasks, isEmpty);
    expect(auth.currentReadIds, isEmpty);

    // Save a different task for Account B
    final TaskItem taskB1 = TaskItem(
      id: 'b1',
      number: 1,
      title: 'Tugas Jaringan',
      subject: 'Komputer',
      priority: TaskPriority.medium,
      status: TaskStatus.undone,
      dueDate: DateTime(2026, 12, 28),
    );
    auth.saveTasks(<TaskItem>[taskB1], <String>{});
    await auth.logout();

    // Log back into Account A -> must see ONLY A's tasks & read status!
    await auth.login(username: 'User_A', password: 'Password123');
    expect(auth.currentTasks.length, 2);
    expect(auth.currentTasks.first.title, 'UAS Mobile');
    expect(auth.currentTasks.first.priority, TaskPriority.high);
    expect(auth.currentTasks.first.status, TaskStatus.process);
    expect(auth.currentTasks.first.dueDate, DateTime(2026, 12, 29));
    expect(auth.currentTasks.first.dueTime, const TimeOfDay(hour: 14, minute: 30));
    expect(auth.currentTasks.last.title, 'Presentasi');
    expect(auth.currentReadIds, <String>{'a1'});

    // Simulate closing & reopening app -> A's tasks MUST remain intact
    await auth.reinitializeForTest(tempRoot);
    expect(auth.isLoggedIn, isTrue);
    expect(auth.currentUser?.username, 'User_A');
    expect(auth.currentTasks.length, 2);
    expect(auth.currentTasks.first.title, 'UAS Mobile');

    // Manual delete guard: deleting account folder while logged in must NOT
    // recreate a ghost folder when changing settings or tasks.
    await Directory('${tempRoot.path}/akun/User_A').delete(recursive: true);
    ThemeController.select(AppPalette.tiffany);
    auth.saveTasks(<TaskItem>[taskA1], <String>{});
    expect(Directory('${tempRoot.path}/akun/User_A').existsSync(), isFalse);
  });
}
