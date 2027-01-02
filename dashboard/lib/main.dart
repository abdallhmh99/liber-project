import 'package:flutter/material.dart';

import 'layouts/dashboard_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const LiberDashboard());
}

class LiberDashboard extends StatelessWidget {
  const LiberDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Liber | Owner dashboard',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const DashboardShell(),
    );
  }
}
