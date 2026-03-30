// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProfileModelAdapter extends TypeAdapter<ProfileModel> {
  @override
  final int typeId = 1;

  @override
  ProfileModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProfileModel()
      ..displayName = fields[0] as String
      ..level = fields[1] as int
      ..totalXP = fields[2] as int
      ..currentStreak = fields[3] as int
      ..lastActiveDate = fields[4] as DateTime?
      ..accentColor = fields[5] as String
      ..themeMode = fields[6] as String
      ..streakFreezeTokens = fields[7] as int
      ..unlockedBadgeIds = (fields[8] as List).cast<String>()
      ..calendarConnected = fields[9] as bool
      ..calendarEmail = fields[10] as String?
      ..joinedAt = fields[11] as DateTime
      ..tasksCompleted = fields[12] as int
      ..profileImageBase64 = fields[13] as String?
      ..onboardingCompleted = fields[14] as bool;
  }

  @override
  void write(BinaryWriter writer, ProfileModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.displayName)
      ..writeByte(1)
      ..write(obj.level)
      ..writeByte(2)
      ..write(obj.totalXP)
      ..writeByte(3)
      ..write(obj.currentStreak)
      ..writeByte(4)
      ..write(obj.lastActiveDate)
      ..writeByte(5)
      ..write(obj.accentColor)
      ..writeByte(6)
      ..write(obj.themeMode)
      ..writeByte(7)
      ..write(obj.streakFreezeTokens)
      ..writeByte(8)
      ..write(obj.unlockedBadgeIds)
      ..writeByte(9)
      ..write(obj.calendarConnected)
      ..writeByte(10)
      ..write(obj.calendarEmail)
      ..writeByte(11)
      ..write(obj.joinedAt)
      ..writeByte(12)
      ..write(obj.tasksCompleted)
      ..writeByte(13)
      ..write(obj.profileImageBase64)
      ..writeByte(14)
      ..write(obj.onboardingCompleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProfileModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
