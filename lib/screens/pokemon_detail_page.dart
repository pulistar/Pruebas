import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/pokemon.dart';
import '../graphql/queries.dart';

class PokemonDetailPage extends StatelessWidget {
  final int pokemonId;

  const PokemonDetailPage({super.key, required this.pokemonId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalles del Pokémon'),
        backgroundColor: Colors.red[700],
        foregroundColor: Colors.white,
      ),
      body: Query(
        options: QueryOptions(
          document: gql(PokemonQueries.getPokemonById),
          variables: {'id': pokemonId},
        ),
        builder: (QueryResult result, {fetchMore, refetch}) {
          if (result.hasException) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar Pokémon',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    result.exception.toString(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => refetch!(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          if (result.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando información del Pokémon...'),
                ],
              ),
            );
          }

          final pokemonData = result.data?['pokemon_v2_pokemon_by_pk'];
          if (pokemonData == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.catching_pokemon, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Pokémon no encontrado',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }

          return _buildPokemonDetail(pokemonData);
        },
      ),
    );
  }

  Widget _buildPokemonDetail(Map<String, dynamic> pokemonData) {
    final pokemonName = pokemonData['name'] ?? 'Unknown';
    final capitalizedName = pokemonName[0].toUpperCase() + pokemonName.substring(1);
    final imageUrl = 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${pokemonData['id']}.png';
    
    // Extraer tipos
    final types = (pokemonData['pokemon_v2_pokemontypes'] as List<dynamic>?)
        ?.map((type) => type['pokemon_v2_type']['name'])
        .toList() ?? [];

    // Extraer estadísticas
    final stats = (pokemonData['pokemon_v2_pokemonstats'] as List<dynamic>?)
        ?.map((stat) => {
          'name': stat['pokemon_v2_stat']['name'],
          'base_stat': stat['base_stat'],
        })
        .toList() ?? [];

    // Extraer habilidades
    final abilities = (pokemonData['pokemon_v2_pokemonabilities'] as List<dynamic>?)
        ?.map((ability) => {
          'name': ability['pokemon_v2_ability']['name'],
          'is_hidden': ability['is_hidden'],
        })
        .toList() ?? [];

    // Extraer movimientos
    final moves = (pokemonData['pokemon_v2_pokemonmoves'] as List<dynamic>?)
        ?.map((move) => move['pokemon_v2_move']['name'])
        .toList() ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con imagen y nombre
          _buildPokemonHeader(pokemonData, capitalizedName, imageUrl),
          const SizedBox(height: 24),

          // Información básica
          _buildBasicInfo(pokemonData),
          const SizedBox(height: 24),

          // Tipos
          if (types.isNotEmpty) ...[
            _buildTypesSection(types),
            const SizedBox(height: 24),
          ],

          // Estadísticas
          if (stats.isNotEmpty) ...[
            _buildStatsSection(stats),
            const SizedBox(height: 24),
          ],

          // Habilidades
          if (abilities.isNotEmpty) ...[
            _buildAbilitiesSection(abilities),
            const SizedBox(height: 24),
          ],

          // Movimientos
          if (moves.isNotEmpty) ...[
            _buildMovesSection(moves),
          ],
        ],
      ),
    );
  }

  Widget _buildPokemonHeader(Map<String, dynamic> pokemonData, String name, String imageUrl) {
    return Card(
      elevation: 4,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue[50]!, Colors.blue[100]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            // Imagen del Pokémon
            CachedNetworkImage(
              imageUrl: imageUrl,
              width: 200,
              height: 200,
              placeholder: (context, url) => Container(
                width: 200,
                height: 200,
                color: Colors.grey[300],
                child: const Icon(Icons.catching_pokemon, size: 80),
              ),
              errorWidget: (context, url, error) => Container(
                width: 200,
                height: 200,
                color: Colors.grey[300],
                child: const Icon(Icons.error, size: 80),
              ),
              fit: BoxFit.contain,
            ),
            
            const SizedBox(height: 16),
            
            // Nombre del Pokémon
            Text(
              name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 8),
            
            // ID del Pokémon
            Text(
              '#${pokemonData['id'].toString().padLeft(3, '0')}',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfo(Map<String, dynamic> pokemonData) {
    return _buildSection(
      title: 'Información Básica',
      icon: Icons.info_outline,
      children: [
        _buildInfoRow('Altura', '${(pokemonData['height'] ?? 0) / 10} m', Icons.height),
        _buildInfoRow('Peso', '${(pokemonData['weight'] ?? 0) / 10} kg', Icons.monitor_weight),
        _buildInfoRow('Experiencia Base', '${pokemonData['base_experience'] ?? 0}', Icons.star),
      ],
    );
  }

  Widget _buildTypesSection(List<String> types) {
    return _buildSection(
      title: 'Tipos',
      icon: Icons.category,
      children: [
        Wrap(
          spacing: 8,
          children: types.map((type) => Chip(
            label: Text(
              type[0].toUpperCase() + type.substring(1),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: _getTypeColor(type),
            labelStyle: const TextStyle(color: Colors.white),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildStatsSection(List<Map<String, dynamic>> stats) {
    return _buildSection(
      title: 'Estadísticas Base',
      icon: Icons.bar_chart,
      children: stats.map((stat) => _buildStatRow(
        stat['name'][0].toUpperCase() + stat['name'].substring(1),
        stat['base_stat'],
      )).toList(),
    );
  }

  Widget _buildAbilitiesSection(List<Map<String, dynamic>> abilities) {
    return _buildSection(
      title: 'Habilidades',
      icon: Icons.auto_awesome,
      children: abilities.map((ability) => ListTile(
        leading: Icon(
          ability['is_hidden'] ? Icons.visibility_off : Icons.visibility,
          color: ability['is_hidden'] ? Colors.orange : Colors.blue,
        ),
        title: Text(
          ability['name'][0].toUpperCase() + ability['name'].substring(1),
        ),
        subtitle: Text(
          ability['is_hidden'] ? 'Habilidad oculta' : 'Habilidad normal',
        ),
      )).toList(),
    );
  }

  Widget _buildMovesSection(List<String> moves) {
    return _buildSection(
      title: 'Movimientos (${moves.length})',
      icon: Icons.sports_martial_arts,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: moves.take(10).map((move) => Chip(
            label: Text(
              move[0].toUpperCase() + move.substring(1),
            ),
            backgroundColor: Colors.grey[200],
          )).toList(),
        ),
        if (moves.length > 10)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '... y ${moves.length - 10} movimientos más',
              style: TextStyle(
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.red[700]),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String statName, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                statName,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              Text(
                value.toString(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: value / 255, // Normalizar el valor (255 es el máximo en Pokémon)
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(_getStatColor(value)),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'fire': return Colors.red;
      case 'water': return Colors.blue;
      case 'grass': return Colors.green;
      case 'electric': return Colors.yellow[700]!;
      case 'psychic': return Colors.purple;
      case 'ice': return Colors.cyan;
      case 'dragon': return Colors.indigo;
      case 'dark': return Colors.brown;
      case 'fairy': return Colors.pink;
      case 'fighting': return Colors.orange;
      case 'flying': return Colors.lightBlue;
      case 'poison': return Colors.deepPurple;
      case 'ground': return Colors.brown[400]!;
      case 'rock': return Colors.grey[600]!;
      case 'bug': return Colors.lightGreen;
      case 'ghost': return Colors.deepPurple[300]!;
      case 'steel': return Colors.grey[500]!;
      case 'normal': return Colors.grey[400]!;
      default: return Colors.grey;
    }
  }

  Color _getStatColor(int value) {
    if (value >= 100) return Colors.green;
    if (value >= 80) return Colors.lightGreen;
    if (value >= 60) return Colors.yellow;
    if (value >= 40) return Colors.orange;
    return Colors.red;
  }
}
