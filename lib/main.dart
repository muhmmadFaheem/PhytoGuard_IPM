import 'package:flutter/material.dart';
import 'package:plantphyto_ipm/constants/app_theme.dart';
import 'package:plantphyto_ipm/providers/log_book_provider.dart';
import 'package:plantphyto_ipm/services/hive_logbook_services.dart';
import 'package:plantphyto_ipm/views/main_navigation.dart';
import 'package:provider/provider.dart';
import 'providers/scanner_provider.dart';
import 'providers/weather_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive Local NoSQL Database
  await HiveLogbookService.initHive();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WeatherProvider()..loadWeatherRisk()),
        ChangeNotifierProvider(create: (_) => ScannerProvider()),
        ChangeNotifierProvider(create: (_) => LogbookProvider()..loadLogs()),
      ],
      child: const PhytoGuardApp(),
    ),
  );
}

class PhytoGuardApp extends StatelessWidget {
  const PhytoGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PhytoGuard IPM',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainNavigationScreen(),
    );
  }
}
