import 'package:uber_type_driver/helpers/sp_helper.dart';
import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/sp_keys.dart' as sp_keys;
import 'package:uber_type_driver/utils/urls.dart';

class SettingsRepo {
  final WebAPIService _apiService;

  SettingsRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<String, dynamic>> getSettings() async {
    final response = await _apiService.getRequest(
      urlDriverSettings,
      requiresAuth: true,
    );
    if (response.data is Map) {
      final map = Map<String, dynamic>.from(response.data as Map);
      if (map['data'] is Map) {
        return Map<String, dynamic>.from(map['data'] as Map);
      }
      return map;
    }
    return <String, dynamic>{};
  }

  Future<Map<String, dynamic>> updateSettings({
    required bool rideRequestSound,
    required bool nightMode,
    required bool autoNavigation,
    required String language,
  }) async {
    final response = await _apiService.patchRequest(
      urlDriverSettings,
      requiresAuth: true,
      data: {
        'ride_request_sound': rideRequestSound,
        'night_mode': nightMode,
        'auto_navigation': autoNavigation,
        'language': language,
      },
    );
    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    return <String, dynamic>{};
  }

  Future<void> logout() async {
    try {
      await _apiService.postRequest(
        urlLogout,
        requiresAuth: true,
      );
    } finally {
      final sp = await SpHelper.getSP();
      await sp.remove(sp_keys.keyToken);
      await sp.remove(sp_keys.keyUserName);
      await sp.remove(sp_keys.keyUseMobile);
      await sp.remove(sp_keys.keyEmail);
      await sp.remove(sp_keys.keyUserId);
      await sp.remove(sp_keys.keyIsNewDriver);
    }
  }
}
