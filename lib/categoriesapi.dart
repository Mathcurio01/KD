import 'dart:convert';
import 'package:http/http.dart' as http;

import'categoriesmodel.dart';

class CategoryService {

  Future<List<CategoryModel>> getCategories() async {

    final url = Uri.parse(
      'https://devatithi.intradeplus.com/api/KDS/GetItemCategory',
    );

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "tokenNo":"tokenno"
      }),
    );

    print("Status Code: ${response.statusCode}");
    print("Response: ${response.body}");

    if (response.statusCode == 200) {

      final decodedData = jsonDecode(response.body);

      if (decodedData['success'] == true) {

        List data = decodedData['data'];

        return data
            .map((item) => CategoryModel.fromJson(item))
            .toList();
      } else {
        throw Exception(decodedData['message']);
      }

    } else {
      throw Exception("Failed to load categories");
    }
  }
}