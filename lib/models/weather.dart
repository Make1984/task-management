class Weather {
  final double temperature;
  final String description;
  final String iconCode;
  final String cityName;
  final DateTime dateTime;
  final double tempMax;
  final double tempMin;

  Weather({
    required this.temperature,
    required this.description,
    required this.iconCode,
    required this.cityName,
    required this.dateTime,
    required this.tempMax,
    required this.tempMin,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      temperature: json['main']['temp'].toDouble(),
      description: json['weather'][0]['description'],
      iconCode: json['weather'][0]['icon'],
      cityName: json['name'] ?? '',
      dateTime: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      tempMax: json['main']['temp_max'].toDouble(),
      tempMin: json['main']['temp_min'].toDouble(),
    );
  }
}
