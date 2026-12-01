import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.message, [this.statusCode]);

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiService {
  ApiService({String? baseUrl})
      : baseUrl = (baseUrl ?? const String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'https://backend-xi-seven-53.vercel.app',
        ))
            .replaceAll(RegExp(r'/+$'), '');

  final String baseUrl;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<Map<String, dynamic>> health() async {
    final response = await http.get(_uri('/api/health'));
    return _decodeMap(response);
  }

  Future<List<dynamic>> getMenu() async =>
      _decodeList(await http.get(_uri('/api/menu')));

  Future<Map<String, dynamic>> createMenu({
    required String name,
    required int price,
    required String category,
    String? imageUrl,
  }) async {
    final response = await http.post(
      _uri('/api/menu'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'price': price,
        'category': category,
        'imageUrl': imageUrl,
      }),
    );
    return _decodeMap(response);
  }

  Future<Map<String, dynamic>> updateMenu({
    required String id,
    required String name,
    required int price,
    required String category,
    String? imageUrl,
  }) async {
    final response = await http.put(
      _uri('/api/menu/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'price': price,
        'category': category,
        'imageUrl': imageUrl,
      }),
    );
    return _decodeMap(response);
  }

  Future<void> deleteMenu(String id) async {
    await _requireSuccess(
      await http.delete(_uri('/api/menu/$id')),
    );
  }

  Future<List<dynamic>> getOrders() async =>
      _decodeList(await http.get(_uri('/api/orders')));

  Future<Map<String, dynamic>> createOrder({
    required String id,
    required DateTime createdAt,
    required String paymentMethod,
    required List<Map<String, dynamic>> items,
  }) async {
    final response = await http.post(
      _uri('/api/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'paymentMethod': paymentMethod,
        'items': items,
      }),
    );
    return _decodeMap(response);
  }

  Future<void> deleteOrder(String id) async {
    await _requireSuccess(await http.delete(_uri('/api/orders/$id')));
  }

  Future<List<dynamic>> getExpenses() async =>
      _decodeList(await http.get(_uri('/api/expenses')));

  Future<Map<String, dynamic>> createExpense({
    required String id,
    required String description,
    required String category,
    required int amount,
    required DateTime spentAt,
  }) async {
    final response = await http.post(
      _uri('/api/expenses'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': id,
        'description': description,
        'category': category,
        'amount': amount,
        'spentAt': spentAt.toIso8601String(),
      }),
    );
    return _decodeMap(response);
  }

  Future<Map<String, dynamic>> updateExpense({
    required String id,
    required String description,
    required String category,
    required int amount,
    required DateTime spentAt,
  }) async {
    final response = await http.put(
      _uri('/api/expenses/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'description': description,
        'category': category,
        'amount': amount,
        'spentAt': spentAt.toIso8601String(),
      }),
    );
    return _decodeMap(response);
  }

  Future<void> deleteExpense(String id) async {
    await _requireSuccess(await http.delete(_uri('/api/expenses/$id')));
  }

  Future<void> _requireSuccess(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    final message = decoded is Map && decoded['error'] is String
        ? decoded['error'] as String
        : 'API request failed';
    throw ApiException(message, response.statusCode);
  }

  Future<Map<String, dynamic>> _decodeMap(http.Response response) async {
    await _requireSuccess(response);
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw ApiException('API returned invalid JSON');
    }
    return decoded;
  }

  Future<List<dynamic>> _decodeList(http.Response response) async {
    await _requireSuccess(response);
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw ApiException('API returned invalid JSON');
    }
    return decoded;
  }
}
