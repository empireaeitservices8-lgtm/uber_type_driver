import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/account/view/account.dart';
import 'package:uber_type_driver/features/account/view/bank_details.dart';
import 'package:uber_type_driver/features/account/view/documents_status.dart';
import 'package:uber_type_driver/features/account/view/edit_profile.dart';
import 'package:uber_type_driver/features/account/view/help_center.dart';
import 'package:uber_type_driver/features/account/view/profile_vehicle_details.dart';
import 'package:uber_type_driver/features/account/view/ratings.dart';
import 'package:uber_type_driver/features/account/view/refer_a_driver.dart';
import 'package:uber_type_driver/features/account/view/safety_toolkit.dart';
import 'package:uber_type_driver/features/account/view/settings.dart';
import 'package:uber_type_driver/features/dashboard/view/dashboard.dart';
import 'package:uber_type_driver/features/earnings/view/earnings.dart';
import 'package:uber_type_driver/features/earnings/view/incentives.dart';
import 'package:uber_type_driver/features/earnings/view/trip_history.dart';
import 'package:uber_type_driver/features/earnings/view/wallet_payouts.dart';
import 'package:uber_type_driver/features/home/view/home.dart';
import 'package:uber_type_driver/features/inbox/view/inbox.dart';
import 'package:uber_type_driver/features/onboarding/view/onboarding.dart';
import 'package:uber_type_driver/features/otp_verify/view/otp_verify.dart';
import 'package:uber_type_driver/features/phone_number/view/phone_number.dart';
import 'package:uber_type_driver/features/register/view/approving_screen.dart';
import 'package:uber_type_driver/features/register/view/personal_details.dart';
import 'package:uber_type_driver/features/register/view/register_bank_details.dart';
import 'package:uber_type_driver/features/register/view/upload_documents.dart';
import 'package:uber_type_driver/features/register/view/vehicle_details.dart';
import 'package:uber_type_driver/features/splashscreen/view/splashscreen.dart';
import 'package:uber_type_driver/features/trip/view/cancel_trip.dart';
import 'package:uber_type_driver/features/trip/view/chat_with_rider.dart';
import 'package:uber_type_driver/features/trip/view/collect_payment.dart';
import 'package:uber_type_driver/features/trip/view/rate_rider.dart';
import 'package:uber_type_driver/features/trip/view/trip.dart';
import 'package:uber_type_driver/utils/connection_failed_screen.dart';

Map<String, Widget Function(BuildContext context)> appRoutes() => {
      SplashScreen.routeName: (context) => const SplashScreen(),
      OnboardingScreen.routeName: (context) => const OnboardingScreen(),
      PhoneNumberScreen.routeName: (context) => const PhoneNumberScreen(),
      PersonalDetailsScreen.routeName: (context) =>
          const PersonalDetailsScreen(),
      UploadDocumentsScreen.routeName: (context) =>
          const UploadDocumentsScreen(),
      VehicleDetailsScreen.routeName: (context) => const VehicleDetailsScreen(),
      RegisterBankDetailsScreen.routeName: (context) =>
          const RegisterBankDetailsScreen(),
      ApprovingScreen.routeName: (context) => const ApprovingScreen(),
      DashboardScreen.routeName: (context) => const DashboardScreen(),
      HomeScreen.routeName: (context) => const HomeScreen(),
      EarningsScreen.routeName: (context) => const EarningsScreen(),
      TripHistoryScreen.routeName: (context) => const TripHistoryScreen(),
      WalletPayoutsScreen.routeName: (context) => const WalletPayoutsScreen(),
      IncentivesScreen.routeName: (context) => const IncentivesScreen(),
      InboxScreen.routeName: (context) => const InboxScreen(),
      AccountScreen.routeName: (context) => const AccountScreen(),
      RatingsScreen.routeName: (context) => const RatingsScreen(),
      DocumentsStatusScreen.routeName: (context) =>
          const DocumentsStatusScreen(),
      EditProfileScreen.routeName: (context) => const EditProfileScreen(),
      ProfileVehicleDetailsScreen.routeName: (context) =>
          const ProfileVehicleDetailsScreen(),
      BankDetailsScreen.routeName: (context) => const BankDetailsScreen(),
      SafetyToolkitScreen.routeName: (context) => const SafetyToolkitScreen(),
      HelpCenterScreen.routeName: (context) => const HelpCenterScreen(),
      SettingsScreen.routeName: (context) => const SettingsScreen(),
      ReferADriverScreen.routeName: (context) => const ReferADriverScreen(),
      TripScreen.routeName: (context) => const TripScreen(),
      CollectPaymentScreen.routeName: (context) => const CollectPaymentScreen(),
      RateRiderScreen.routeName: (context) => const RateRiderScreen(),
      ChatWithRiderScreen.routeName: (context) => const ChatWithRiderScreen(),
      CancelTripScreen.routeName: (context) => const CancelTripScreen(),
    };

Widget? _getScreen(RouteSettings settings) {
  switch (settings.name) {
    case OtpVerifyScreen.routeName:
      final params = settings.arguments is OtpVerifyParams
          ? settings.arguments as OtpVerifyParams
          : const OtpVerifyParams();
      return OtpVerifyScreen(params: params);
    case ConnectionFailedScreen.routeName:
      ConnectionFailedScreenParams params =
          settings.arguments as ConnectionFailedScreenParams;
      return ConnectionFailedScreen(
        param: params,
      );

    default:
      return null;
  }
}

RouteFactory onAppGenerateRoute() => (settings) {
      Widget? screen = _getScreen(settings);
      if (screen != null) {
        return PageRouteBuilder(
          settings: settings,
          pageBuilder: (_, __, ___) => screen,
          transitionsBuilder: (_, a, __, c) {
            return FadeTransition(opacity: a, child: c);
          },
        );
      }
      return null;
    };
