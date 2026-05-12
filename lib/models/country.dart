class Country {
  final String name;
  final String officialName;
  final String flagUrl;
  final String capital;
  final String region;
  final String subregion;
  final int population;
  final double latitude;
  final double longitude;

  // Camps per a l'extensió E3 (opcional)
  final Map<String, dynamic>? languages;
  final Map<String, dynamic>? currencies;

  Country({
    required this.name,
    required this.officialName,
    required this.flagUrl,
    required this.capital,
    required this.region,
    required this.subregion,
    required this.population,
    required this.latitude,
    required this.longitude,
    this.languages,
    this.currencies,
  });

  // El patró factory fromJson que demana l'enunciat
  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      name: json['name']['common'] ?? '',
      officialName: json['name']['official'] ?? '',
      flagUrl: json['flags']['png'] ?? '',
      // Agafem la primera capital de la llista
      capital: (json['capital'] as List).isNotEmpty ? json['capital'][0] : 'No capital',
      region: json['region'] ?? '',
      subregion: json['subregion'] ?? '',
      population: json['population'] ?? 0,
      // Les coordenades són vitals per a la segona petició a Open-Meteo [cite: 61]
      latitude: (json['capitalInfo']['latlng'][0] as num).toDouble(),
      longitude: (json['capitalInfo']['latlng'][1] as num).toDouble(),
      languages: json['languages'],
      currencies: json['currencies'],
    );
  }
}