import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'ui/screens/main_navigation.dart';
import 'core/design_tokens.dart';
import 'core/providers/dengue_provider.dart';
import 'core/config/environment.dart';

void main() {
  // Print environment configuration
  Environment.printConfig();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DengueProvider()..initialize()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dengue Sentinel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.bg,
        appBarTheme: const AppBarTheme(backgroundColor: AppColors.surface),
      ),
      home: const MainNavigation(),
    );
  }
}
 
