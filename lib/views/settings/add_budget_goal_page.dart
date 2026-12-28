import 'package:flutter/material.dart' hide Category;
import 'package:provider/provider.dart';

import '../../models/budget_goal.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../services/budget_service.dart';
import '../../theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_bar.dart';

/// Create a monthly limit for an expense category, or edit [editing].
class AddBudgetGoalPage extends StatefulWidget {
  const AddBudgetGoalPage({super.key, required this.month, this.editing});

  final DateTime month;
  final BudgetGoal? editing;

  @override
  State<AddBudgetGoalPage> createState() => _AddBudgetGoalPageState();
}

class _AddBudgetGoalPageState extends State<AddBudgetGoalPage> {
  final _formKey = GlobalKey<FormState>();
  final _limit = TextEditingController();
  int? _categoryId;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    if (e != null) {
      _categoryId = e.categoryId;
      _limit.text = e.limit.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = context.read<AuthProvider>().user!.id!;
    final budget = context.read<BudgetProvider>();
    final navigator = Navigator.of(context);
    await budget.saveGoal(BudgetGoal(
      id: widget.editing?.id,
      userId: userId,
      categoryId: _categoryId!,
      month: BudgetService.monthKey(widget.month),
      limit: parseAmount(_limit.text)!,
    ));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<BudgetProvider>().expenseCategories;
    final editing = widget.editing != null;

    return Scaffold(
      appBar: buildAppBar(editing ? 'Edit Budget Goal' : 'Add Budget Goal'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                monthLabel(widget.month),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Setting a goal for a category that already has one replaces its limit.',
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<int>(
                initialValue: categories.any((c) => c.id == _categoryId) ? _categoryId : null,
                decoration: inputDecoration('Category'),
                items: [
                  for (final c in categories)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: editing ? null : (v) => setState(() => _categoryId = v),
                validator: (v) => v == null ? 'Choose a category' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _limit,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: inputDecoration('Monthly limit (DT)', hint: 'e.g. 150'),
                validator: (v) =>
                    parseAmount(v ?? '') == null ? 'Enter a limit greater than 0' : null,
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _save,
                child: Text(editing ? 'Save changes' : 'Save Goal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
