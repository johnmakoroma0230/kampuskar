import 'package:flutter/material.dart';

import '../models/models.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/booking/book_ride_screen.dart';
import '../screens/booking/confirm_ride_screen.dart';
import '../screens/booking/rate_trip_screen.dart';
import '../screens/booking/trip_tracking_screen.dart';
import '../screens/driver/driver_dashboard_screen.dart';
import '../screens/driver/driver_registration_screen.dart';
import '../screens/home/main_shell.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/onboarding/splash_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/support/report_problem_screen.dart';
import '../screens/trips/trip_details_screen.dart';

/// All named routes in one place.
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const shell = '/home';
  static const bookRide = '/book-ride';
  static const confirmRide = '/confirm-ride';
  static const tripTracking = '/trip-tracking';
  static const rateTrip = '/rate-trip';
  static const tripDetails = '/trip-details';
  static const reportProblem = '/report-problem';
  static const editProfile = '/edit-profile';
  static const driverRegistration = '/driver-registration';
  static const driverDashboard = '/driver-dashboard';
  static const adminDashboard = '/admin-dashboard';
}

/// Builds screens for named routes and passes typed arguments between them.
class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;

    Widget page;
    switch (settings.name) {
      case AppRoutes.splash:
        page = const SplashScreen();
      case AppRoutes.onboarding:
        page = const OnboardingScreen();
      case AppRoutes.login:
        page = const LoginScreen();
      case AppRoutes.register:
        page = const RegisterScreen();
      case AppRoutes.forgotPassword:
        page = ForgotPasswordScreen(initialPhone: args is String ? args : null);
      case AppRoutes.shell:
        page = MainShell(initialTab: args is int ? args : 0);
      case AppRoutes.bookRide:
        page = BookRideScreen(prefill: args is BookingPrefill ? args : null);
      case AppRoutes.confirmRide:
        if (args is! BookingRequest) return _error(settings);
        page = ConfirmRideScreen(request: args);
      case AppRoutes.tripTracking:
        if (args is! String) return _error(settings);
        page = TripTrackingScreen(tripId: args);
      case AppRoutes.rateTrip:
        if (args is! String) return _error(settings);
        page = RateTripScreen(tripId: args);
      case AppRoutes.tripDetails:
        if (args is! String) return _error(settings);
        page = TripDetailsScreen(tripId: args);
      case AppRoutes.reportProblem:
        page = ReportProblemScreen(tripId: args is String ? args : null);
      case AppRoutes.editProfile:
        page = const EditProfileScreen();
      case AppRoutes.driverRegistration:
        page = const DriverRegistrationScreen();
      case AppRoutes.driverDashboard:
        page = const DriverDashboardScreen();
      case AppRoutes.adminDashboard:
        page = const AdminDashboardScreen();
      default:
        return _error(settings);
    }
    return MaterialPageRoute<dynamic>(settings: settings, builder: (_) => page);
  }

  static Route<dynamic> _error(RouteSettings settings) {
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Page not found')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Could not open "${settings.name}". Missing or invalid route data.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
