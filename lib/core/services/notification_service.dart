import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';
import 'dart:math';

class SlangNotificationService {
  static final FlutterLocalNotificationsPlugin notificationsPlugin = FlutterLocalNotificationsPlugin();

  static const List<String> slangMessages = [
    "WAKE UP WARRIOR, THE TASKS AIN'T GONNA CRUSH THEMSELVES NGL.",
    "NO CAP, YOUR DISCIPLINE IS LOOKING A BIT WEAK RN. GET BACK TO THE GRIND.",
    "STREAK CHECK! DON'T LET YOUR HARD WORK GO TO WASTE, BOSS.",
    "REAL ONES STAY ON TOP OF THE GOALS. ARC IS WAITING.",
    "HUSTLE HARD OR GO HOME. NO MID ALLOWED TODAY.",
    "VIBE CHECK: YOUR PRODUCTIVITY IS MID. LET'S FIX THAT.",
    "BIG STEPPER ENERGY ONLY. LOG SOME TASKS OR GO TAKE A NAP.",
    "STAY AGGRESSIVE. THE COMPETITION IS ALREADY WORKING.",
  ];

  static Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsDarwin = DarwinInitializationSettings();
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );
    await notificationsPlugin.initialize(initializationSettings);
  }

  static void scheduleSlangNudge() {
    Workmanager().registerPeriodicTask(
      "slang_nudge_periodic",
      "slang_nudge_task",
      frequency: const Duration(hours: 4),
    );
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    await SlangNotificationService.init();
    final random = Random();
    final message = SlangNotificationService.slangMessages[random.nextInt(SlangNotificationService.slangMessages.length)];

    const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'slang_nudges',
      'Slang Nudges',
      channelDescription: 'Slang motivation nudges',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    // HapticFeedback removed as it crashes in background isolates
    await SlangNotificationService.notificationsPlugin.show(
      random.nextInt(999999), // Prevent overwriting previous notifications
      'ARC.',
      message,
      platformChannelSpecifics,
    );

    return Future.value(true);
  });
}
