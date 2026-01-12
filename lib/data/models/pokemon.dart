final _pokemonUrlRegex = RegExp(r'pokemon/(\d+)/?$');

const Map<String, String> _generationLabels = {
  'generation-i': 'Generacion I',
  'generation-ii': 'Generacion II',
  'generation-iii': 'Generacion III',
  'generation-iv': 'Generacion IV',
  'generation-v': 'Generacion V',
  'generation-vi': 'Generacion VI',
};

const Map<String, String> _generationRegions = {
  'generation-i': 'Kanto',
  'generation-ii': 'Johto',
  'generation-iii': 'Hoenn',
  'generation-iv': 'Sinnoh',
  'generation-v': 'Teselia',
  'generation-vi': 'Kalos',
};

const List<String> _allTypes = [
  'normal',
  'fire',
  'water',
  'electric',
  'grass',
  'ice',
  'fighting',
  'poison',
  'ground',
  'flying',
  'psychic',
  'bug',
  'rock',
  'ghost',
  'dragon',
  'dark',
  'steel',
  'fairy',
];

const Map<String, Map<String, double>> _defenseChart = {
  'normal': {'fighting': 2.0, 'ghost': 0.0},
  'fire': {
    'water': 2.0,
    'ground': 2.0,
    'rock': 2.0,
    'fire': 0.5,
    'grass': 0.5,
    'ice': 0.5,
    'bug': 0.5,
    'steel': 0.5,
    'fairy': 0.5,
  },
  'water': {
    'electric': 2.0,
    'grass': 2.0,
    'fire': 0.5,
    'water': 0.5,
    'ice': 0.5,
    'steel': 0.5,
  },
  'electric': {
    'ground': 2.0,
    'electric': 0.5,
    'flying': 0.5,
    'steel': 0.5,
  },
  'grass': {
    'fire': 2.0,
    'ice': 2.0,
    'poison': 2.0,
    'flying': 2.0,
    'bug': 2.0,
    'water': 0.5,
    'electric': 0.5,
    'grass': 0.5,
    'ground': 0.5,
  },
  'ice': {
    'fire': 2.0,
    'fighting': 2.0,
    'rock': 2.0,
    'steel': 2.0,
    'ice': 0.5,
  },
  'fighting': {
    'flying': 2.0,
    'psychic': 2.0,
    'fairy': 2.0,
    'rock': 0.5,
    'bug': 0.5,
    'dark': 0.5,
  },
  'poison': {
    'ground': 2.0,
    'psychic': 2.0,
    'grass': 0.5,
    'fighting': 0.5,
    'poison': 0.5,
    'bug': 0.5,
    'fairy': 0.5,
  },
  'ground': {
    'water': 2.0,
    'grass': 2.0,
    'ice': 2.0,
    'poison': 0.5,
    'rock': 0.5,
    'electric': 0.0,
  },
  'flying': {
    'electric': 2.0,
    'ice': 2.0,
    'rock': 2.0,
    'grass': 0.5,
    'fighting': 0.5,
    'bug': 0.5,
    'ground': 0.0,
  },
  'psychic': {
    'bug': 2.0,
    'ghost': 2.0,
    'dark': 2.0,
    'fighting': 0.5,
    'psychic': 0.5,
  },
  'bug': {
    'fire': 2.0,
    'flying': 2.0,
    'rock': 2.0,
    'grass': 0.5,
    'fighting': 0.5,
    'ground': 0.5,
  },
  'rock': {
    'water': 2.0,
    'grass': 2.0,
    'fighting': 2.0,
    'ground': 2.0,
    'steel': 2.0,
    'normal': 0.5,
    'fire': 0.5,
    'poison': 0.5,
    'flying': 0.5,
  },
  'ghost': {
    'ghost': 2.0,
    'dark': 2.0,
    'poison': 0.5,
    'bug': 0.5,
    'normal': 0.0,
    'fighting': 0.0,
  },
  'dragon': {
    'ice': 2.0,
    'dragon': 2.0,
    'fairy': 2.0,
    'fire': 0.5,
    'water': 0.5,
    'electric': 0.5,
    'grass': 0.5,
  },
  'dark': {
    'fighting': 2.0,
    'bug': 2.0,
    'fairy': 2.0,
    'ghost': 0.5,
    'dark': 0.5,
    'psychic': 0.0,
  },
  'steel': {
    'fire': 2.0,
    'fighting': 2.0,
    'ground': 2.0,
    'normal': 0.5,
    'grass': 0.5,
    'ice': 0.5,
    'flying': 0.5,
    'psychic': 0.5,
    'bug': 0.5,
    'rock': 0.5,
    'dragon': 0.5,
    'steel': 0.5,
    'fairy': 0.5,
    'poison': 0.0,
  },
  'fairy': {
    'poison': 2.0,
    'steel': 2.0,
    'fighting': 0.5,
    'bug': 0.5,
    'dark': 0.5,
    'dragon': 0.0,
  },
};

