import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/batch_passport.dart';

class BatchNotFoundException implements Exception {
  final String code;
  BatchNotFoundException(this.code);
}

class BatchPassportService {
  static const String _baseUrl =
      'https://raipurroots.savirm.com/api/batch.php';

  Future<BatchPassport> fetchBatch(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    final uri = Uri.parse('$_baseUrl?code=${Uri.encodeQueryComponent(code)}');

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return BatchPassport.fromJson(data);
    }
    if (response.statusCode == 404) {
      throw BatchNotFoundException(code);
    }
    throw Exception('Server error (${response.statusCode})');
  }
}
