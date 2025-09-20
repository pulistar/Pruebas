import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/pokemon.dart';
import '../graphql/queries.dart';
import 'pokemon_detail_page.dart';

class PokemonTypesPage extends StatefulWidget {
  const PokemonTypesPage({super.key});

  @override
  State<PokemonTypesPage> createState() => _PokemonTypesPageState();
}

class _PokemonTypesPageState extends State<PokemonTypesPage> {
  List<Map<String, dynamic>> pokemonList = [];
  bool isLoading = false;
  String? error;
  String? selectedType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🏷️ Explorar por Tipo'),
        backgroundColor: Colors.purple[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Lista de tipos de Pokémon
            const Text(
              'Selecciona un tipo de Pokémon:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            Expanded(
              flex: 1,
              child: Query(
                options: QueryOptions(
                  document: gql(PokemonQueries.getPokemonTypes),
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
                            'Error al cargar tipos',
                            style: Theme.of(context).textTheme.headlineSmall,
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
                          Text('Cargando tipos...'),
                        ],
                      ),
                    );
                  }

                  final List typesList = result.data?['pokemon_v2_type'] ?? [];

                  return GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.5,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: typesList.length,
                    itemBuilder: (context, index) {
                      final typeData = typesList[index];
                      final typeName = typeData['name'];
                      final isSelected = selectedType == typeName;
                      
                      return Card(
                        elevation: isSelected ? 4 : 2,
                        color: isSelected ? Colors.purple[50] : null,
                        child: InkWell(
                          onTap: () => _loadPokemonByType(typeName),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: isSelected 
                                  ? Border.all(color: Colors.purple[700]!, width: 2)
                                  : null,
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _getTypeIcon(typeName),
                                    size: 32,
                                    color: isSelected ? Colors.purple[700] : _getTypeColor(typeName),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    typeName[0].toUpperCase() + typeName.substring(1),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? Colors.purple[700] : Colors.black87,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Resultados
            if (selectedType != null) ...[
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Pokémon de tipo ${selectedType![0].toUpperCase() + selectedType!.substring(1)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        if (pokemonList.isNotEmpty)
                          Chip(
                            label: Text('${pokemonList.length} Pokémon'),
                            backgroundColor: Colors.purple[100],
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(child: _buildPokemonList()),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'fire': return Icons.local_fire_department;
      case 'water': return Icons.water_drop;
      case 'grass': return Icons.grass;
      case 'electric': return Icons.electrical_services;
      case 'psychic': return Icons.psychology;
      case 'ice': return Icons.ac_unit;
      case 'dragon': return Icons.pets;
      case 'dark': return Icons.nights_stay;
      case 'fairy': return Icons.auto_awesome;
      case 'fighting': return Icons.sports_martial_arts;
      case 'flying': return Icons.flight;
      case 'poison': return Icons.science;
      case 'ground': return Icons.terrain;
      case 'rock': return Icons.landscape;
      case 'bug': return Icons.bug_report;
      case 'ghost': return Icons.visibility_off;
      case 'steel': return Icons.build;
      case 'normal': return Icons.circle;
      default: return Icons.category;
    }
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

  Future<void> _loadPokemonByType(String typeName) async {
    setState(() {
      selectedType = typeName;
      isLoading = true;
      error = null;
      pokemonList = [];
    });

    // Aquí implementaríamos la lógica para cargar Pokémon por tipo
    // Por simplicidad, mostraremos un mensaje
    await Future.delayed(const Duration(seconds: 1));
    
    setState(() {
      isLoading = false;
      pokemonList = []; // En una implementación real, aquí cargaríamos los datos
    });
  }

  Widget _buildPokemonList() {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Cargando Pokémon...'),
          ],
        ),
      );
    }

    if (error != null) {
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
              error!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _loadPokemonByType(selectedType!),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (pokemonList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.catching_pokemon, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Funcionalidad en desarrollo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Próximamente: Pokémon de tipo ${selectedType![0].toUpperCase() + selectedType!.substring(1)}'),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: pokemonList.length,
      itemBuilder: (context, index) {
        final pokemon = pokemonList[index];
        return _buildPokemonCard(pokemon);
      },
    );
  }

  Widget _buildPokemonCard(Map<String, dynamic> pokemon) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.grey[200],
          child: const Icon(Icons.catching_pokemon),
        ),
        title: Text(
          pokemon['name'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('ID: ${pokemon['id']}'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PokemonDetailPage(pokemonId: pokemon['id']),
            ),
          );
        },
      ),
    );
  }
}
