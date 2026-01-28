import 'package:flutter/material.dart';
import 'package:omega_clothing/screens/home_screen.dart';
import 'package:omega_clothing/services/database_service.dart'; // Future import
import 'package:omega_clothing/services/notification_service.dart'; // Import NotificationService
import 'package:intl/date_symbol_data_local.dart'; // New import for locale data
import 'package:intl/intl.dart'; // Import Intl for defaultLocale
import 'package:omega_clothing/utils/app_colors.dart'; // Import the new AppColors file

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize locale data for 'fr' (French)
  await initializeDateFormatting('fr', null); // This is the crucial line
  Intl.defaultLocale = 'fr'; // Set default locale for Intl operations
  await DatabaseService().init(); // Initialize database early
  await NotificationService().init(); // Initialize notification service
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Define custom color palette


    return MaterialApp(
      title: 'Oméga Clothing',
      debugShowCheckedModeBanner: false, // Remove debug banner
      theme: ThemeData(
        brightness: Brightness.dark, // Overall dark theme
        primaryColor: AppColors.primaryViolet,
        scaffoldBackgroundColor: AppColors.darkBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkBackground,
          foregroundColor: AppColors.lightBeige, // Text color on app bar
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryViolet,
          primary: AppColors.primaryViolet,
          onPrimary: AppColors.lightBeige,
          secondary: AppColors.accentGold,
          onSecondary: AppColors.darkBackground,

          surface: AppColors.darkBackground,
          onSurface: AppColors.lightBeige,
          error: Colors.red, // For error states
          onError: AppColors.lightBeige,
          brightness: Brightness.dark,
        ),
        textTheme: TextTheme(
          // Define typography here if specific fonts are needed
          // For now, use default dark theme text styles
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
          labelLarge: TextStyle(color: AppColors.primaryViolet), // Buttons, etc.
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
        // Custom color for statuses
        // red for overdue
        // yellow for in progress
        // green for completed
      ),
      home: const HomeScreen(), // Use our custom home screen
    );
  }
}

