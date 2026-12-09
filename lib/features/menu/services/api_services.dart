import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:my_ecommerces/features/menu/models/menu_item.dart';

class ApiServices {
  static const defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.123.123:8080/api/menu-items',
    // defaultValue: 'http://10.10.1.1:8080/api/menu-items',
  );

  ApiServices({http.Client? client, this.baseUrl = defaultBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Future<List<MenuItem>> fetchMenuItems() async {
    final response = await _client.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((json) => MenuItem.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    throw Exception(
      'Failed to load menu items (${response.statusCode}): ${response.body}',
    );
  }

  Future<MenuItem> createMenuItem(MenuItem item) async {
    final response = await _client.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return MenuItem.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    throw Exception(
      'Failed to create menu item (${response.statusCode}): ${response.body}',
    );
  }
}
