class Country {
  final String name;
  final String capital;
  final String region;
  final String subregion;
  final int population;
  final List<String> currencies;
  final List<String> languages;
  final String flag;
  final String flagEmoji;
  final String cca3;
  final List<double>? latlng;

  Country({
    required this.name,
    required this.capital,
    required this.region,
    required this.subregion,
    required this.population,
    required this.currencies,
    required this.languages,
    required this.flag,
    required this.flagEmoji,
    required this.cca3,
    this.latlng,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    // Extraer nombre común del país
    final name = json['name']?['common'] ?? 'Sin nombre';
    
    // Extraer capital (puede ser una lista)
    final capital = json['capital'] != null && (json['capital'] as List).isNotEmpty
        ? json['capital'][0]
        : 'Sin capital';
    
    // Extraer monedas
    final currencies = <String>[];
    if (json['currencies'] != null) {
      json['currencies'].forEach((key, value) {
        currencies.add(value['name'] ?? key);
      });
    }
    
    // Extraer idiomas
    final languages = <String>[];
    if (json['languages'] != null) {
      json['languages'].forEach((key, value) {
        languages.add(value);
      });
    }
    
    // Extraer coordenadas
    List<double>? latlng;
    if (json['latlng'] != null && (json['latlng'] as List).length == 2) {
      latlng = [
        (json['latlng'][0] as num).toDouble(),
        (json['latlng'][1] as num).toDouble(),
      ];
    }

    return Country(
      name: name,
      capital: capital,
      region: json['region'] ?? 'Sin región',
      subregion: json['subregion'] ?? 'Sin subregión',
      population: json['population'] ?? 0,
      currencies: currencies,
      languages: languages,
      flag: json['flags']?['png'] ?? '',
      flagEmoji: json['flag'] ?? '🏳️',
      cca3: json['cca3'] ?? '',
      latlng: latlng,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'capital': capital,
      'region': region,
      'subregion': subregion,
      'population': population,
      'currencies': currencies,
      'languages': languages,
      'flag': flag,
      'flagEmoji': flagEmoji,
      'cca3': cca3,
      'latlng': latlng,
    };
  }

  String get formattedPopulation {
    if (population >= 1000000) {
      return '${(population / 1000000).toStringAsFixed(1)}M';
    } else if (population >= 1000) {
      return '${(population / 1000).toStringAsFixed(1)}K';
    }
    return population.toString();
  }

  String get currenciesString => currencies.join(', ');
  String get languagesString => languages.join(', ');
}
