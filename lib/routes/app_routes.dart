import 'package:flutter/material.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/home_dashboard/home_dashboard.dart';
import '../presentation/recharge_screen/recharge_screen.dart';
import '../presentation/transaction_history_screen/transaction_history_screen.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/registration_screen/registration_screen.dart';
import '../presentation/settings_screen/settings_screen.dart';
import '../presentation/profile_screen/profile_screen.dart';
import '../presentation/payment_screen/payment_screen.dart';
import '../presentation/payment_screen/payment_success_screen.dart';
import '../presentation/bills_screen/bills_screen.dart';
import '../presentation/analytics_screen/analytics_screen.dart';
import '../presentation/household_setup/household_setup_screen.dart';
import '../presentation/tariff_screen/tariff_screen.dart'; // Add this import

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String splash = '/splash-screen';
  static const String homeDashboard = '/home-dashboard';
  static const String recharge = '/recharge-screen';
  static const String transactionHistory = '/transaction-history-screen';
  static const String login = '/login-screen';
  static const String registration = '/registration-screen';
  static const String settings = '/settings-screen';
  static const String profile = '/profile-screen';
  static const String payment = '/payment-screen';
  static const String paymentSuccess = '/payment-success';
  static const String bills = '/bills-screen';
  static const String analytics = '/analytics-screen';
  static const String householdSetup = '/household-setup';
  static const String tariff = '/tariff-screen'; // Add this route

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    splash: (context) => const SplashScreen(),
    homeDashboard: (context) => const HomeDashboard(),
    recharge: (context) => const RechargeScreen(),
    transactionHistory: (context) => const TransactionHistoryScreen(),
    login: (context) => const LoginScreen(),
    registration: (context) => const RegistrationScreen(),
    settings: (context) => const SettingsScreen(),
    profile: (context) => const ProfileScreen(),
    bills: (context) => const BillsScreen(),
    analytics: (context) => const AnalyticsScreen(),
    householdSetup: (context) => const HouseholdSetupScreen(),
    tariff: (context) => const TariffScreen(), // Add this route
    payment: (context) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      return PaymentScreen(
        amount: args?['amount'] ?? '',
        units: args?['units'] ?? '',
        selectedPaymentMethod: args?['selectedPaymentMethod'] ?? '',
      );
    },
    paymentSuccess: (context) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      return PaymentSuccessScreen(
        amount: args?['amount'] ?? '',
        units: args?['units'] ?? '',
        token: args?['token'] ?? '',
      );
    },
  };
}