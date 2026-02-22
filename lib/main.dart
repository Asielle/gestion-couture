import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:gestion_couture/screens/home_screen.dart';
import 'package:gestion_couture/screens/setup_screen.dart';
import 'package:gestion_couture/services/local_storage_service.dart';
import 'package:gestion_couture/services/database_service.dart';
import 'package:gestion_couture/services/notification_service.dart';
import 'package:gestion_couture/services/subscription_service.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:gestion_couture/utils/app_colors.dart';
import 'package:gestion_couture/widgets/footer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await initializeDateFormatting('fr', null);
  Intl.defaultLocale = 'fr';
  await DatabaseService().init();
  await NotificationService().init();
  runApp(
    MultiProvider(
      providers: [
        Provider<SubscriptionService>(create: (_) => SubscriptionService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Future<bool> _isConfiguredFuture;

  @override
  void initState() {
    super.initState();
    _isConfiguredFuture = LocalStorageService().isAppConfigured();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isConfiguredFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        } else if (snapshot.hasError) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: Text('Error: ${snapshot.error}'),
              ),
            ),
          );
        } else {
          final isConfigured = snapshot.data ?? false;
          return _MyAppThemedWidget(isConfigured: isConfigured);
        }
      },
    );
  }
}

class _MyAppThemedWidget extends StatelessWidget {
  final bool isConfigured;
  const _MyAppThemedWidget({required this.isConfigured});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion Couture App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: AppColors.primaryViolet,
        scaffoldBackgroundColor: AppColors.darkBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkBackground,
          foregroundColor: AppColors.lightBeige,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryViolet,
          primary: AppColors.primaryViolet,
          onPrimary: AppColors.lightBeige,
          secondary: AppColors.accentGold,
          onSecondary: AppColors.darkBackground,
          surface: AppColors.darkBackground,
          onSurface: AppColors.lightBeige,
          error: Colors.red,
          onError: AppColors.lightBeige,
          brightness: Brightness.dark,
        ),
        textTheme: TextTheme(
          displayLarge: TextStyle(color: AppColors.lightBeige),
          displayMedium: TextStyle(color: AppColors.lightBeige),
          displaySmall: TextStyle(color: AppColors.lightBeige),
          headlineLarge: TextStyle(color: AppColors.lightBeige),
          headlineMedium: TextStyle(color: AppColors.lightBeige),
          headlineSmall: TextStyle(color: AppColors.lightBeige),
          titleLarge: TextStyle(color: AppColors.lightBeige),
          titleMedium: TextStyle(color: AppColors.lightBeige),
          titleSmall: TextStyle(color: AppColors.lightBeige),
          bodyLarge: TextStyle(color: AppColors.lightBeige),
          bodyMedium: TextStyle(color: AppColors.lightBeige),
          bodySmall: TextStyle(color: AppColors.lightBeige),
          labelLarge: TextStyle(color: AppColors.primaryViolet),
          labelMedium: TextStyle(color: AppColors.lightBeige),
          labelSmall: TextStyle(color: AppColors.lightBeige),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          foregroundColor: AppColors.darkBackground,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: AppColors.darkBackground,
            backgroundColor: AppColors.accentGold,
          ),
        ),
      ),
      builder: (context, child) {
        return Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            Expanded(child: child ?? const SizedBox.shrink()),
            const Footer(),
          ],
        );
      },
      home: isConfigured ? const HomeScreen() : const SetupScreen(),
    );
  }
}
