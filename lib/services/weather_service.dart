import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  final String apiKey = 'e3de58feaa97b2dbb671f5815ee26296';
  final String baseUrl = 'https://api.openweathermap.org/data/2.5/forecast';

  Future<List<Weather>> fetchForecast(String city) async {
    final response = await http.get(
      Uri.parse('$baseUrl?q=$city&appid=$apiKey&units=metric&lang=ja'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> list = data['list'];
      final String cityName = data['city']['name'];

      return list.map((item) {
        // Inject city name as it's not in the individual list items
        final Map<String, dynamic> weatherData = Map.from(item);
        weatherData['name'] = cityName;
        return Weather.fromJson(weatherData);
      }).toList();
    } else {
      throw Exception('Failed to load forecast data: ${response.body}');
    }
  }
}
