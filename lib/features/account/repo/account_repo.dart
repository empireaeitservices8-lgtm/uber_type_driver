import 'package:uber_type_driver/helpers/sp_helper.dart';
import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/sp_keys.dart' as sp_keys;
import 'package:uber_type_driver/utils/urls.dart';

class AccountRepo {
  final WebAPIService _apiService;

  AccountRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _apiService.getRequest(
      urlDriverProfile,
      requiresAuth: true,
    );
    final data = _unwrapMap(response.data);
    final name = data['full_name']?.toString().trim();
    if (name != null && name.isNotEmpty) {
      await SpHelper.saveString(sp_keys.keyUserName, name);
    }
    return data;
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
