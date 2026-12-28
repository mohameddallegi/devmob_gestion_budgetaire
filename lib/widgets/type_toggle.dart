import 'package:flutter/material.dart' hide Category;

import '../models/tx_type.dart';
import '../theme.dart';

/// "Expense | Income" switch used on the Add Transaction and Create Category screens.
class TypeToggle extends StatelessWidget {
  const TypeToggle({super.key, required this.value, required this.onChanged});

  final TxType value;
  final ValueChanged<TxType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _button(TxType.expense)),
        const SizedBox(width: 12),
        Expanded(child: _button(TxType.income)),
      ],
    );
  }

  Widget _button(TxType type) {
    final selected = value == type;
    return ElevatedButton(
      onPressed: () => onChanged(type),
      style: selected
          ? null
          : ElevatedButton.styleFrom(
              backgroundColor: AppColors.lightBlue,
              foregroundColor: AppColors.textDark,
            ),
      child: Text(type.label),
    );
  }
}