const Map<String, List<String>> _attackStrengthChart = {
  'normal': [],
  'fire': ['grass', 'ice', 'bug', 'steel'],
  'water': ['fire', 'ground', 'rock'],
  'electric': ['water', 'flying'],
  'grass': ['water', 'ground', 'rock'],
  'ice': ['grass', 'ground', 'flying', 'dragon'],
  'fighting': ['normal', 'ice', 'rock', 'dark', 'steel'],
  'poison': ['grass', 'fairy'],
  'ground': ['fire', 'electric', 'poison', 'rock', 'steel'],
  'flying': ['grass', 'fighting', 'bug'],
  'psychic': ['fighting', 'poison'],
  'bug': ['grass', 'psychic', 'dark'],
  'rock': ['fire', 'ice', 'flying', 'bug'],
  'ghost': ['psychic', 'ghost'],
  'dragon': ['dragon'],
  'dark': ['psychic', 'ghost'],
  'steel': ['ice', 'rock', 'fairy'],
  'fairy': ['fighting', 'dragon', 'dark'],
};

String _formatApiName(String value) {
  if (value.isEmpty) return value;
  return value
      .replaceAll('_', '-')
      .split('-')
      .map((part) =>
          part.isEmpty ? part : part[0].toUpperCase() + part.substring(1))
      .join(' ');
}

String _cleanFlavorText(String? text) {
  if (text == null) return '';
  return text.replaceAll('\n', ' ').replaceAll('\f', ' ').trim();
}

List<String> _parseLocationNames(List<dynamic> encounters) {
  return encounters
      .whereType<Map<String, dynamic>>()
      .map((map) => map['location_area']?['name'] as String?)
      .whereType<String>()
      .map(_formatApiName)
      .toList(growable: false);
}

List<String> _parseTypes(List<dynamic> types) {
  return types
      .whereType<Map<String, dynamic>>()
      .map((entry) => entry['type']?['name'] as String?)
      .whereType<String>()
      .map(_formatApiName)
      .toList(growable: false);
}

class PokemonStat {
  const PokemonStat({
    required this.name,
    required this.baseValue,
    required this.effort,
  });

  final String name;
  final int baseValue;
  final int effort;

  double get ratio => (baseValue / 255).clamp(0, 1);
}

class PokemonGameLocation {
  const PokemonGameLocation({
    required this.game,
    required this.location,
    required this.method,
    required this.chance,
    required this.slug,
  });

  final String game;
  final String location;
  final String method;
  final int chance;
  final String slug;

  String get formattedMethod =>
      method.isEmpty ? 'Metodo desconocido' : 'Metodo: $method';

  String get formattedChance =>
      chance > 0 ? 'Aparicion: $chance%' : 'Aparicion desconocida';

  String get mapImageUrl =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/locations/$slug.png';
}

class Pokemon {
  const Pokemon({
    required this.id,
    required this.name,
    required this.url,
    required this.types,
    required this.generation,
    required this.region,
    required this.description,
    required this.habitat,
    required this.locations,
    required this.evolutions,
    required this.evolutionStage,
    required this.height,
    required this.weight,
    required this.abilities,
    required this.stats,
    required this.strengths,
    required this.weaknesses,
    required this.resistances,
    required this.immunities,
    required this.gameLocations,
  });

