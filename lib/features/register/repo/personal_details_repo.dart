import 'package:uber_type_driver/helpers/sp_helper.dart';
import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/sp_keys.dart' as sp_keys;
import 'package:uber_type_driver/utils/urls.dart';

class PersonalDetailsRepo {
  final WebAPIService _apiService;

  PersonalDetailsRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<String, dynamic>> completePersonalProfile({
    required String fullName,
    required String email,
    required String city,
    String referralCodeUsed = '',
    String fcmToken = '',
  }) async {
    final response = await _apiService.postRequest(
      urlOnboardingPersonal,
      requiresAuth: true,
      data: {
        'full_name': fullName,
        'email': email,
        'city': city,
        if (referralCodeUsed.isNotEmpty) 'referral_code_used': referralCodeUsed,
        'fcm_token': fcmToken,
      },
    );
    await SpHelper.saveString(sp_keys.keyUserName, fullName);
    await SpHelper.saveString(sp_keys.keyEmail, email);

    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    return <String, dynamic>{};
  }
}
