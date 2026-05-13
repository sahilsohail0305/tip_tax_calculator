import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:tip_tax_calculator/model/calculation_history.dart';
import 'package:tip_tax_calculator/provider/calculator_provider.dart';
import 'package:tip_tax_calculator/provider/history_provider.dart';
import 'package:tip_tax_calculator/provider/setting_provider.dart';
import 'package:tip_tax_calculator/screens/main_shelll.dart';
import 'package:tip_tax_calculator/utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  Hive.registerAdapter(CalculationHistoryAdapter());

  // Open the box before any provider accesses it
  await Hive.openBox<CalculationHistory>('history');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => CalculatorProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ],
      child: MaterialApp(
        title: 'Tip & Tax Calculator',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const MainShell(),
      ),
    );
  }
}
