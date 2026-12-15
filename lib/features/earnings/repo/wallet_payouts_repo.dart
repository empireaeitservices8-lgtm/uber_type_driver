import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/urls.dart';

class WalletPayoutsRepo {
  final WebAPIService _apiService;

  WalletPayoutsRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<String, dynamic>> getDriverWallet() async {
    final response = await _apiService.getRequest(
      urlDriverWallet,
      requiresAuth: true,
    );
    if (response.data is Map) {
      final map = Map<String, dynamic>.from(response.data as Map);
      if (map['data'] is Map) {
        return Map<String, dynamic>.from(map['data'] as Map);
      }
      if (map['wallet'] is Map) {
        return Map<String, dynamic>.from(map['wallet'] as Map);
      }
      return map;
    }
    return <String, dynamic>{};
  }

  Future<Map<String, dynamic>> requestCashOut({
    required String amount,
  }) async {
    final response = await _apiService.postRequest(
      urlWalletCashOut,
      requiresAuth: true,
      data: {
        'amount': amount,
      },
    );
    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    return <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> getBankAccounts() async {
    final response = await _apiService.getRequest(
      urlDriverBankAccounts,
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
