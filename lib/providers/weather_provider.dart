import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  List<Weather> _forecasts = [];
  bool _isLoading = false;
  String? _error;

  List<Weather> get forecasts => _forecasts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchWeather(String city) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _forecasts = await _weatherService.fetchForecast(city);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Weather? getWeatherForDate(DateTime date) {
    if (_forecasts.isEmpty) return null;

    final dayEntries =
        _forecasts
            .where(
              (w) =>
                  w.dateTime.year == date.year &&
                  w.dateTime.month == date.month &&
                  w.dateTime.day == date.day,
            )
            .toList();

    if (dayEntries.isEmpty) return null;

    // Calculate daily extremes from all data points for this day
    double dailyMax = dayEntries
        .map((e) => e.tempMax)
        .reduce((a, b) => a > b ? a : b);
    double dailyMin = dayEntries
        .map((e) => e.tempMin)
        .reduce((a, b) => a < b ? a : b);

    // Pick a representative entry
    // If it's today, pick the one closest to now. Otherwise, pick midday.
    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;

    Weather representative;
    if (isToday) {
      representative = dayEntries.reduce((a, b) {
        final diffA = (a.dateTime.difference(now).inMinutes).abs();
        final diffB = (b.dateTime.difference(now).inMinutes).abs();
        return diffA < diffB ? a : b;
      });
    } else {
      representative = dayEntries.firstWhere(
        (w) => w.dateTime.hour >= 11 && w.dateTime.hour <= 15,
        orElse: () => dayEntries.first,
      );
    }

    return Weather(
      temperature: representative.temperature,
      description: representative.description,
      iconCode: representative.iconCode,
      cityName: representative.cityName,
      dateTime: representative.dateTime,
      tempMax: dailyMax,
      tempMin: dailyMin,
    );
  }
}
