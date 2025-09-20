import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/pokemon.dart';
import '../graphql/queries.dart';
import 'pokemon_detail_page.dart';
import 'pokemon_search_page.dart';
import 'pokemon_types_page.dart';

class PokemonListPage extends StatefulWidget {
  const PokemonListPage({super.key});

  @override
  State<PokemonListPage> createState() => _PokemonListPageState();
}

class _PokemonListPageState extends State<PokemonListPage> {
  int limit = 20;
  int offset = 0;
  bool isLoadingMore = false;

  void _loadMore() {
    if (!isLoadingMore) {
      setState(() {
        offset += limit;
        isLoadingMore = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔴⚪ Pokédex'),
        backgroundColor: Colors.red[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PokemonSearchPage()),
              );
            },
            tooltip: 'Buscar Pokémon',
          ),
          IconButton(
            icon: const Icon(Icons.category),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PokemonTypesPage()),
              );
            },
            tooltip: 'Explorar por tipo',
          ),
        ],
      ),
      body: Query(
        options: QueryOptions(
          document: gql(PokemonQueries.getPokemonList),
          variables: {'limit': limit, 'offset': offset},
          notifyOnNetworkStatusChange: true,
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
                    style: Theme.of(context).textTheme.bodyMedium,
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

          if (result.isLoading && result.data == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando Pokédex...'),
                ],
              ),
            );
          }

          final List pokemonList = result.data?['pokemon_v2_pokemon'] ?? [];
          
          if (pokemonList.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.catching_pokemon, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No se encontraron Pokémon',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('Intenta recargar la página'),
                ],
              ),
            );
          }

          return NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification scrollInfo) {
              if (!isLoadingMore &&
                  scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
                _loadMore();
                fetchMore!(FetchMoreOptions(
                  variables: {'limit': limit, 'offset': offset + limit},
                  updateQuery: (previousResultData, fetchMoreResultData) {
                    final List<dynamic> repos = [
                      ...previousResultData?['pokemon_v2_pokemon'] as List<dynamic>,
                      ...fetchMoreResultData?['pokemon_v2_pokemon'] as List<dynamic>,
                    ];
                    
                    fetchMoreResultData?['pokemon_v2_pokemon'] = repos;
                    return fetchMoreResultData;
                  },
                ));
              }
              return false;
            },
            child: Column(
              children: [
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.8,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: pokemonList.length + (isLoadingMore ? 2 : 0),
                    itemBuilder: (context, index) {
                      if (index >= pokemonList.length) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      
                      final pokemonData = pokemonList[index];
                      final pokemonId = pokemonData['id'];
                      final pokemonName = pokemonData['name'];
                      
                      return _buildPokemonCard(pokemonId, pokemonName);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPokemonCard(int pokemonId, String pokemonName) {
    final capitalizedName = pokemonName[0].toUpperCase() + pokemonName.substring(1);
    final imageUrl = 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$pokemonId.png';
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PokemonDetailPage(pokemonId: pokemonId),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [Colors.blue[50]!, Colors.blue[100]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Imagen del Pokémon
                Expanded(
                  flex: 3,
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    placeholder: (context, url) => Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.catching_pokemon, size: 40),
                    ),
                    errorWidget: (context, url, error) => Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.error, size: 40),
                    ),
                    fit: BoxFit.contain,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // ID del Pokémon
                Text(
                  '#${pokemonId.toString().padLeft(3, '0')}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                // Nombre del Pokémon
                Expanded(
                  flex: 1,
                  child: Text(
                    capitalizedName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
