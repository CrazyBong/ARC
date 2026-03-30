import 'package:hive/hive.dart';

part 'profile_model.g.dart';

@HiveType(typeId: 1)
class ProfileModel extends HiveObject {
  @HiveField(0)
  late String displayName;

  @HiveField(1)
  late int level;

  @HiveField(2)
  late int totalXP;

  @HiveField(3)
  late int currentStreak;

  @HiveField(4)
  DateTime? lastActiveDate;

  @HiveField(5)
  late String accentColor; // hex string, default '#FEDC7B'

  @HiveField(6)
  late String themeMode; // light|dark|system

  @HiveField(7)
  int streakFreezeTokens = 0;

  @HiveField(8)
  List<String> unlockedBadgeIds = [];

  @HiveField(9)
  bool calendarConnected = false;

  @HiveField(10)
  String? calendarEmail;

  @HiveField(11)
  late DateTime joinedAt;

  @HiveField(12)
  late int tasksCompleted;

  @HiveField(13)
  String? profileImageBase64;

  @HiveField(14)
  bool onboardingCompleted = false;

  ProfileModel();

  factory ProfileModel.newUser(String name) {
    return ProfileModel()
      ..displayName = name
      ..level = 1
      ..totalXP = 0
      ..currentStreak = 0
      ..accentColor = '#FEDC7B'
      ..themeMode = 'light'
      ..streakFreezeTokens = 0
      ..unlockedBadgeIds = []
      ..calendarConnected = false
      ..joinedAt = DateTime.now()
      ..tasksCompleted = 0;
  }

  /// XP needed to reach the NEXT level from start
  static int xpForLevel(int level) => (100 * level * (level + 1)) ~/ 2;

  /// XP accumulated by start of current level
  int get xpAtCurrentLevel => level <= 1 ? 0 : xpForLevel(level - 1);

  /// XP needed to advance to next level
  int get xpForNextLevel => xpForLevel(level);

  /// XP within this level (for progress bar)
  int get xpInCurrentLevel => totalXP - xpAtCurrentLevel;

  /// Total XP needed for this level span
  int get xpRequiredForLevel => xpForNextLevel - xpAtCurrentLevel;

  /// 0.0–1.0 progress toward next level
  double get levelProgress =>
      xpRequiredForLevel == 0
          ? 1.0
          : (xpInCurrentLevel / xpRequiredForLevel).clamp(0.0, 1.0);

  String get levelTitle {
    if (level >= 50) return 'THE UNDYING';
    if (level >= 35) return 'LEGENDARY TASKER';
    if (level >= 25) return 'EFFICIENCY MASTER';
    if (level >= 18) return 'DEADLINE DESTROYER';
    if (level >= 12) return 'TASK OVERLORD';
    if (level >= 8) return 'FOCUS WARRIOR';
    if (level >= 5) return 'PRODUCTIVITY GRUNT';
    if (level >= 3) return 'TASK APPRENTICE';
    return 'ROOKIE';
  }
}
