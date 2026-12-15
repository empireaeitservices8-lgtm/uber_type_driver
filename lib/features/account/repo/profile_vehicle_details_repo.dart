import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/urls.dart';

class ProfileVehicleDetailsRepo {
  final WebAPIService _apiService;

  ProfileVehicleDetailsRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<String, dynamic>> getVehicleDetails() async {
    final response = await _apiService.getRequest(
      urlDriverVehicle,
      requiresAuth: true,
    );
    if (response.data is Map) {
      final map = Map<String, dynamic>.from(response.data as Map);
      if (map['data'] is Map) {
        return Map<String, dynamic>.from(map['data'] as Map);
      }
      if (map['vehicle'] is Map) {
        return Map<String, dynamic>.from(map['vehicle'] as Map);
      }
      return map;
    }
    return <String, dynamic>{};
  }

  Future<Map<String, dynamic>> saveVehicleDetails({
    required String vehicleType,
    required String vehicleModel,
    required int vehicleYear,
    required String vehicleColor,
    required String plateNumber,
    required String seats,
  }) async {
    final response = await _apiService.postRequest(
      urlDriverVehicle,
      requiresAuth: true,
      data: {
        'vehicle_type': vehicleType,
        'vehicle_model': vehicleModel,
        'vehicle_year': vehicleYear,
        'vehicle_color': vehicleColor,
        'plate_number': plateNumber,
        'seats': seats,
      },
    );
    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    return <String, dynamic>{};
  }
}
