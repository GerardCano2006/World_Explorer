import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/country.dart';

class CountriesService {
  // Endpoint de cerca parcial
  final String _baseUrl = 'https://restcountries.com/v3.1/name';

  Future<Country?> fetchCountryByName(String name) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/$name?fullText=false'))
          .timeout(const Duration(seconds: 10)); // Gestió de Timeout [cite: 99]

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        if (data.isNotEmpty) {
          // Agafem el primer element de la llista
          return Country.fromJson(data[0]);
        }
      } else if (response.statusCode == 404) {
        // País no trobat [cite: 49, 99]
        return null;
      }
      return null;
    } catch (e) {
      // Gestiona errors de connexió o timeout [cite: 99]
      rethrow;
    }
  }
}