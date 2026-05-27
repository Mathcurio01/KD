import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kidapp/reportresponse.dart';
import 'package:kidapp/reportdatamodel.dart';



class ItemService {
  Future<List<ReportDataModel>> fetchItems({
    required String baseUrl,
    required String token,
    int? location,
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

      final body = {
        'TokenNo': token,
        'Location': location ?? 0,
        'Data': {
          'DateFrom': dateFrom ?? fmt(oneMonthAgo),
          'DateTo': dateTo ?? fmt(today),
          'CategoryId': categoryId ?? '-1',
          'isCancel': (isCancel ?? false) ? 1 : 0,
          'isSummary': (isSummary ?? false) ? 1 : 0,
        }
      };

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final reportResponse = ReportResponse.fromJson(jsonData);
        if (reportResponse.success) {
          return reportResponse.data;
        } else {
          throw Exception(reportResponse.message);
        }
      } else {
        throw Exception('Server Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching items: $e');
    }
  }
}