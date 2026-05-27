import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
// import 'package:flutter/material.dart';
import 'datamodel.dart';

class Apiservice {
  Future<Datamodel> login({
    required String username,
    required String password,
    required String appCode,
    required String deviceCode,
    required String tokenNo,
    required String baseUrl,
  }) async {
    final normalizedBaseUrl = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    var url = Uri.parse('$normalizedBaseUrl/pos/ValidateUser');
    
    var response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "tokenNo": tokenNo,
        // "tokenNo": "ORDER",
        "username": username,
        "password": password,
        "appCode": appCode,
        "deviceCode": deviceCode,
        "MachineName": "",
        "city": "",
        "area": "",
        "IpAddress": "",
      }),
    );
    // log(response.body);

    if (response.statusCode == 200) {
      log(response.body);
      // log('Response body: ${response.body}');
      var jsonResponse = jsonDecode(response.body)["data"];

      return Datamodel(
        tokenNo: jsonResponse['tokenNo'].toString(),
        jwtToken: jsonResponse['jwtToken'].toString(),
        isPrintServer: jsonResponse['isPrintServer'].toString(),
        remainingDays: jsonResponse['remainingDays'].toString(),
      );
    } else {
      throw Exception('Failed to load data');
    }
  }
}
