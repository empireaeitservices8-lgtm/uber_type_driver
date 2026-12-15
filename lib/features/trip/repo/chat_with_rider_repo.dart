import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/urls.dart';

class ChatWithRiderRepo {
  final WebAPIService _apiService;

  ChatWithRiderRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<List<Map<String, dynamic>>> loadMessages(int rideId) async {
    final response = await _apiService.getRequest(
      urlRideMessages(rideId),
      requiresAuth: true,
    );
    return _unwrapList(response.data);
  }

  Future<Map<String, dynamic>> sendMessage(
    int rideId, {
    required String message,
  }) async {
    final response = await _apiService.postRequest(
      urlRideMessages(rideId),
      requiresAuth: true,
      data: {
        'message': message,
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
      for (final key in ['results', 'messages', 'data']) {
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
