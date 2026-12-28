import 'package:flutter/material.dart' hide Category;
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../theme.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/category_card.dart';
import 'create_category_page.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final budget = context.watch<BudgetProvider>();
    final transactions = context.watch<TransactionProvider>().transactions;

    String countLabel(Category c) {
      final n = transactions.where((t) => t.categoryId == c.id).length;
      return n == 1 ? '1 transaction' : '$n transactions';
    }

    return Scaffold(
      appBar: buildAppBar('Categories'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _section('Expenses'),
          _grid(budget.expenseCategories, countLabel),
          const SizedBox(height: 20),
          _section('Income'),
          _grid(budget.incomeCategories, countLabel),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CreateCategoryPage()),
            ),
            child: const Text('+ Create Category'),
          ),
        ],
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      );

  Widget _grid(List<Category> categories, String Function(Category) subtitle) {
    if (categories.isEmpty) {
      return const Text(
        'No categories yet.',
        style: TextStyle(color: AppColors.textMuted),
      );
    }
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        for (final c in categories) CategoryCard(category: c, subtitle: subtitle(c)),
      ],
    );
  }
}
