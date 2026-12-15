import 'package:uber_type_driver/helpers/sp_helper.dart';
import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/sp_keys.dart' as sp_keys;
import 'package:uber_type_driver/utils/urls.dart';

class PhoneNumberRepo {
  final WebAPIService _apiService;

  PhoneNumberRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<String, dynamic>> sendOtp({
    required String phoneNumber,
  }) async {
    final response = await _apiService.postRequest(
      urlSendOtp,
      requiresAuth: false,
      data: {
        'phone_number': phoneNumber,
      },
    );
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> socialLogin({
    required String provider,
    required String email,
    required String firstName,
    required String lastName,
    String fcmToken = '',
  }) async {
    final response = await _apiService.postRequest(
      urlSocialLogin,
      requiresAuth: false,
      data: {
        'provider': provider,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'fcm_token': fcmToken,
      },
    );
    final data = _asMap(response.data);
    await _persistAuthData(
      data,
      fallbackName: '$firstName $lastName'.trim(),
      fallbackEmail: email,
    );
    return data;
  }

  Future<void> _persistAuthData(
    Map<String, dynamic> data, {
    String? fallbackName,
    String? fallbackEmail,
  }) async {
    final nestedData = data['data'] is Map
        ? Map<String, dynamic>.from(data['data'] as Map)
        : <String, dynamic>{};

    final token = _firstNonEmpty([
      data['token'],
      data['key'],
      data['access_token'],
      nestedData['token'],
      nestedData['key'],
    ]);
    if (token != null) {
      await SpHelper.saveString(sp_keys.keyToken, token);
    }

    final userMap = data['driver'] is Map
        ? Map<String, dynamic>.from(data['driver'] as Map)
        : data['user'] is Map
            ? Map<String, dynamic>.from(data['user'] as Map)
            : nestedData['driver'] is Map
                ? Map<String, dynamic>.from(nestedData['driver'] as Map)
                : nestedData['user'] is Map
                    ? Map<String, dynamic>.from(nestedData['user'] as Map)
                    : data;

    final name = _firstNonEmpty([
      userMap['full_name'],
      userMap['name'],
      fallbackName,
    ]);
    if (name != null) {
      await SpHelper.saveString(sp_keys.keyUserName, name);
    }

    final email = _firstNonEmpty([
      userMap['email'],
      fallbackEmail,
    ]);
    if (email != null) {
      await SpHelper.saveString(sp_keys.keyEmail, email);
    }

    final id = _firstNonEmpty([userMap['id']]);
    if (id != null) {
      await SpHelper.saveString(sp_keys.keyUserId, id);
    }

    final nextStep = data['next_step']?.toString().trim().toLowerCase();
    final bool isNewDriver;
    if (nextStep == 'register' || nextStep == 'onboarding') {
      isNewDriver = true;
    } else if (nextStep == 'dashboard' || nextStep == 'home') {
      isNewDriver = false;
    } else if (data['onboarding_completed'] is bool) {
      isNewDriver = !(data['onboarding_completed'] as bool);
    } else if (data['is_profile_complete'] is bool) {
      isNewDriver = !(data['is_profile_complete'] as bool);
    } else if (data['is_new_driver'] is bool) {
      isNewDriver = data['is_new_driver'] as bool;
    } else if (data['is_new_user'] is bool) {
      isNewDriver = data['is_new_user'] as bool;
    } else {
      isNewDriver = true;
    }
    await SpHelper.saveBoolean(sp_keys.keyIsNewDriver, isNewDriver);
  }

  static Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {'data': raw};
  }

  static String? _firstNonEmpty(List<dynamic> candidates) {
    for (final item in candidates) {
      if (item != null && item.toString().trim().isNotEmpty) {
        return item.toString().trim();
      }
    }
    return null;
  }
}
