import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/profile_model.dart';
import '../../data/repositories/profile_repository.dart';

final profileRepositoryProvider =
    Provider<ProfileRepository>((_) => ProfileRepository());

class ProfileNotifier extends StateNotifier<ProfileModel> {
  final ProfileRepository _repo;

  ProfileNotifier(this._repo) : super(_repo.getProfile());

  Future<bool> awardXP(int xp) async {
    final oldLevel = state.level;
    final updated = await _repo.awardXP(xp);
    state = updated;
    return updated.level > oldLevel; // returns true if leveled up
  }

  Future<void> updateName(String name) async {
    // Fetch a fresh copy, mutate, persist, then reassign to avoid
    // direct mutation of the current state object (Riverpod anti-pattern).
    final profile = _repo.getProfile();
    profile.displayName = name;
    await _repo.saveProfile(profile);
    state = _repo.getProfile();
  }

  Future<void> updateProfileImage(String base64Image) async {
    final profile = _repo.getProfile();
    profile.profileImageBase64 = base64Image;
    await _repo.saveProfile(profile);
    state = _repo.getProfile();
  }

  void refresh() {
    state = _repo.getProfile();
  }
}

final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, ProfileModel>((ref) {
  return ProfileNotifier(ref.read(profileRepositoryProvider));
});
