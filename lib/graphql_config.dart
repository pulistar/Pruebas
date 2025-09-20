import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

class GraphQLConfig {
  static const String endpoint = 'https://graphql.pokeapi.co/graphql';
  
  static ValueNotifier<GraphQLClient> initClient() {
    await initHiveForFlutter();
    
    final HttpLink httpLink = HttpLink(endpoint);
    
    final ValueNotifier<GraphQLClient> client = ValueNotifier(
      GraphQLClient(
        link: httpLink,
        cache: GraphQLCache(store: HiveStore()),
      ),
    );
    
    return client;
  }
}

// Función auxiliar para inicializar Hive (requerido por graphql_flutter)
Future<void> initHiveForFlutter() async {
  await Hive.initFlutter();
}
