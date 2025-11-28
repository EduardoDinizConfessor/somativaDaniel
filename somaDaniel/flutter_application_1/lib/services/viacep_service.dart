import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/address.dart';

class ViaCepService {
  static Future<Address?> fetchAddress(String cep) async {
    final cleaned = cep.replaceAll(RegExp(r'\D'), '');
    final url = Uri.parse('https://viacep.com.br/ws/$cleaned/json/');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      if (data['erro'] == true) return null;
      return Address(
        cep: data['cep'] ?? cleaned,
        street: data['logradouro'] ?? '',
        neighborhood: data['bairro'] ?? '',
        city: data['localidade'] ?? '',
        state: data['uf'] ?? '',
      );
    }
    return null;
  }
}
