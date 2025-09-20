import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/country.dart';

class CountriesService {
  static const String baseUrl = 'https://restcountries.com/v3.1';
  
  // Campos que necesitamos de la API para optimizar la respuesta
  static const String fields = 'name,capital,region,subregion,population,currencies,languages,flags,flag,cca3,latlng';

  /// Obtiene todos los países con campos específicos para optimizar la respuesta
  static Future<List<Country>> getAllCountries() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/all?fields=$fields'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Country.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar países: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  /// Busca países por nombre
  static Future<List<Country>> getCountriesByName(String name) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/name/$name?fields=$fields'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Country.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        return []; // No se encontraron países
      } else {
        throw Exception('Error al buscar países: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  /// Obtiene países por región
  static Future<List<Country>> getCountriesByRegion(String region) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/region/$region?fields=$fields'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Country.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar países de la región: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  /// Obtiene un país específico por código (cca3, cca2, etc.)
  static Future<Country?> getCountryByCode(String code) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/alpha/$code?fields=$fields'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        return Country.fromJson(json);
      } else if (response.statusCode == 404) {
        return null; // País no encontrado
      } else {
        throw Exception('Error al cargar país: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  /// Lista de regiones disponibles
  static const List<String> regions = [
    'Africa',
    'Americas',
    'Asia',
    'Europe',
    'Oceania',
  ];
}
