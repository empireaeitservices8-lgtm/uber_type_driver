import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/urls.dart';

class BankDetailsRepo {
  final WebAPIService _apiService;

  BankDetailsRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<List<Map<String, dynamic>>> getBankAccounts() async {
    final response = await _apiService.getRequest(
      urlDriverBankAccounts,
      requiresAuth: true,
    );
    return _unwrapList(response.data);
  }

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

  static List<Map<String, dynamic>> _unwrapList(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (raw is Map) {
      for (final key in ['results', 'bank_accounts', 'accounts', 'data']) {
        final value = raw[key];
        if (value is List) {
          return value
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
      if (raw.containsKey('account_number') ||
          raw.containsKey('account_holder_name')) {
        return [Map<String, dynamic>.from(raw)];
      }
    }
    return <Map<String, dynamic>>[];
  }
}
