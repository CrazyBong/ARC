import '../models/profile_model.dart';
import '../local/hive_service.dart';

class ProfileRepository {
  static const String _profileKey = 'user_profile';

  ProfileModel getProfile() {
    return HiveService.profileBox.get(_profileKey) ??
        ProfileModel.newUser('Warrior');
  }

  Future<void> saveProfile(ProfileModel profile) async {
    await HiveService.profileBox.put(_profileKey, profile);
  }

  Future<ProfileModel> awardXP(int xp) async {
    final profile = getProfile();
    profile.totalXP += xp;

    // Check for level up
    while (profile.totalXP >= profile.xpForNextLevel) {
      profile.level += 1;
    }

    // Update streak
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (profile.lastActiveDate != null) {
      final lastActive = DateTime(
        profile.lastActiveDate!.year,
        profile.lastActiveDate!.month,
        profile.lastActiveDate!.day,
      );
      final diff = today.difference(lastActive).inDays;
      if (diff == 1) {
        profile.currentStreak += 1;
      } else if (diff > 1) {
        profile.currentStreak = 1;
      }
    } else {
      profile.currentStreak = 1;
    }
    profile.lastActiveDate = now;
    profile.tasksCompleted += 1;

    await saveProfile(profile);
    return profile;
  }

  Future<void> ensureProfileExists() async {
    if (!HiveService.profileBox.containsKey(_profileKey)) {
      await saveProfile(ProfileModel.newUser('Warrior'));
    }
  }
}
