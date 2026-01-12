import 'dart:convert';
import 'package:http/http.dart' as http;

class PokemonApi {
  final String baseUrl = 'https://pokeapi.co/api/v2';

  Future<Map<String, dynamic>> fetchPokemonList({
    int limit = 151,
    int offset = 0,
  }) async {
    final url = Uri.parse('$baseUrl/pokemon?limit=$limit&offset=$offset');
    final response = await http.get(url);
    _throwIfNeeded(response, 'lista de Pokemon');
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> fetchPokemonDetailByUrl(
      String url) async {
    final uri = Uri.parse(url);
    final response = await http.get(uri);
    _throwIfNeeded(response, 'detalle de Pokemon');
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> fetchPokemonSpecies(int id) async {
    final url = Uri.parse('$baseUrl/pokemon-species/$id');
    final response = await http.get(url);
    _throwIfNeeded(response, 'pokemon-species/$id');
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> fetchEvolutionChainByUrl(String url) async {
    final uri = Uri.parse(url);
    final response = await http.get(uri);
    _throwIfNeeded(response, 'cadena evolutiva');
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> fetchPokemonEncounters(int id) async {
    final url = Uri.parse('$baseUrl/pokemon/$id/encounters');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body is List ? body : <dynamic>[];
    }
    if (response.statusCode == 404) {
      return const <dynamic>[];
    }
    throw Exception(
        'Error al cargar ubicaciones de Pokemon. Codigo: ${response.statusCode}');
  }

  void _throwIfNeeded(http.Response response, String resource) {
    if (response.statusCode != 200) {
      throw Exception(
        'Error al cargar $resource. Codigo: ${response.statusCode}',
      );
    }
  }
}
