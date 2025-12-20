import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'onboarding/landingPage.dart' as landingPage;
import 'auth/logInPage.dart' as loginPage;
import 'auth/register.dart';
import 'auth/recoverPassword.dart';
import 'auth/recover_password_success.dart';
import 'auth/success_login.dart';
import 'auth/notification_permission.dart';
import 'auth/location_permission.dart';
import 'home/home_page.dart';
import 'profile/profile_page.dart';
import 'profile/personal_information_page.dart';
import 'profile/my_addresses_page.dart';
import 'profile/payment_cards_page.dart';
import 'shop/checkout_page.dart';
import 'services/initialize_data_service.dart';
import 'kitchen/kitchen_login_page.dart';
import 'kitchen/kitchen_page.dart';
import 'admin/admin_login_page.dart';
import 'admin/admin_dashboard_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        throw Exception('Firebase initialization timeout');
      },
    );
    print('✅ Firebase initialized successfully');

    // Initialize menu data with timeout - don't block app startup
    try {
      final initService = InitializeDataService();
      await initService.initializeAllData().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          print('⚠️ Menu data sync timeout - continuing without sync');
        },
      );
      print('✅ Menu data synchronized');
    } catch (e) {
      print('⚠️ Data initialization error: $e');
      // Continue anyway - app can work without initial data sync
    }
  } catch (e) {
    print('❌ Firebase initialization error: $e');
    // Continue anyway - let the app handle Firebase errors gracefully
  }

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pico de Gallo',
      // Spanish localization for DatePicker and other Material widgets
      locale: const Locale('es', 'ES'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', 'ES'), // Spanish
        Locale('en', 'US'), // English (fallback)
      ],
      theme: ThemeData(
        fontFamily: 'Poppins',
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            letterSpacing: -0.06,
          ),
          displayMedium: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            letterSpacing: -0.06,
          ),
          displaySmall: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            letterSpacing: -0.06,
          ),
          headlineLarge: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            letterSpacing: -0.06,
          ),
          headlineMedium: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            letterSpacing: -0.06,
          ),
          headlineSmall: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            letterSpacing: -0.06,
          ),
          titleLarge: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            letterSpacing: -0.06,
          ),
          titleMedium: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            letterSpacing: -0.06,
          ),
          titleSmall: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            letterSpacing: -0.06,
          ),
          bodyLarge: TextStyle(fontFamily: 'Poppins'),
          bodyMedium: TextStyle(fontFamily: 'Poppins'),
          bodySmall: TextStyle(fontFamily: 'Poppins'),
          labelLarge: TextStyle(fontFamily: 'Poppins'),
          labelMedium: TextStyle(fontFamily: 'Poppins'),
          labelSmall: TextStyle(fontFamily: 'Poppins'),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            textStyle: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            textStyle: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            textStyle: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          hintStyle: TextStyle(fontFamily: 'Poppins'),
          labelStyle: TextStyle(fontFamily: 'Poppins'),
          helperStyle: TextStyle(fontFamily: 'Poppins'),
          errorStyle: TextStyle(fontFamily: 'Poppins'),
        ),
        appBarTheme: const AppBarTheme(
          titleTextStyle: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.2,
          ),
        ),
        snackBarTheme: const SnackBarThemeData(
          contentTextStyle: TextStyle(fontFamily: 'Poppins'),
        ),
        dialogTheme: const DialogThemeData(
          titleTextStyle: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.2,
          ),
          contentTextStyle: TextStyle(fontFamily: 'Poppins'),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => landingPage.LandingPage(),
        '/login': (context) => loginPage.LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/forgot-password': (context) => const RecoverPasswordPage(),
        // '/verify-code' route removed - use Navigator.push with email parameter
        // '/reset-password' route removed - use Navigator.push with email parameter
        '/password-success': (context) => const RecoverPassword3Page(),
        '/login-success': (context) => const SuccessLoginPage(),
        '/notification-permission': (context) =>
            const NotificationPermissionPage(),
        '/location-permission': (context) => const LocationPermissionPage(),
        '/home': (context) => const HomePage(),
        '/profile': (context) => const ProfilePage(),
        '/personal-information': (context) => const PersonalInformationPage(),
        '/my-addresses': (context) => const MyAddressesPage(),
        '/payment-cards': (context) => const PaymentCardsPage(),
        '/checkout': (context) => const CheckoutPage(),
        '/kitchen-login': (context) => const KitchenLoginPage(),
        '/kitchen': (context) => const KitchenPage(),
        '/admin-login': (context) => const AdminLoginPage(),
        '/admin': (context) => const AdminDashboardPage(),
      },
    );
  }
}
