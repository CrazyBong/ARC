// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 0;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskModel()
      ..id = fields[0] as String
      ..title = fields[1] as String
      ..description = fields[2] as String?
      ..dueDate = fields[3] as DateTime?
      ..priority = fields[4] as int
      ..categoryId = fields[5] as String
      ..status = fields[6] as String
      ..repeatRule = fields[7] as String?
      ..addToCalendar = fields[8] as bool
      ..calendarEventId = fields[9] as String?
      ..createdAt = fields[10] as DateTime
      ..completedAt = fields[11] as DateTime?
      ..xpReward = fields[12] as int
      ..reminderEnabled = fields[13] as bool
      ..reminderOffsetMinutes = fields[14] as int?
      ..audioPath = fields[15] as String?
      ..imagePath = fields[16] as String?
      ..videoPath = fields[17] as String?
      ..drawingPath = fields[18] as String?;
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.dueDate)
      ..writeByte(4)
      ..write(obj.priority)
      ..writeByte(5)
      ..write(obj.categoryId)
      ..writeByte(6)
      ..write(obj.status)
      ..writeByte(7)
      ..write(obj.repeatRule)
      ..writeByte(8)
      ..write(obj.addToCalendar)
      ..writeByte(9)
      ..write(obj.calendarEventId)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.completedAt)
      ..writeByte(12)
      ..write(obj.xpReward)
      ..writeByte(13)
      ..write(obj.reminderEnabled)
      ..writeByte(14)
      ..write(obj.reminderOffsetMinutes)
      ..writeByte(15)
      ..write(obj.audioPath)
      ..writeByte(16)
      ..write(obj.imagePath)
      ..writeByte(17)
      ..write(obj.videoPath)
      ..writeByte(18)
      ..write(obj.drawingPath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
