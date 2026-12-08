import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frudence/features/transaction/domain/entities/transaction.dart';

class TransactionState {
  final DateTime selectedTransactionDate;
  final List<Transaction> transactions;

  TransactionState({
    required this.selectedTransactionDate,
    required Iterable<Transaction> transactions,
  }) : transactions = List.unmodifiable(transactions);
}

class TransactionCubit extends Cubit<TransactionState> {
  factory TransactionCubit(
    DateTime selectedTransactionDate,
    Iterable<Transaction> transactions,
  ) {
    return TransactionCubit._(
      List<Transaction>.unmodifiable(transactions),
      DateTime(selectedTransactionDate.year, selectedTransactionDate.month),
    );
  }

  TransactionCubit._(this._allTransactions, DateTime selectedTransactionDate)
    : super(_stateForMonth(_allTransactions, selectedTransactionDate));

  final List<Transaction> _allTransactions;

  void selectMonth(int year, int month) {
    final selectedTransactionDate = DateTime(year, month);
    if (state.selectedTransactionDate == selectedTransactionDate) return;

    emit(_stateForMonth(_allTransactions, selectedTransactionDate));
  }

  static TransactionState _stateForMonth(
    List<Transaction> transactions,
    DateTime selectedTransactionDate,
  ) {
    return TransactionState(
      selectedTransactionDate: selectedTransactionDate,
      transactions: transactions.where(
        (transaction) =>
            transaction.occurredAt.year == selectedTransactionDate.year &&
            transaction.occurredAt.month == selectedTransactionDate.month,
      ),
    );
  }
}
