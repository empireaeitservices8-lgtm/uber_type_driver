import 'package:uber_type_driver/helpers/sp_helper.dart';
import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/sp_keys.dart' as sp_keys;
import 'package:uber_type_driver/utils/urls.dart';

class EditProfileRepo {
  final WebAPIService _apiService;

  EditProfileRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _apiService.getRequest(
      urlDriverProfile,
      requiresAuth: true,
    );
    final data = _unwrapMap(response.data);
    await _cacheProfile(data);
    return data;
  }

  Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String email,
    required String city,
  }) async {
    final response = await _apiService.patchRequest(
      urlDriverProfile,
      requiresAuth: true,
      data: {
        'full_name': fullName,
        'email': email,
        'city': city,
      },
    );
    final data = _unwrapMap(response.data);
    await _cacheProfile({
      ...data,
      'full_name': data['full_name'] ?? fullName,
      'email': data['email'] ?? email,
    });
    return data;
  }

  Future<void> _cacheProfile(Map<String, dynamic> data) async {
    final name = data['full_name']?.toString().trim();
    if (name != null && name.isNotEmpty) {
      await SpHelper.saveString(sp_keys.keyUserName, name);
    }
    final phone = data['phone_number']?.toString().trim();
    if (phone != null && phone.isNotEmpty) {
      await SpHelper.saveString(sp_keys.keyUseMobile, phone);
    }
    final email = data['email']?.toString().trim();
    if (email != null && email.isNotEmpty) {
      await SpHelper.saveString(sp_keys.keyEmail, email);
    }
  }

  static Map<String, dynamic> _unwrapMap(dynamic raw) {
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      if (map['data'] is Map) {
        return Map<String, dynamic>.from(map['data'] as Map);
      }
      if (map['driver'] is Map) {
        return Map<String, dynamic>.from(map['driver'] as Map);
      }
      if (map['profile'] is Map) {
        return Map<String, dynamic>.from(map['profile'] as Map);
      }
      return map;
    }
    return <String, dynamic>{};
  }
}
