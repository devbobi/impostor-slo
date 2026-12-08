import 'package:flutter/material.dart';

import 'screens/domov_screen.dart';
import 'theme/app_theme.dart';

class PodajNaprejApp extends StatelessWidget {
  const PodajNaprejApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Podaj naprej',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.temna(),
      home: const DomovScreen(),
    );
  }
}
