import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../theme.dart';
import '../../utils/csv_export.dart';
import '../../widgets/app_bar.dart';
import 'budget_goal_page.dart';
import 'change_password_page.dart';
import 'edit_profile_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar('Settings'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _Tile(
            title: 'Account',
            subtitle: 'Personal information',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EditProfilePage()),
            ),
          ),
          _Tile(
            title: 'Budget goals',
            subtitle: 'Monthly limits per category',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BudgetGoalPage()),
            ),
          ),
          _Tile(
            title: 'Notifications',
            subtitle: 'Manage alerts',
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'You get a warning when an expense brings a budget goal near or over its limit.',
                ),
              ),
            ),
          ),
          _Tile(
            title: 'Security',
            subtitle: 'Password and privacy',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
            ),
          ),
          const _Tile(title: 'Currency', subtitle: 'Tunisian Dinar (DT)'),
          _Tile(
            title: 'Backup',
            subtitle: 'Copy your transactions as CSV',
            onTap: () => _backup(context),
          ),
          _Tile(
            title: 'Help',
            subtitle: 'About this app',
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'DEVMOB',
              applicationVersion: '1.0.0',
              children: const [
                Text('Personal budget tracker: income, expenses, categories, '
                    'monthly goals and charts.'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerBg,
              foregroundColor: AppColors.textDark,
            ),
            onPressed: () => _logout(context),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  Future<void> _backup(BuildContext context) async {
    final transactions = context.read<TransactionProvider>().transactions;
    final categories = context.read<BudgetProvider>().categories;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(text: transactionsToCsv(transactions, categories)),
    );
    messenger.showSnackBar(
      SnackBar(content: Text('${transactions.length} transactions copied as CSV.')),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final transactions = context.read<TransactionProvider>();
    final budget = context.read<BudgetProvider>();
    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);
    transactions.clear();
    budget.clear();
    await auth.logout();
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.title, required this.subtitle, this.onTap});

  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  const Icon(Icons.chevron_right, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
