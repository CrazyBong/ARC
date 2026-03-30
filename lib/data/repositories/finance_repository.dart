import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';
import '../local/hive_service.dart';

class FinanceRepository {
  final Box<TransactionModel> _box = HiveService.financeBox;

  List<TransactionModel> getAllTransactions() {
    final list = _box.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await _box.put(transaction.id, transaction);
  }

  Future<void> deleteTransaction(String id) async {
    await _box.delete(id);
  }

  double getTotalIncome() {
    return _box.values
        .where((t) => !t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getTotalExpenses() {
    return _box.values
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getBalance() {
    return getTotalIncome() - getTotalExpenses();
  }
}
