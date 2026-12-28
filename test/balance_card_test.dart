import 'package:devmob_gestion_budgetaire/views/dashboard/balance_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('BalanceCard shows balance, income and expenses', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BalanceCard(balance: 2450, income: 3200, expense: 750),
        ),
      ),
    );

    expect(find.text('Total balance'), findsOneWidget);
    expect(find.text('2,450.00 DT'), findsOneWidget);
    expect(find.text('3,200.00 DT'), findsOneWidget);
    expect(find.text('750.00 DT'), findsOneWidget);
  });
}
