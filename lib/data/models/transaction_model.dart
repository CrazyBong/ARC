import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'transaction_model.g.dart';

@HiveType(typeId: 3)
class TransactionModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late double amount;

  @HiveField(2)
  late String title;

  @HiveField(3)
  late String category;

  @HiveField(4)
  late DateTime date;

  @HiveField(5)
  late bool isExpense;

  TransactionModel();

  factory TransactionModel.create({
    required double amount,
    required String title,
    required String category,
    required bool isExpense,
    DateTime? date,
  }) {
    return TransactionModel()
      ..id = const Uuid().v4()
      ..amount = amount
      ..title = title
      ..category = category
      ..isExpense = isExpense
      ..date = date ?? DateTime.now();
  }
}
