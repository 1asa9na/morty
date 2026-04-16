import 'package:dio/dio.dart';

class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> fetchCharacters() async {
    final response = await _dio.get<Map<String, dynamic>>('/character');
    final results = response.data?['results'] as List<dynamic>? ?? const [];

    return results
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> fetchCharacter(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('/character/$id');
    final data = response.data;

    if (data == null) {
      throw const FormatException('Character payload is empty.');
    }

    return Map<String, dynamic>.from(data);
  }
}
