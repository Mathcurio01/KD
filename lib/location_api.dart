import 'dart:convert';

import 'package:http/http.dart' as http;

import 'KDSlocationmodel.dart';

class LocationService {
  Future<List<KdSlocation>> getLocations({required String baseUrl, required String tokenNo}) async {
    try {
      final url = Uri.parse('$baseUrl/api/KDS/GetKDSLocations');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'tokenNo': tokenNo,
        }),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List<dynamic> locations = decoded is Map && decoded['data'] is List
            ? decoded['data'] as List<dynamic>
            : decoded as List<dynamic>;

        return locations.map((location) {
          return KdSlocation(
            groupId: _readLocationId(location),
            title: location['title'].toString(),
            titleAlias: location['titleAlias'].toString(),
          );
        }).toList();
      } else {
        throw Exception('Failed to load locations');
      }
    } catch (e) {
      throw Exception('Error while loading locations: $e');
    }
  }

  int _readLocationId(Map<String, dynamic> location) {
    final value =
        location['groupId'] ??
        location['GroupId'] ??
        location['locationId'] ??
        location['LocationId'] ??
        location['LocationID'] ??
        location['locationid'];

    if (value == null) {
      return 0;
    }

    return int.tryParse(value.toString()) ?? 0;
  }
}