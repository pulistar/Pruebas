class PokemonQueries {
  // Query para obtener lista de Pokémon con información básica
  static const String getPokemonList = r'''
    query GetPokemonList($limit: Int!, $offset: Int!) {
      pokemon_v2_pokemon(limit: $limit, offset: $offset, order_by: {id: asc}) {
        id
        name
      }
    }
  ''';

  // Query para obtener un Pokémon específico con toda su información
  static const String getPokemonById = r'''
    query GetPokemonById($id: Int!) {
      pokemon_v2_pokemon_by_pk(id: $id) {
        id
        name
        height
        weight
        base_experience
        pokemon_v2_pokemontypes {
          pokemon_v2_type {
            name
          }
        }
        pokemon_v2_pokemonstats {
          base_stat
          effort
          pokemon_v2_stat {
            name
          }
        }
        pokemon_v2_pokemonabilities {
          is_hidden
          pokemon_v2_ability {
            name
          }
        }
        pokemon_v2_pokemonmoves(limit: 10) {
          pokemon_v2_move {
            name
          }
        }
      }
    }
  ''';

  // Query para buscar Pokémon por nombre
  static const String getPokemonByName = r'''
    query GetPokemonByName($name: String!) {
      pokemon_v2_pokemon(where: {name: {_ilike: $name}}) {
        id
        name
        pokemon_v2_pokemontypes {
          pokemon_v2_type {
            name
          }
        }
      }
    }
  ''';

  // Query para obtener Pokémon por tipo
  static const String getPokemonByType = r'''
    query GetPokemonByType($typeName: String!) {
      pokemon_v2_pokemon(where: {pokemon_v2_pokemontypes: {pokemon_v2_type: {name: {_eq: $typeName}}}}) {
        id
        name
        pokemon_v2_pokemontypes {
          pokemon_v2_type {
            name
          }
        }
      }
    }
  ''';

  // Query para obtener todos los tipos de Pokémon
  static const String getPokemonTypes = r'''
    query GetPokemonTypes {
      pokemon_v2_type {
        id
        name
      }
    }
  ''';

  // Query simplificada para obtener información básica de un Pokémon
  static const String getPokemonBasic = r'''
    query GetPokemonBasic($id: Int!) {
      pokemon_v2_pokemon_by_pk(id: $id) {
        id
        name
        height
        weight
        base_experience
        pokemon_v2_pokemontypes {
          pokemon_v2_type {
            name
          }
        }
      }
    }
  ''';

  // Query para obtener información detallada de estadísticas
  static const String getPokemonStats = r'''
    query GetPokemonStats($id: Int!) {
      pokemon_v2_pokemon_by_pk(id: $id) {
        pokemon_v2_pokemonstats {
          base_stat
          effort
          pokemon_v2_stat {
            name
          }
        }
      }
    }
  ''';

  // Query para obtener habilidades de un Pokémon
  static const String getPokemonAbilities = r'''
    query GetPokemonAbilities($id: Int!) {
      pokemon_v2_pokemon_by_pk(id: $id) {
        pokemon_v2_pokemonabilities {
          is_hidden
          pokemon_v2_ability {
            name
          }
        }
      }
    }
  ''';

  // Query para obtener movimientos de un Pokémon
  static const String getPokemonMoves = r'''
    query GetPokemonMoves($id: Int!, $limit: Int!) {
      pokemon_v2_pokemon_by_pk(id: $id) {
        pokemon_v2_pokemonmoves(limit: $limit) {
          pokemon_v2_move {
            name
          }
        }
      }
    }
  ''';

  // Query para obtener información de especies de Pokémon
  static const String getPokemonSpecies = r'''
    query GetPokemonSpecies($id: Int!) {
      pokemon_v2_pokemonspecies_by_pk(id: $id) {
        name
        base_happiness
        capture_rate
        is_baby
        is_legendary
        is_mythical
        pokemon_v2_pokemonspeciesnames(where: {pokemon_v2_language: {name: {_eq: "en"}}}) {
          genus
        }
      }
    }
  ''';
}
