import 'package:pokedex_app/data/api/pokemon_api.dart';
import 'package:pokedex_app/data/models/pokemon.dart';

class PokemonRepository {
  const PokemonRepository(this._api);

  final PokemonApi _api;

  static const int kalosDexCount = 721;
  static const int _batchSize = 12;
  static final Map<String, _EvolutionChainData> _evolutionCache = {};

  Future<List<Pokemon>> getPokemonList({
    int limit = kalosDexCount,
    int offset = 0,
  }) async {
    final response =
        await _api.fetchPokemonList(limit: limit, offset: offset);
    final results =
        (response['results'] as List<dynamic>? ?? <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .toList(growable: false);

    final pokemons = <Pokemon>[];
    final pending = <Future<Pokemon?>>[];

    for (final summary in results) {
      pending.add(_buildPokemon(summary));
      if (pending.length == _batchSize) {
        final resolved = await Future.wait(pending);
        pokemons.addAll(resolved.whereType<Pokemon>());
        pending.clear();
      }
    }

    if (pending.isNotEmpty) {
      final resolved = await Future.wait(pending);
      pokemons.addAll(resolved.whereType<Pokemon>());
    }

    return pokemons;
  }

  Future<Pokemon?> _buildPokemon(Map<String, dynamic> summary) async {
    final url = summary['url'] as String?;
    if (url == null || url.isEmpty) {
      return null;
    }

    try {
      final detail = await _api.fetchPokemonDetailByUrl(url);
      final id = detail['id'] as int? ?? 0;
      final species = await _api.fetchPokemonSpecies(id);
      final encounters = await _api.fetchPokemonEncounters(id);
      final height = (detail['height'] as num?)?.toDouble() ?? 0;
      final weight = (detail['weight'] as num?)?.toDouble() ?? 0;
      final abilities = _parseAbilities(detail['abilities'] as List<dynamic>?);
      final stats = _parseStats(detail['stats'] as List<dynamic>?);
      final gameLocations = _parseGameLocations(encounters);
      final evolutionChainUrl =
          species['evolution_chain']?['url'] as String?;
      final evolutionData = await _getEvolutionChain(evolutionChainUrl);
      final evolutions = evolutionData?.names ?? const <String>[];
      final pokemonName =
          (detail['name'] ?? summary['name'] ?? '') as String;
      final evolutionStage =
          evolutionData?.stageFor(pokemonName) ?? 1;
      return Pokemon.fromEndpoints(
        summary: summary,
        detail: detail,
        species: species,
        encounters: encounters,
        evolutions: evolutions,
        evolutionStage: evolutionStage,
        height: height,
        weight: weight,
        abilities: abilities,
        stats: stats,
        gameLocations: gameLocations,
      );
    } catch (_) {
      return null;
    }
  }

  Future<_EvolutionChainData?> _getEvolutionChain(String? url) async {
    if (url == null || url.isEmpty) {
      return null;
    }
    final cached = _evolutionCache[url];
    if (cached != null) {
      return cached;
    }

    try {
      final data = await _api.fetchEvolutionChainByUrl(url);
      final chain = data['chain'] as Map<String, dynamic>?;
      final entries = _parseEvolutionChain(chain);
      final parsed = _EvolutionChainData(entries);
      _evolutionCache[url] = parsed;
      return parsed;
    } catch (_) {
      return null;
    }
  }

  List<_EvolutionChainEntry> _parseEvolutionChain(
    Map<String, dynamic>? node, {
    int stage = 1,
  }) {
    if (node == null) return const [];
    final entries = <_EvolutionChainEntry>[];
    final species = node['species']?['name'] as String?;
    if (species != null) {
      entries.add(_EvolutionChainEntry(species, stage));
    }
    final evolves =
        (node['evolves_to'] as List<dynamic>? ?? const []);
    for (final child in evolves) {
      if (child is Map<String, dynamic>) {
        entries.addAll(
          _parseEvolutionChain(child, stage: stage + 1),
        );
      }
    }
    return entries;
  }
}

class _EvolutionChainData {
  const _EvolutionChainData(this.entries);

  final List<_EvolutionChainEntry> entries;

  List<String> get names =>
      entries.map((entry) => entry.name).toList(growable: false);

  int stageFor(String name) {
    final lowerName = name.toLowerCase();
    final match = entries.firstWhere(
      (entry) => entry.name.toLowerCase() == lowerName,
      orElse: () => const _EvolutionChainEntry('', 1),
    );
    return match.stage <= 0 ? 1 : match.stage;
  }
}

class _EvolutionChainEntry {
  const _EvolutionChainEntry(this.name, this.stage);

  final String name;
  final int stage;
}

List<String> _parseAbilities(List<dynamic>? abilities) {
  if (abilities == null) return const [];
  return abilities
      .whereType<Map<String, dynamic>>()
      .map((entry) => entry['ability']?['name'] as String?)
      .whereType<String>()
      .map(_formatApiText)
      .toList(growable: false);
}

List<PokemonStat> _parseStats(List<dynamic>? stats) {
  if (stats == null) return const [];
  return stats
      .whereType<Map<String, dynamic>>()
      .map((entry) {
        final statName = entry['stat']?['name'] as String? ?? '';
        if (statName.isEmpty) return null;
        return PokemonStat(
          name: _formatApiText(statName),
          baseValue: entry['base_stat'] as int? ?? 0,
          effort: entry['effort'] as int? ?? 0,
        );
      })
      .whereType<PokemonStat>()
      .toList(growable: false);
}

List<PokemonGameLocation> _parseGameLocations(
    List<dynamic> encounters) {
  final locations = <PokemonGameLocation>[];
  for (final encounter
      in encounters.whereType<Map<String, dynamic>>()) {
    final slug = encounter['location_area']?['name'] as String? ?? '';
    final locationName = _formatApiText(slug);
    final versionDetails =
        (encounter['version_details'] as List<dynamic>? ??
            const [])
            .whereType<Map<String, dynamic>>();

    for (final versionDetail in versionDetails) {
      final gameName =
          _formatGameName(versionDetail['version']?['name'] as String? ?? '');
      final encounterDetails =
          (versionDetail['encounter_details'] as List<dynamic>? ??
              const [])
              .whereType<Map<String, dynamic>>();

      final method = encounterDetails.isNotEmpty
          ? _formatApiText(
              encounterDetails.first['method']?['name'] as String? ?? '')
          : '';
      final chance = encounterDetails.isNotEmpty
          ? (encounterDetails.first['chance'] as int?) ?? 0
          : (versionDetail['max_chance'] as int?) ?? 0;

      locations.add(
        PokemonGameLocation(
          game: gameName,
          location: locationName,
          method: method,
          chance: chance,
          slug: slug,
        ),
      );
    }
  }

  if (locations.length <= 8) {
    return locations;
  }
  return locations.sublist(0, 8);
}

String _formatApiText(String value) {
  if (value.isEmpty) return value;
  return value
      .replaceAll('_', '-')
      .split('-')
      .map((part) =>
          part.isEmpty ? part : part[0].toUpperCase() + part.substring(1))
      .join(' ');
}

String _formatGameName(String value) {
  final formatted = _formatApiText(value);
  return formatted.replaceAll('Lets Go', "Let's Go");
}
