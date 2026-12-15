import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/urls.dart';

class HomeRepo {
  final WebAPIService _apiService;

  HomeRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<String, dynamic>> getHome() async {
    final response = await _apiService.getRequest(
      urlDriverHome,
      requiresAuth: true,
    );
    return _unwrapMap(response.data);
  }

  Future<Map<String, dynamic>> updateDriverStatus({
    required bool isOnline,
    String latitude = '11.258800',
    String longitude = '75.780400',
  }) async {
    final response = await _apiService.postRequest(
      urlDriverStatus,
      requiresAuth: true,
      data: {
        'is_online': isOnline,
        'latitude': latitude,
        'longitude': longitude,
      },
    );
    return _unwrapMap(response.data);
  }

  Future<Map<String, dynamic>> createRideRequest() async {
    final response = await _apiService.postRequest(
      urlCreateRideRequest,
      requiresAuth: true,
    );
    return _unwrapMap(response.data);
  }

  Future<List<Map<String, dynamic>>> getRideRequests() async {
    final response = await _apiService.getRequest(
      urlRideRequests,
      requiresAuth: true,
    );
    return _unwrapList(response.data);
  }

  static Map<String, dynamic> _unwrapMap(dynamic raw) {
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      if (map['data'] is Map) {
        return Map<String, dynamic>.from(map['data'] as Map);
      }
      return map;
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
      for (final key in ['results', 'requests', 'rides', 'data']) {
        final value = raw[key];
        if (value is List) {
          return value
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
      if (raw.containsKey('id') || raw.containsKey('ride_id')) {
        return [Map<String, dynamic>.from(raw)];
      }
    }
    return <Map<String, dynamic>>[];
  }
}
