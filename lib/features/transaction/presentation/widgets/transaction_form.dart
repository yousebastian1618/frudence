import 'package:flutter/material.dart';
import 'package:frudence/features/transaction/domain/entities/transaction.dart';

class AddTransactionForm extends StatefulWidget {
  const AddTransactionForm({
    super.key
  });

  @override
  State<AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<AddTransactionForm> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _amountController = TextEditingController();

  TransactionType _type = TransactionType.expense;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final transaction = Transaction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      amount: double.parse(_amountController.text),
      transactionType: _type,
      categoryId: 'cat_shopping',
      occurredAt: DateTime.now()
    );

    Navigator.pop(context, transaction);

    @override
    Widget build(BuildContext context) {
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,0,20,MediaQuery.viewInsetsOf(context).bottom + 20
        ),
        child: Form(
          key: _formKey,
          child: Column(
            
          )
        )
      )
    }
  }

}