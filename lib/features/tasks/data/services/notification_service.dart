import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  // ── 初始化 ─────────────────────────────────────────────────────
  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    // 请求 Android 13+ 通知权限
    if (!kIsWeb) {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }

    _initialized = true;
  }

  // ── 安排定时通知 ───────────────────────────────────────────────
  Future<void> scheduleTaskReminder({
    required String taskId,
    required String title,
    required String? description,
    required DateTime scheduledTime,
  }) async {
    if (kIsWeb) return; // Web 不支持本地通知
    if (!_initialized) await initialize();

    // 若提醒时间已过，不安排
    if (scheduledTime.isBefore(DateTime.now())) return;

    final id = _idFromTaskId(taskId);
    final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);

    await _plugin.zonedSchedule(
      id,
      '⏰ $title',
      description ?? '任务到期提醒',
      tzTime,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'task_reminders',
          '任务提醒',
          channelDescription: '任务到期时发送提醒通知',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // ── 取消任务通知 ───────────────────────────────────────────────
  Future<void> cancelTaskReminder(String taskId) async {
    if (kIsWeb) return;
    await _plugin.cancel(_idFromTaskId(taskId));
  }

  // ── 立即发送通知（测试用）──────────────────────────────────────
  Future<void> showImmediate({
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) await initialize();

    await _plugin.show(
      0,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'task_reminders',
          '任务提醒',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  /// task id → int notification id（取 hashCode 保证稳定）
  int _idFromTaskId(String taskId) => taskId.hashCode.abs() % 2147483647;
}
