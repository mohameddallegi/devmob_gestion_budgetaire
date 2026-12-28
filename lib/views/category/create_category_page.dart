import 'package:flutter/material.dart' hide Category;
import 'package:provider/provider.dart';

import '../../models/tx_type.dart';
import '../../providers/budget_provider.dart';
import '../../theme.dart';
import '../../utils/category_icons.dart';
import '../../utils/validators.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/type_toggle.dart';

class CreateCategoryPage extends StatefulWidget {
  const CreateCategoryPage({super.key});

  @override
  State<CreateCategoryPage> createState() => _CreateCategoryPageState();
}

class _CreateCategoryPageState extends State<CreateCategoryPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  TxType _type = TxType.expense;
  String _iconKey = kCategoryIcons.keys.first;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final budget = context.read<BudgetProvider>();
    final navigator = Navigator.of(context);
    final error = await budget.addCategory(
      name: _name.text,
      type: _type,
      iconKey: _iconKey,
    );
    if (error == null) {
      navigator.pop();
    } else {
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar('Create Category'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: inputDecoration('Category name'),
                validator: (v) => requiredField(v, 'Enter a name'),
              ),
              const SizedBox(height: 24),
              const Text(
                'Category type',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              TypeToggle(value: _type, onChanged: (t) => setState(() => _type = t)),
              const SizedBox(height: 24),
              const Text(
                'Choose an icon',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final entry in kCategoryIcons.entries)
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _iconKey = entry.key),
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: _iconKey == entry.key
                              ? AppColors.lightBlue
                              : AppColors.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _iconKey == entry.key
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Icon(entry.value, color: AppColors.navy),
                      ),
                    ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: const TextStyle(color: AppColors.danger)),
              ],
              const SizedBox(height: 28),
              ElevatedButton(onPressed: _save, child: const Text('Save Category')),
            ],
          ),
        ),
      ),
    );
  }
}
