import 'package:uber_type_driver/helpers/sp_helper.dart';
import 'package:uber_type_driver/utils/sp_keys.dart' as sp_keys;

class SplashRepo {
  Future<bool> hasActiveSession() async {
    final token = await SpHelper.getString(sp_keys.keyToken);
    if (token == null || token.trim().isEmpty) return false;

    final isNewDriver = await SpHelper.getBoolean(sp_keys.keyIsNewDriver);
    return isNewDriver == false;
  }
}
