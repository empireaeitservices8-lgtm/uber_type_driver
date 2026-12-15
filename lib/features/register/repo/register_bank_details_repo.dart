import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/urls.dart';

class RegisterBankDetailsRepo {
  final WebAPIService _apiService;

  RegisterBankDetailsRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<String, dynamic>> saveBankAccount({
    required String accountHolderName,
    required String bankName,
    required String accountNumber,
    required String ifscCode,
    String upiId = '',
    bool isPrimary = true,
  }) async {
    final response = await _apiService.postRequest(
      urlDriverBankAccounts,
      requiresAuth: true,
      data: {
        'account_holder_name': accountHolderName,
        'bank_name': bankName,
        'account_number': accountNumber,
        'ifsc_code': ifscCode,
        'upi_id': upiId,
        'is_primary': isPrimary,
      },
    );
    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    return <String, dynamic>{};
  }
}
