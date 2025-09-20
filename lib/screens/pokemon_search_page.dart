import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/pokemon.dart';
import '../graphql/queries.dart';
import 'pokemon_detail_page.dart';

class PokemonSearchPage extends StatefulWidget {
  const PokemonSearchPage({super.key});

  @override
  State<PokemonSearchPage> createState() => _PokemonSearchPageState();
}

class _PokemonSearchPageState extends State<PokemonSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔍 Buscar Pokémon'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Campo de búsqueda
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Ingresa el nombre del Pokémon...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            searchQuery = '';
                          });
                        },
                      ),
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () {
                        setState(() {
                          searchQuery = _searchController.text.trim();
                        });
                      },
                    ),
                  ],
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: (value) {
                setState(() {
                  searchQuery = value.trim();
                });
              },
            ),
            
            const SizedBox(height: 16),
            
            // Resultados de búsqueda
            Expanded(
              child: _buildSearchResults(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (searchQuery.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Busca un Pokémon',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Ingresa el nombre de un Pokémon para comenzar'),
          ],
        ),
      );
    }

    return Query(
      options: QueryOptions(
        document: gql(PokemonQueries.getPokemonByName),
        variables: {'name': '%$searchQuery%'},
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
                  'Error en la búsqueda',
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
                Text('Buscando Pokémon...'),
              ],
            ),
          );
        }

        final List pokemonList = result.data?['pokemon_v2_pokemon'] ?? [];
        
        if (pokemonList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.search_off, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'No se encontraron Pokémon',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('No hay resultados para "$searchQuery"'),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                '${pokemonList.length} resultado${pokemonList.length != 1 ? 's' : ''} encontrado${pokemonList.length != 1 ? 's' : ''}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: pokemonList.length,
                itemBuilder: (context, index) {
                  final pokemonData = pokemonList[index];
                  final pokemonId = pokemonData['id'];
                  final pokemonName = pokemonData['name'];
                  
                  return _buildPokemonCard(pokemonId, pokemonName, pokemonData);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPokemonCard(int pokemonId, String pokemonName, Map<String, dynamic> pokemonData) {
    final capitalizedName = pokemonName[0].toUpperCase() + pokemonName.substring(1);
    final imageUrl = 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$pokemonId.png';
    
    // Extraer tipos
    final types = (pokemonData['pokemon_v2_pokemontypes'] as List<dynamic>?)
        ?.map((type) => type['pokemon_v2_type']['name'])
        .toList() ?? [];

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.grey[200],
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            width: 50,
            height: 50,
            placeholder: (context, url) => const Icon(Icons.catching_pokemon),
            errorWidget: (context, url, error) => const Icon(Icons.error),
            fit: BoxFit.contain,
          ),
        ),
        title: Text(
          capitalizedName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('#${pokemonId.toString().padLeft(3, '0')}'),
            if (types.isNotEmpty)
              Wrap(
                spacing: 4,
                children: types.map((type) => Chip(
                  label: Text(
                    type[0].toUpperCase() + type.substring(1),
                    style: const TextStyle(fontSize: 10, color: Colors.white),
                  ),
                  backgroundColor: _getTypeColor(type),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                )).toList(),
              ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PokemonDetailPage(pokemonId: pokemonId),
            ),
          );
        },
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
}
