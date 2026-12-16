import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/urls.dart';

class TripRepo {
  final WebAPIService _apiService;

  TripRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<List<Map<String, dynamic>>> getRideRequests() async {
    final response = await _apiService.getRequest(
      urlRideRequests,
      requiresAuth: true,
    );
    final raw = response.data;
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

  Future<Map<String, dynamic>> acceptRide(int rideId) async {
    final response = await _apiService.postRequest(
      urlAcceptRide(rideId),
      requiresAuth: true,
    );
    return _unwrapRideMap(response.data);
  }

  Future<Map<String, dynamic>> declineRide(int rideId) async {
    final response = await _apiService.postRequest(
      urlDeclineRide(rideId),
      requiresAuth: true,
    );
    return _unwrapRideMap(response.data);
  }

  static Map<String, dynamic> _unwrapRideMap(dynamic raw) {
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      if (map['data'] is Map) {
        return Map<String, dynamic>.from(map['data'] as Map);
      }
      if (map['ride'] is Map) {
        return Map<String, dynamic>.from(map['ride'] as Map);
      }
      return map;
    }
    return <String, dynamic>{};
  }

  Future<Map<String, dynamic>> markArrived(int rideId) async {
    final response = await _apiService.postRequest(
      urlArrivedRide(rideId),
      requiresAuth: true,
    );
    return _unwrapRideMap(response.data);
  }

  Future<Map<String, dynamic>> startRide(
    int rideId, {
    required String ridePin,
  }) async {
    final response = await _apiService.postRequest(
      urlStartRide(rideId),
      requiresAuth: true,
      data: {
        'ride_pin': ridePin,
      },
    );
    return _unwrapRideMap(response.data);
  }

  Future<Map<String, dynamic>> completeRide(int rideId) async {
    final response = await _apiService.postRequest(
      urlCompleteRide(rideId),
      requiresAuth: true,
    );
    return _unwrapRideMap(response.data);
  }
}