  final int id;
  final String name;
  final String url;
  final List<String> types;
  final String generation;
  final String region;
  final String description;
  final String habitat;
  final List<String> locations;
  final List<String> evolutions;
  final int evolutionStage;
  final double height;
  final double weight;
  final List<String> abilities;
  final List<PokemonStat> stats;
  final List<String> strengths;
  final List<String> weaknesses;
  final List<String> resistances;
  final List<String> immunities;
  final List<PokemonGameLocation> gameLocations;

  factory Pokemon.fromEndpoints({
    required Map<String, dynamic> summary,
    required Map<String, dynamic> detail,
    required Map<String, dynamic> species,
    required List<dynamic> encounters,
    required List<String> evolutions,
    required int evolutionStage,
    required double height,
    required double weight,
    required List<String> abilities,
    required List<PokemonStat> stats,
    required List<PokemonGameLocation> gameLocations,
  }) {
    final url = (summary['url'] ?? '') as String;
    final parsedId = (detail['id'] as int?) ?? _extractId(url);
    final name = (detail['name'] ?? summary['name'] ?? '') as String;
    final formattedTypes =
        _parseTypes(detail['types'] as List<dynamic>? ?? const []);
    final rawTypes = (detail['types'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((entry) => entry['type']?['name'] as String?)
        .whereType<String>()
        .map((type) => type.toLowerCase())
        .toList(growable: false);

    final generationKey =
        species['generation']?['name'] as String? ?? '';
    final generation =
        _generationLabels[generationKey] ?? _formatApiName(generationKey);
    final region =
        _generationRegions[generationKey] ?? 'Region desconocida';

    final flavorEntries =
        species['flavor_text_entries'] as List<dynamic>? ?? const [];
    Map<String, dynamic> flavorEntry = flavorEntries
        .whereType<Map<String, dynamic>>()
        .firstWhere(
          (entry) => entry['language']?['name'] == 'es',
          orElse: () => const <String, dynamic>{},
        );
    if (flavorEntry.isEmpty) {
      flavorEntry = flavorEntries
          .whereType<Map<String, dynamic>>()
          .firstWhere(
            (entry) => entry['language']?['name'] == 'en',
            orElse: () => const <String, dynamic>{},
          );
    }

    final habitatRaw = species['habitat']?['name'] as String? ?? '';
    final matchup = _calculateTypeMatchups(rawTypes);

    return Pokemon(
      id: parsedId,
      name: name,
      url: url,
      types: formattedTypes.isEmpty ? const ['Desconocido'] : formattedTypes,
      generation: generation.isEmpty ? 'Generacion desconocida' : generation,
      region: region,
      description: _cleanFlavorText(
        flavorEntry['flavor_text'] as String?,
      ),
      habitat: habitatRaw.isEmpty ? 'Desconocido' : _formatApiName(habitatRaw),
      locations: _parseLocationNames(encounters),
      evolutions:
          evolutions.map(_formatApiName).toList(growable: false),
      evolutionStage: evolutionStage <= 0 ? 1 : evolutionStage,
      height: height,
      weight: weight,
      abilities: abilities,
      stats: stats,
      strengths: matchup.strengths,
      weaknesses: matchup.weaknesses,
      resistances: matchup.resistances,
      immunities: matchup.immunities,
      gameLocations: gameLocations,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'url': url,
        'types': types,
        'generation': generation,
        'region': region,
        'description': description,
        'habitat': habitat,
        'locations': locations,
        'evolutions': evolutions,
        'evolutionStage': evolutionStage,
        'height': height,
        'weight': weight,
        'abilities': abilities,
        'stats': stats
            .map((stat) => {
                  'name': stat.name,
                  'baseValue': stat.baseValue,
                  'effort': stat.effort,
                })
            .toList(),
        'strengths': strengths,
        'weaknesses': weaknesses,
        'resistances': resistances,
        'immunities': immunities,
        'gameLocations': gameLocations
            .map((location) => {
                  'game': location.game,
                  'location': location.location,
                  'method': location.method,
                  'chance': location.chance,
                  'slug': location.slug,
                })
            .toList(),
      };

  String get capitalizedName =>
      name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);

  String get formattedId => '#${id.toString().padLeft(3, '0')}';

  String get imageUrl =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';

  String get descriptionSnippet =>
      description.isEmpty ? 'Sin descripcion disponible.' : description;

  String get regionLabel => 'Region: $region';

  String get habitatLabel =>
      'Habitat: ${habitat.isEmpty ? 'Desconocido' : habitat}';

  List<String> get displayTypes => types.isEmpty ? const ['Desconocido'] : types;

  List<String> get evolutionPath =>
      evolutions.isEmpty ? const ['Desconocido'] : evolutions;

  String get primaryLocation =>
      locations.isNotEmpty ? locations.first : 'Ubicacion desconocida';

  String get generationLabel => generation;

  String get primaryType =>
      displayTypes.isEmpty ? 'Desconocido' : displayTypes.first;

  String get evolutionSummary => evolutions.isEmpty
      ? 'Evoluciones: No registradas'
      : 'Evoluciones: ${evolutions.join(' > ')}';

  String get evolutionStageLabel => 'Etapa evolutiva: $evolutionStage';

  String get heightLabel =>
      height <= 0 ? 'Altura desconocida' : '${(height / 10).toStringAsFixed(1)} m';

  String get weightLabel =>
      weight <= 0 ? 'Peso desconocido' : '${(weight / 10).toStringAsFixed(1)} kg';

  String get abilitiesLabel =>
      abilities.isEmpty ? 'Habilidades desconocidas' : abilities.join(', ');

  static int _extractId(String url) {
    final match = _pokemonUrlRegex.firstMatch(url);
    if (match == null) return 0;
    return int.tryParse(match.group(1) ?? '') ?? 0;
  }
}

class _TypeMatchups {
  const _TypeMatchups({
    required this.weaknesses,
    required this.resistances,
    required this.immunities,
    required this.strengths,
  });

  final List<String> weaknesses;
  final List<String> resistances;
  final List<String> immunities;
  final List<String> strengths;
}

_TypeMatchups _calculateTypeMatchups(List<String> rawTypes) {
  if (rawTypes.isEmpty) {
    return const _TypeMatchups(
      weaknesses: ['Desconocido'],
      resistances: ['Desconocido'],
      immunities: ['Desconocido'],
      strengths: ['Desconocido'],
    );
  }

  final multipliers = <String, double>{
    for (final type in _allTypes) type: 1.0,
  };

  for (final pokemonType in rawTypes) {
    final chart = _defenseChart[pokemonType];
    if (chart == null) continue;
    chart.forEach((attackingType, multiplier) {
      multipliers[attackingType] =
          (multipliers[attackingType] ?? 1.0) * multiplier;
    });
  }

  final weaknesses = multipliers.entries
      .where((entry) => entry.value > 1.01)
      .map((entry) => _formatApiName(entry.key))
      .toList(growable: false);

  final resistances = multipliers.entries
      .where((entry) => entry.value > 0 && entry.value < 0.99)
      .map((entry) => _formatApiName(entry.key))
      .toList(growable: false);

  final immunities = multipliers.entries
      .where((entry) => entry.value == 0)
      .map((entry) => _formatApiName(entry.key))
      .toList(growable: false);

  final strengths = rawTypes
      .map((type) => _attackStrengthChart[type] ?? const [])
      .expand((list) => list)
      .map(_formatApiName)
      .toSet()
      .toList(growable: false);

  return _TypeMatchups(
    weaknesses: weaknesses.isEmpty ? const ['Desconocido'] : weaknesses,
    resistances: resistances.isEmpty ? const ['Desconocido'] : resistances,
    immunities: immunities.isEmpty ? const ['Ninguna'] : immunities,
    strengths: strengths.isEmpty ? const ['Desconocido'] : strengths,
  );
}
