import 'package:flutter/material.dart';
import 'package:drowsiness_detection_app/core/theme/app_theme.dart';
import 'package:drowsiness_detection_app/routes/app_router.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Gật Gù - Driver Drowsiness Detection',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
    );
  }
}
