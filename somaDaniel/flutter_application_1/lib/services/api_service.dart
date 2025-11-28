import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  static Future<Map<String, dynamic>?> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/login/');
    final resp = await http.post(url, body: {'email': email, 'password': password});
    if (resp.statusCode == 200) {
      return jsonDecode(resp.body) as Map<String, dynamic>;
    }
    return null;
  }

  static Future<bool> signup(String name, String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/signup/');
    final resp = await http.post(url, body: {
      'name': name,
      'email': email,
      'password': password,
    });
    return resp.statusCode == 201 || resp.statusCode == 200;
  }

  static Future<List<dynamic>> fetchProducts() async {
    final url = Uri.parse('$baseUrl/products/');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      return jsonDecode(resp.body) as List<dynamic>;
    }
    return [];
  }

  // enviar pedido
  static Future<bool> sendOrder(String token, Map<String, dynamic> order) async {
    final url = Uri.parse('$baseUrl/orders/');
    final resp = await http.post(url,
        headers: {'Authorization': 'Token $token', 'Content-Type': 'application/json'},
        body: jsonEncode(order));
    return resp.statusCode == 201 || resp.statusCode == 200;
  }
}
