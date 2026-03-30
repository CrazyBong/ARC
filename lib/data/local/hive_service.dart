import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';
import '../models/profile_model.dart';
import '../models/note_model.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';

class HiveService {
  static const String tasksBoxName = 'tasks';
  static const String profileBoxName = 'profile';
  static const String notesBoxName = 'notes';
  static const String financeBoxName = 'finance';
  static const String categoriesBoxName = 'categories';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ProfileModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(NoteModelAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(TransactionModelAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(CategoryModelAdapter());
    }

    await Hive.openBox<TaskModel>(tasksBoxName);
    await Hive.openBox<ProfileModel>(profileBoxName);
    await Hive.openBox<NoteModel>(notesBoxName);
    await Hive.openBox<TransactionModel>(financeBoxName);
    await Hive.openBox<CategoryModel>(categoriesBoxName);
  }

  static Box<TaskModel> get tasksBox => Hive.box<TaskModel>(tasksBoxName);
  static Box<ProfileModel> get profileBox => Hive.box<ProfileModel>(profileBoxName);
  static Box<NoteModel> get notesBox => Hive.box<NoteModel>(notesBoxName);
  static Box<TransactionModel> get financeBox => Hive.box<TransactionModel>(financeBoxName);
  static Box<CategoryModel> get categoriesBox => Hive.box<CategoryModel>(categoriesBoxName);

  static Future<void> close() async {
    await Hive.close();
  }
}
