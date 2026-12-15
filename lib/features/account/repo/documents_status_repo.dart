import 'package:dio/dio.dart';
import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/urls.dart';

class DocumentsStatusRepo {
  final WebAPIService _apiService;

  DocumentsStatusRepo({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<List<Map<String, dynamic>>> getDocuments() async {
    final response = await _apiService.getRequest(
      urlDriverDocuments,
      requiresAuth: true,
    );
    return _unwrapList(response.data);
  }

  Future<Map<String, dynamic>> uploadDocument({
    required String docType,
    required String validTill,
    String? filePath,
    String? fileName,
  }) async {
    final dynamic payload;
    if (filePath != null && filePath.isNotEmpty) {
      payload = FormData.fromMap({
        'doc_type': docType,
        'valid_till': validTill,
        'document_file': await MultipartFile.fromFile(
          filePath,
          filename: fileName,
        ),
      });
    } else {
      payload = {
        'doc_type': docType,
        'valid_till': validTill,
      };
    }

    final response = await _apiService.postRequest(
      urlDriverDocuments,
      requiresAuth: true,
      data: payload,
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
      for (final key in ['results', 'documents', 'data']) {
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
