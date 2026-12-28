import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/budget_provider.dart';
import 'providers/transaction_provider.dart';
import 'services/auth_service.dart';
import 'services/budget_service.dart';
import 'services/memory_repository.dart';
import 'services/repository.dart';
import 'services/sqlite_repository.dart';
import 'services/transaction_service.dart';
import 'theme.dart';
import 'views/auth/auth_gate.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // sqflite does not run in the browser, so Chrome uses an in-memory store
  // (data is lost on refresh). Android/iOS use the real SQLite database.
  final BudgetRepository repository =
      kIsWeb ? MemoryRepository() : SqliteRepository();
  runApp(DevmobApp(repository: repository));
}

class DevmobApp extends StatelessWidget {
  const DevmobApp({super.key, required this.repository});

  final BudgetRepository repository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            AuthService(repository, const FlutterSecureStorage()),
          )..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => TransactionProvider(TransactionService(repository)),
        ),
        ChangeNotifierProvider(
          create: (_) => BudgetProvider(BudgetService(repository)),
        ),
      ],
      child: MaterialApp(
        title: 'DEVMOB',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const AuthGate(),
      ),
    );
  }
}
