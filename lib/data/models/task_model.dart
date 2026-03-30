import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  String? description;

  @HiveField(3)
  DateTime? dueDate;

  @HiveField(4)
  late int priority; // 0=LOW 1=MED 2=HIGH

  @HiveField(5)
  late String categoryId;

  @HiveField(6)
  late String status; // 'todo' | 'inProgress' | 'done'

  @HiveField(7)
  String? repeatRule; // none|daily|weekly|monthly

  @HiveField(8)
  bool addToCalendar = false;

  @HiveField(9)
  String? calendarEventId;

  @HiveField(10)
  late DateTime createdAt;

  @HiveField(11)
  DateTime? completedAt;

  @HiveField(12)
  late int xpReward;

  @HiveField(13)
  bool reminderEnabled = false;

  @HiveField(14)
  int? reminderOffsetMinutes;

  @HiveField(15)
  String? audioPath;

  @HiveField(16)
  String? imagePath;

  @HiveField(17)
  String? videoPath;

  @HiveField(18)
  String? drawingPath;

  TaskModel();

  factory TaskModel.create({
    required String title,
    String? description,
    DateTime? dueDate,
    int priority = 1,
    String categoryId = 'personal',
    String? repeatRule,
    bool reminderEnabled = false,
    int? reminderOffsetMinutes,
    String? audioPath,
    String? imagePath,
    String? videoPath,
    String? drawingPath,
  }) {
    final model = TaskModel()
      ..id = const Uuid().v4()
      ..title = title
      ..description = description
      ..dueDate = dueDate
      ..priority = priority
      ..categoryId = categoryId
      ..status = 'todo'
      ..repeatRule = repeatRule
      ..createdAt = DateTime.now()
      ..reminderEnabled = reminderEnabled
      ..reminderOffsetMinutes = reminderOffsetMinutes
      ..audioPath = audioPath
      ..imagePath = imagePath
      ..videoPath = videoPath
      ..drawingPath = drawingPath
      ..xpReward = _calcXP(priority, dueDate, description);
    return model;
  }

  static int _calcXP(int priority, DateTime? dueDate, String? description) {
    int base = 10;
    int priorityBonus = priority == 2 ? 30 : priority == 1 ? 15 : 5;
    int dueDateBonus = dueDate != null ? 10 : 0;
    int descBonus = (description?.isNotEmpty == true) ? 5 : 0;
    return base + priorityBonus + dueDateBonus + descBonus;
  }

  bool get isDone => status == 'done';
  bool get isOverdue =>
      !isDone &&
      dueDate != null &&
      dueDate!.isBefore(DateTime.now());

  String get priorityLabel {
    switch (priority) {
      case 2:
        return 'HIGH';
      case 1:
        return 'MED';
      default:
        return 'LOW';
    }
  }
}
