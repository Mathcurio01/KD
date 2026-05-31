import 'dart:convert';
import 'package:http/http.dart' as http;

import 'reportdatamodel.dart';

class ReportApi {
  Future<List<Report>> getReports(
    String baseUrl,
    String tokenNo,
    String groupId,
    String fromDate,
    String toDate,
    String? categoryId,
  ) async {
    final url = Uri.parse('$baseUrl/api/KDS/GetKotBotInfo');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': tokenNo,
      },
      body: jsonEncode({
        'GroupId': groupId,
        'FromDate': fromDate,
        'ToDate': toDate,
        'CategoryId': categoryId,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load reports');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is List) {
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Report.fromJson)
          .toList();
    }

    if (decoded is Map<String, dynamic>) {
      final items = decoded['data'] ?? decoded['Data'] ?? decoded['result'] ?? decoded['Result'];
      if (items is List) {
        return items
            .whereType<Map<String, dynamic>>()
            .map(Report.fromJson)
            .toList();
      }

      if (decoded.isNotEmpty) {
        return [Report.fromJson(decoded)];
      }
    }

    return <Report>[];
  }
}