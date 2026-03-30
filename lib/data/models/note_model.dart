import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'note_model.g.dart';

@HiveType(typeId: 2)
class NoteModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late String content;

  @HiveField(3)
  late String colorHex;

  @HiveField(4)
  late DateTime createdAt;

  @HiveField(5)
  List<String> base64Images = [];

  @HiveField(6)
  String? drawingBase64;

  NoteModel();

  factory NoteModel.create({
    required String title,
    required String content,
    required String colorHex,
  }) {
    return NoteModel()
      ..id = const Uuid().v4()
      ..title = title
      ..content = content
      ..colorHex = colorHex
      ..createdAt = DateTime.now()
      ..base64Images = []
      ..drawingBase64 = null;
  }
}
