class Weather {
  final double temperature;
  final double windSpeed;
  final int weatherCode;
  // Nous camps per a la previsió (E2)
  final List<String> dailyDates;
  final List<double> maxTemps;
  final List<double> minTemps;
  final List<int> dailyCodes;

  Weather({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.dailyDates,
    required this.maxTemps,
    required this.minTemps,
    required this.dailyCodes,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'];
    final daily = json['daily'];

    return Weather(
      temperature: (current['temperature'] as num).toDouble(),
      windSpeed: (current['windspeed'] as num).toDouble(),
      weatherCode: (current['weathercode'] as num).toInt(),
      dailyDates: List<String>.from(daily['time']),
      maxTemps: List<double>.from(daily['temperature_2m_max'].map((e) => (e as num).toDouble())),
      minTemps: List<double>.from(daily['temperature_2m_min'].map((e) => (e as num).toDouble())),
      dailyCodes: List<int>.from(daily['weather_code']),
    );
  }
}