import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frudence/app/theme/app_spacing.dart';
import 'package:frudence/core/constants/time_constants.dart';
import 'package:frudence/core/utils/constants/date_time_constants.dart';
import 'package:frudence/core/utils/formatter.dart';
import 'package:frudence/core/utils/list_utils.dart';
import 'package:frudence/core/widgets/horizontal_scroll.dart';
import 'package:frudence/features/transaction/data/dummy/sample_transactions.dart';
import 'package:frudence/features/transaction/domain/entities/transaction.dart';
import 'package:frudence/features/transaction/presentation/cubit/transaction_cubit.dart';
import 'package:frudence/features/transaction/presentation/widgets/transaction_balance_header.dart';
import 'package:frudence/features/transaction/presentation/widgets/transaction_box.dart';

class TransactionPage extends StatelessWidget {
  const TransactionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TransactionCubit>(
      create: (_) => TransactionCubit(DateTime.now(), sampleTransactions),
      child: BlocBuilder<TransactionCubit, TransactionState>(
        builder: _buildContent,
      ),
    );
  }

  Widget _buildContent(BuildContext context, TransactionState state) {
    final transactions = state.transactions;
    final selectedTransactionDate = state.selectedTransactionDate;
    final selectedIndex = selectedTransactionDate.month - 1;

    // Group Transactions by dates    
    final transactionsGroupByDates = groupBy(
      transactions,
      (item) => item.occurredAt,
    ).entries.toList();

    // Calculate the total expense
    final totalExpense = transactions.fold<double>(
      0.0,
      (total, transaction) =>
          total +
          (transaction.transactionType == TransactionType.expense
              ? transaction.amount
              : 0.0),
    );

    // Calculate the total income
    final totalIncome = transactions.fold<double>(
      0.0,
      (total, transaction) =>
          total +
          (transaction.transactionType == TransactionType.income
              ? transaction.amount
              : 0.0),
    );

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // final transaction = await showModalBottomSheet<Transaction>(
          //   context: context,
          //   isScrollControlled: true,
          //   useSafeArea: true,
          //   showDragHandle: true,
          //   builder: (context) => const AddTransactionForm()
          // );
          // if (transaction != null && context.mounted) {
          //   context.read<TransactionCubit>().addTransaction(transaction);
          // }
        },
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.defaultSpacing,
        ),
        child: SafeArea(
          child: Column(
            children: [
              HorizontalScroll(
                spacing: AppSpacing.xLargeSpacing,
                verticalPadding: AppSpacing.spacing16,
                selectedIndex: selectedIndex,
                children: [
                  for (var index = 0; index < months.length; index++)
                    Semantics(
                      selected: selectedIndex == index,
                      button: true,
                      child: InkWell(
                        onTap: () =>
                            context.read<TransactionCubit>().selectMonth(
                              selectedTransactionDate.year,
                              index + 1,
                            ),
                        child: Text(
                          months[index],
                          style: TextStyle(
                            fontWeight: selectedIndex == index
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              TransactionBalanceHeader(
                expense: totalExpense,
                income: totalIncome,
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: transactionsGroupByDates.length,
                  itemBuilder: (context, index) {
                    final group = transactionsGroupByDates[index];

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dateTimeFormatter(group.key, [
                            DateFormatElement.weekday,
                            DateTimeFormatSeparator.comma,
                            DateFormatElement.month,
                            DateFormatElement.dd,
                          ]),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        ...group.value.map(
                          (transaction) =>
                              TransactionBox(transaction: transaction),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
