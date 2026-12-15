import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/urls.dart';

class SafetyToolkitRepo {
  final WebAPIService _apiService;

  SafetyToolkitRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<List<Map<String, dynamic>>> getTrustedContacts() async {
    final response = await _apiService.getRequest(
      urlSafetyContacts,
      requiresAuth: true,
    );
    return _unwrapList(response.data);
  }

  Future<Map<String, dynamic>> addTrustedContact({
    required String name,
    required String relationship,
    required String phoneNumber,
  }) async {
    final response = await _apiService.postRequest(
      urlSafetyContacts,
      requiresAuth: true,
      data: {
        'name': name,
        'relationship': relationship,
        'phone_number': phoneNumber,
      },
    );
    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    return <String, dynamic>{};
  }

  Future<Map<String, dynamic>> triggerSos({
    String latitude = '9.974200',
    String longitude = '76.283600',
  }) async {
    final response = await _apiService.postRequest(
      urlSafetySos,
      requiresAuth: true,
      data: {
        'latitude': latitude,
        'longitude': longitude,
      },
    );
    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    return <String, dynamic>{};
  }

  static List<Map<String, dynamic>> _unwrapList(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (raw is Map) {
      for (final key in ['results', 'contacts', 'data']) {
        final value = raw[key];
        if (value is List) {
          return value
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
    }
    return <Map<String, dynamic>>[];
  }
}
