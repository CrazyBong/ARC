import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'dart:math';

class NotificationManager {
  static final NotificationManager _instance = NotificationManager._internal();
  factory NotificationManager() => _instance;
  NotificationManager._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  final List<String> _slangMessages = [
    "EYO WARRIOR! DON'T LET YOUR TASKS BECOME GHOSTS. CRUSH 'EM! ⚡",
    "THE GRIND NEVER STOPS. GO CHECK YOUR QUEST LOG. 🦾",
    "XP IS WAITING. DON'T BE A NOOB. COMPLETE YOUR TASKS! 🔥",
    "YOU WANNA LEVEL UP OR WHAT? DO THE WORK! ⚔️",
    "STREAK AT RISK! DON'T FAIL THE TRIBE now. 👺",
    "TASKS ARE PILING UP LIKE TRASH. CLEAN 'EM UP! 🗑️",
    "GOAT VIBES ONLY. GO FINISH THAT HIGH PRIORITY TASK! 🐐",
    "WAKE UP AND SMELL THE XP. THE WORLD NEEDS YOU! 🌍",
  ];

  Future<void> init() async {
    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    } catch (_) {}
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const InitializationSettings settings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _notificationsPlugin.initialize(settings);
  }

  Future<void> scheduleSlangNotification() async {
    final randomMsg = _slangMessages[Random().nextInt(_slangMessages.length)];
    
    // Schedule for 4-6 hours from now
    final delayHours = 4 + Random().nextInt(3); 
    final scheduledTime = tz.TZDateTime.now(tz.local).add(Duration(hours: delayHours));

    await _notificationsPlugin.zonedSchedule(
      0,
      'ARC OS: STATUS UPDATE',
      randomMsg,
      scheduledTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'slang_notifications',
          'Slang Notifications',
          channelDescription: 'Funky slang motivation for users',
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'ticker',
          // sound: RawResourceAndroidNotificationSound('slack_knock_brush'), // Placeholder for Slack sound
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          // sound: 'slack_knock_brush.aiff', // Placeholder for Slack sound
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
