import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/urls.dart';

class ReferADriverRepo {
  final WebAPIService _apiService;

  ReferADriverRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<String, dynamic>> getReferralInfo() async {
    final response = await _apiService.getRequest(
      urlDriverReferral,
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
}
