import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/urls.dart';

class CancelTripRepo {
  final WebAPIService _apiService;

  CancelTripRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<String, dynamic>> cancelRide(
    int rideId, {
    required String reason,
  }) async {
    final response = await _apiService.postRequest(
      urlCancelRide(rideId),
      requiresAuth: true,
      data: {
        'reason': reason,
      },
    );
    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    return <String, dynamic>{};
  }
}
