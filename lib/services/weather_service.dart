import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  final String _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  Future<Weather> fetchWeather(double lat, double lon) async {
    // Afegim paràmetres per a la previsió de 7 dies i la zona horària auto
    final url = '$_baseUrl?latitude=$lat&longitude=$lon&current_weather=true&daily=temperature_2m_max,temperature_2m_min,weather_code&timezone=auto';

    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return Weather.fromJson(json.decode(response.body));
      } else {
        throw Exception('Error al servidor');
      }
    } catch (e) {
      rethrow;
    }
  }
}