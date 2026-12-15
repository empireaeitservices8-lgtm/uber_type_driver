import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/urls.dart';

class HelpCenterRepo {
  final WebAPIService _apiService;

  HelpCenterRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<String, dynamic>> getHelpTopics() async {
    final response = await _apiService.getRequest(
      urlDriverHelp,
      requiresAuth: true,
    );
    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    return <String, dynamic>{};
  }

  Future<Map<String, dynamic>> createSupportTicket({
    int? rideId,
    required String subject,
    required String message,
  }) async {
    final response = await _apiService.postRequest(
      urlHelpTickets,
      requiresAuth: true,
      data: {
        if (rideId != null) 'ride_id': rideId,
        'subject': subject,
        'message': message,
      },
    );
    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    return <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> getSupportChatHistory() async {
    final response = await _apiService.getRequest(
      urlSupportChat,
      requiresAuth: true,
    );
    return _unwrapList(response.data);
  }

  Future<Map<String, dynamic>> sendSupportMessage({
    required String message,
  }) async {
    final response = await _apiService.postRequest(
      urlSupportChat,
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
      for (final key in ['results', 'messages', 'chats', 'history', 'data']) {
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
