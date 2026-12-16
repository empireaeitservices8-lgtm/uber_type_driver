import 'package:uber_type_driver/helpers/url_helpers.dart';

String urlBase = UrlHelpers.baseURL;
String urlUserBase = UrlHelpers.userBaseURL;

// Auth
String urlSendOtp = '${urlBase}api/driver/auth/send-otp/';
String urlVerifyOtp = '${urlBase}api/driver/auth/verify-otp/';
String urlSocialLogin = '${urlUserBase}api/auth/social-login/';
String urlLogout = '${urlBase}api/driver/auth/logout/';

// Onboarding & Profile
String urlOnboardingPersonal = '${urlBase}api/driver/onboarding/personal/';
String urlDriverProfile = '${urlBase}api/driver/profile/';
String urlDriverDocuments = '${urlBase}api/driver/documents/';
String urlDriverBankAccounts = '${urlBase}api/driver/bank-accounts/';
String urlDriverVehicle = '${urlBase}api/driver/onboarding/vehicle/';

// Home & Status
String urlDriverHome = '${urlBase}api/driver/home/';
String urlDriverStatus = '${urlBase}api/driver/status/';

// Rides & Trip Flow
String urlCreateRideRequest = '${urlBase}api/driver/rides/create-request/';
String urlRideRequests = '${urlBase}api/driver/rides/requests/';
String urlAcceptRide(int rideId) => '${urlBase}api/driver/rides/$rideId/accept/';
String urlDeclineRide(int rideId) => '${urlBase}api/driver/rides/$rideId/decline/';
String urlArrivedRide(int rideId) => '${urlBase}api/driver/rides/$rideId/arrived/';
String urlStartRide(int rideId) => '${urlBase}api/driver/rides/$rideId/start/';
String urlCompleteRide(int rideId) => '${urlBase}api/driver/rides/$rideId/complete/';
String urlCancelRide(int rideId) => '${urlBase}api/driver/rides/$rideId/cancel/';
String urlRideMessages(int rideId) => '${urlBase}api/driver/rides/$rideId/messages/';

// Earnings, Wallet & Incentives
String urlDriverEarnings = '${urlBase}api/driver/earnings/';
String urlDriverWallet = '${urlBase}api/driver/wallet/';
String urlWalletCashOut = '${urlBase}api/driver/wallet/cash-out/';
String urlDriverIncentives = '${urlBase}api/driver/incentives/';

// Ratings & Inbox
String urlDriverRatings = '${urlBase}api/driver/ratings/';
String urlDriverInbox = '${urlBase}api/driver/inbox/';
String urlMarkInboxRead(String id) => '${urlBase}api/driver/inbox/$id/read/';

// Safety
String urlSafetyContacts = '${urlBase}api/driver/safety/contacts/';
String urlSafetySos = '${urlBase}api/driver/safety/sos/';

// Help & Support
String urlDriverHelp = '${urlBase}api/driver/help/';
String urlHelpTickets = '${urlBase}api/driver/help/tickets/';
String urlSupportChat = '${urlUserBase}api/help/chat/';

// Settings & Referral
String urlDriverSettings = '${urlBase}api/driver/settings/';
String urlDriverReferral = '${urlBase}api/driver/referral/';
