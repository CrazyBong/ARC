import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/finance_repository.dart';

final financeRepositoryProvider = Provider<FinanceRepository>((_) => FinanceRepository());

final financeNotifierProvider = StateNotifierProvider<FinanceNotifier, List<TransactionModel>>((ref) {
  return FinanceNotifier(ref.read(financeRepositoryProvider));
});

class FinanceNotifier extends StateNotifier<List<TransactionModel>> {
  final FinanceRepository _repo;

  FinanceNotifier(this._repo) : super([]) {
    _load();
  }

  void _load() {
    state = _repo.getAllTransactions();
  }

  void refresh() => _load();

  Future<void> addTransaction(TransactionModel transaction) async {
    await _repo.addTransaction(transaction);
    _load();
  }

  Future<void> deleteTransaction(String id) async {
    await _repo.deleteTransaction(id);
    _load();
  }

  double get totalIncome => _repo.getTotalIncome();
  double get totalExpenses => _repo.getTotalExpenses();
  double get balance => _repo.getBalance();
}
