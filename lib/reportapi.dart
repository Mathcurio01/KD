import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kidapp/reportdatamodel.dart';

class ReportService {
  Future<List<Report>> getReports({
    required String baseUrl,
    required String tokenNo,
    int? locationId, // pass location id (groupId)
    String? dateFrom,
    String? dateTo,
    String? categoryId,
    bool? isCancel,
    bool? isSummary,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/api/KDS/GetKotBotInfo');

      final today = DateTime.now();
      String fmt(DateTime d) => d.toIso8601String().split('T').first;
      final oneMonthAgo = DateTime(today.year, today.month - 1, today.day);

      // Build request body matching the API examples (TokenNo, Location, Data)
      final body = {
        'TokenNo': tokenNo,
        'Location': locationId ?? 0,
        'Data': {
          'DateFrom': dateFrom ?? fmt(oneMonthAgo),
          'DateTo': dateTo ?? fmt(today),
          'CategoryId': categoryId ?? '-1',
          'isCancel': (isCancel ?? false) ? 1 : 0,
          'isSummary': (isSummary ?? false) ? 1 : 0,
        }
      };

      print('ReportService request body: ${jsonEncode(body)}');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode(body),
      );

      print('ReportService status: ${response.statusCode}');
      print('ReportService response: ${response.body}');

      final decoded = response.body.isNotEmpty ? jsonDecode(response.body) : null;
      if (response.statusCode != 200) {
        final message = _extractMessage(decoded) ?? 'Report API request failed: ${response.statusCode}';
        throw Exception(message);
      }

      final List<dynamic> items = _extractListFromResponse(decoded);
      if (items.isEmpty) {
        throw Exception('Report API returned no rows for the selected filters.');
      }
      return items.map((e) => Report.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (e) {
      print('ReportService error: $e');
      rethrow;
    }
  }

  static List<dynamic> _extractListFromResponse(dynamic decoded) {
    if (decoded == null) return <dynamic>[];
    if (decoded is List) return decoded;
    if (decoded is Map) {
      // common field names
      if (decoded['data'] is List) return decoded['data'] as List<dynamic>;
      if (decoded['Data'] is List) return decoded['Data'] as List<dynamic>;
      if (decoded['result'] is List) return decoded['result'] as List<dynamic>;
      // try any value that's a list
      for (final value in decoded.values) {
        if (value is List) return value;
      }
    }
    return <dynamic>[];
  }

  static String? _extractMessage(dynamic decoded) {
    if (decoded is Map) {
      final message = decoded['message'] ?? decoded['Message'];
      if (message != null) return message.toString();

      // handle validation errors like { "errors": { "Data": ["..."] } }
      final errors = decoded['errors'] ?? decoded['Errors'];
      if (errors is Map) {
        for (final v in errors.values) {
          if (v is List && v.isNotEmpty) return v.first.toString();
          if (v is String && v.isNotEmpty) return v;
        }
      } else if (errors is List && errors.isNotEmpty) {
        return errors.first.toString();
      } else if (errors is String) {
        return errors;
      }
    }
    return null;
  }
}