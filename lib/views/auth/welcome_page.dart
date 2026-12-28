import 'package:flutter/material.dart';

import '../../theme.dart';
import 'login_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            color: AppColors.navy,
          ),
          const Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'DEVMOB',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: AppColors.navy,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Manage your money smarter',
                    style: TextStyle(fontSize: 17, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LoginPage()),
              ),
              child: const Text('Get Started'),
            ),
          ),
          Container(
            height: 90,
            width: double.infinity,
            margin: const EdgeInsets.only(top: 32),
            color: AppColors.lightBlue,
          ),
        ],
      ),
    );
  }
}
