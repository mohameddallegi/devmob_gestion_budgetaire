import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// Navy header bar used by every inner screen.
PreferredSizeWidget buildAppBar(String title, {List<Widget>? actions}) {
  return AppBar(
    title: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
    backgroundColor: AppColors.navy,
    foregroundColor: Colors.white,
    elevation: 0,
    scrolledUnderElevation: 0,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    actions: actions,
  );
}
