import 'package:flutter/material.dart' hide Category;
import 'package:provider/provider.dart';

import '../../models/transaction.dart';
import '../../models/tx_type.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../services/budget_service.dart';
import '../../theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/type_toggle.dart';

/// Add a transaction, or edit one when [editing] is given.
class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key, this.editing});

  final Transaction? editing;

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  static const _payments = ['Cash', 'Card', 'Bank transfer'];

  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _description = TextEditingController();
  late TxType _type;
  late DateTime _date;
  int? _categoryId;
  String _payment = 'Cash';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _type = e?.type ?? TxType.expense;
    _date = e?.date ?? DateTime.now();
    if (e != null) {
      _amount.text = e.amount.toStringAsFixed(2);
      _description.text = e.description;
      _categoryId = e.categoryId;
      _payment = _payments.contains(e.payment) ? e.payment : 'Cash';
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = context.read<AuthProvider>().user!.id!;
    final transactions = context.read<TransactionProvider>();
    final budget = context.read<BudgetProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _saving = true);
    final tx = Transaction(
      id: widget.editing?.id,
      userId: userId,
      categoryId: _categoryId!,
      amount: parseAmount(_amount.text)!,
      type: _type,
      date: _date,
      description: _description.text.trim(),
      payment: _payment,
    );
    if (widget.editing == null) {
      await transactions.add(tx);
    } else {
      await transactions.update(tx);
    }

    // Warn when this expense brings a monthly goal close to, or over, its limit.
    if (_type == TxType.expense) {
      final progress = budget.progressForCategory(
        tx.categoryId,
        transactions.transactions,
        tx.date,
      );
      if (progress != null && progress.state != GoalState.onTrack) {
        final name = budget.categoryById(tx.categoryId)?.name ?? 'this category';
        final text = progress.state == GoalState.exceeded
            ? 'Over budget: $name is ${formatMoney(-progress.remaining)} above its limit.'
            : 'Careful: only ${formatMoney(progress.remaining)} left in your $name budget.';
        messenger.showSnackBar(SnackBar(content: Text(text)));
      }
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final budget = context.watch<BudgetProvider>();
    final categories =
        _type == TxType.expense ? budget.expenseCategories : budget.incomeCategories;
    final editing = widget.editing != null;

    return Scaffold(
      appBar: buildAppBar(editing ? 'Edit Transaction' : 'Add Transaction'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Transaction type',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              TypeToggle(
                value: _type,
                onChanged: (t) => setState(() {
                  _type = t;
                  _categoryId = null;
                }),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: inputDecoration('Amount (DT)'),
                validator: (v) =>
                    parseAmount(v ?? '') == null ? 'Enter an amount greater than 0' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                key: ValueKey('category-${_type.name}'),
                initialValue:
                    categories.any((c) => c.id == _categoryId) ? _categoryId : null,
                decoration: inputDecoration('Category'),
                items: [
                  for (final c in categories)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => setState(() => _categoryId = v),
                validator: (v) => v == null ? 'Choose a category' : null,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: inputDecoration(
                    'Date',
                    suffixIcon: const Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(formatDate(_date)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _description,
                decoration: inputDecoration('Description (optional)'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _payment,
                decoration: inputDecoration('Payment method'),
                items: [
                  for (final p in _payments) DropdownMenuItem(value: p, child: Text(p)),
                ],
                onChanged: (v) => setState(() => _payment = v ?? 'Cash'),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: Text(editing ? 'Save changes' : 'Save Transaction'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
