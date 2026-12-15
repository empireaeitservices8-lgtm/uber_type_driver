import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/urls.dart';

class EarningsRepo {
  final WebAPIService _apiService;

  EarningsRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<String, dynamic>> getEarnings({
    required String period,
  }) async {
    final response = await _apiService.getRequest(
      urlDriverEarnings,
      requiresAuth: true,
      queryParameters: {'period': period},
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
}
