import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'category_model.g.dart';

@HiveType(typeId: 4)
class CategoryModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late int colorValue;

  CategoryModel();

  factory CategoryModel.create({
    required String name,
    required int colorValue,
  }) {
    return CategoryModel()
      ..id = const Uuid().v4()
      ..name = name
      ..colorValue = colorValue;
  }
}
