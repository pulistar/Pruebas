class Pokemon {
  final int id;
  final String name;
  final int height;
  final int weight;
  final int baseExperience;
  final List<PokemonType> types;
  final List<PokemonStat> stats;
  final List<PokemonAbility> abilities;
  final PokemonSprites sprites;
  final List<PokemonMove> moves;

  Pokemon({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.baseExperience,
    required this.types,
    required this.stats,
    required this.abilities,
    required this.sprites,
    required this.moves,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    return Pokemon(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      height: json['height'] ?? 0,
      weight: json['weight'] ?? 0,
      baseExperience: json['base_experience'] ?? 0,
      types: (json['types'] as List<dynamic>?)
          ?.map((type) => PokemonType.fromJson(type['type']))
          .toList() ?? [],
      stats: (json['stats'] as List<dynamic>?)
          ?.map((stat) => PokemonStat.fromJson(stat))
          .toList() ?? [],
      abilities: (json['abilities'] as List<dynamic>?)
          ?.map((ability) => PokemonAbility.fromJson(ability))
          .toList() ?? [],
      sprites: PokemonSprites.fromJson(json['sprites'] ?? {}),
      moves: (json['moves'] as List<dynamic>?)
          ?.map((move) => PokemonMove.fromJson(move['move']))
          .toList() ?? [],
    );
  }

  String get imageUrl => sprites.frontDefault;
  String get capitalizedName => name[0].toUpperCase() + name.substring(1);
  String get heightInMeters => (height / 10).toStringAsFixed(1);
  String get weightInKg => (weight / 10).toStringAsFixed(1);
  String get primaryType => types.isNotEmpty ? types.first.name : 'Unknown';
  String get secondaryType => types.length > 1 ? types[1].name : null;
}

class PokemonType {
  final String name;
  final String url;

  PokemonType({required this.name, required this.url});

  factory PokemonType.fromJson(Map<String, dynamic> json) {
    return PokemonType(
      name: json['name'] ?? 'Unknown',
      url: json['url'] ?? '',
    );
  }

  String get capitalizedName => name[0].toUpperCase() + name.substring(1);
}

class PokemonStat {
  final int baseStat;
  final int effort;
  final String name;

  PokemonStat({
    required this.baseStat,
    required this.effort,
    required this.name,
  });

  factory PokemonStat.fromJson(Map<String, dynamic> json) {
    return PokemonStat(
      baseStat: json['base_stat'] ?? 0,
      effort: json['effort'] ?? 0,
      name: json['stat']?['name'] ?? 'Unknown',
    );
  }

  String get capitalizedName => name[0].toUpperCase() + name.substring(1);
}

class PokemonAbility {
  final String name;
  final String url;
  final bool isHidden;

  PokemonAbility({
    required this.name,
    required this.url,
    required this.isHidden,
  });

  factory PokemonAbility.fromJson(Map<String, dynamic> json) {
    return PokemonAbility(
      name: json['ability']?['name'] ?? 'Unknown',
      url: json['ability']?['url'] ?? '',
      isHidden: json['is_hidden'] ?? false,
    );
  }

  String get capitalizedName => name[0].toUpperCase() + name.substring(1);
}

class PokemonSprites {
  final String frontDefault;
  final String backDefault;
  final String frontShiny;
  final String backShiny;

  PokemonSprites({
    required this.frontDefault,
    required this.backDefault,
    required this.frontShiny,
    required this.backShiny,
  });

  factory PokemonSprites.fromJson(Map<String, dynamic> json) {
    return PokemonSprites(
      frontDefault: json['front_default'] ?? '',
      backDefault: json['back_default'] ?? '',
      frontShiny: json['front_shiny'] ?? '',
      backShiny: json['back_shiny'] ?? '',
    );
  }
}

class PokemonMove {
  final String name;
  final String url;

  PokemonMove({required this.name, required this.url});

  factory PokemonMove.fromJson(Map<String, dynamic> json) {
    return PokemonMove(
      name: json['name'] ?? 'Unknown',
      url: json['url'] ?? '',
    );
  }

  String get capitalizedName => name[0].toUpperCase() + name.substring(1);
}

// Modelo simplificado para listas
class PokemonListItem {
  final int id;
  final String name;
  final String imageUrl;

  PokemonListItem({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  factory PokemonListItem.fromJson(Map<String, dynamic> json) {
    final pokemonId = json['id'] ?? 0;
    return PokemonListItem(
      id: pokemonId,
      name: json['name'] ?? 'Unknown',
      imageUrl: 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$pokemonId.png',
    );
  }

  String get capitalizedName => name[0].toUpperCase() + name.substring(1);
}
