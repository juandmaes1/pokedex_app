import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/data/api/pokemon_api.dart';
import 'package:pokedex_app/data/models/pokemon.dart';
import 'package:pokedex_app/data/repositories/pokemon_repository.dart';

final pokemonApiProvider = Provider<PokemonApi>((ref) => PokemonApi());

final pokemonRepositoryProvider = Provider<PokemonRepository>((ref) {
  final api = ref.watch(pokemonApiProvider);
  return PokemonRepository(api);
});

final pokemonListControllerProvider =
    AsyncNotifierProvider<PokemonListController, List<Pokemon>>(
  PokemonListController.new,
);

class PokemonListController extends AsyncNotifier<List<Pokemon>> {
  PokemonRepository get _repository =>
      ref.watch(pokemonRepositoryProvider);

  @override
  Future<List<Pokemon>> build() async {
    return _loadKalosPokemon();
  }

  Future<void> refreshPokemon() async {
    state = const AsyncLoading<List<Pokemon>>();
    state = await AsyncValue.guard(_loadKalosPokemon);
  }

  Future<List<Pokemon>> _loadKalosPokemon() {
    return _repository.getPokemonList(
      limit: PokemonRepository.kalosDexCount,
    );
  }
}

const String kAllRegionsLabel = 'Todos';
const String kAllGenerationsLabel = 'Todas';
const String kAllTypesLabel = 'Todos';

const List<String> kPokemonRegionOptions = [
  kAllRegionsLabel,
  'Kanto',
  'Johto',
  'Hoenn',
  'Sinnoh',
  'Teselia',
  'Kalos',
];

const List<String> kPokemonGenerationOptions = [
  kAllGenerationsLabel,
  'Generacion I',
  'Generacion II',
  'Generacion III',
  'Generacion IV',
  'Generacion V',
  'Generacion VI',
];

const List<String> kPokemonTypeOptions = [
  kAllTypesLabel,
  'Normal',
  'Fire',
  'Water',
  'Grass',
  'Electric',
  'Ice',
  'Fighting',
  'Poison',
  'Ground',
  'Flying',
  'Psychic',
  'Bug',
  'Rock',
  'Ghost',
  'Dragon',
  'Dark',
  'Steel',
  'Fairy',
  'Unknown',
];

enum PokemonSortOption { numero, tipo, evolucion }

const Map<PokemonSortOption, String> kPokemonSortLabels = {
  PokemonSortOption.numero: 'Numero en Pokedex',
  PokemonSortOption.tipo: 'Tipo',
  PokemonSortOption.evolucion: 'Evoluciones',
};

class PokemonSearchFilters {
  const PokemonSearchFilters({
    this.query = '',
    this.region = kAllRegionsLabel,
    this.generation = kAllGenerationsLabel,
    this.type = kAllTypesLabel,
    this.sortOption = PokemonSortOption.numero,
  });

  final String query;
  final String region;
  final String generation;
  final String type;
  final PokemonSortOption sortOption;

  PokemonSearchFilters copyWith({
    String? query,
    String? region,
    String? generation,
    String? type,
    PokemonSortOption? sortOption,
  }) {
    return PokemonSearchFilters(
      query: query ?? this.query,
      region: region ?? this.region,
      generation: generation ?? this.generation,
      type: type ?? this.type,
      sortOption: sortOption ?? this.sortOption,
    );
  }

  static const PokemonSearchFilters defaults = PokemonSearchFilters();
}

class PokemonSearchFiltersNotifier
    extends Notifier<PokemonSearchFilters> {
  @override
  PokemonSearchFilters build() {
    return PokemonSearchFilters.defaults;
  }

  void updateQuery(String query) {
    state = state.copyWith(query: query.trim());
  }

  void updateRegion(String? region) {
    state = state.copyWith(region: region ?? kAllRegionsLabel);
  }

  void updateGeneration(String? generation) {
    state =
        state.copyWith(generation: generation ?? kAllGenerationsLabel);
  }

  void updateType(String? type) {
    state = state.copyWith(type: type ?? kAllTypesLabel);
  }

  void updateSort(PokemonSortOption? option) {
    state = state.copyWith(sortOption: option ?? PokemonSortOption.numero);
  }

  void reset() {
    state = PokemonSearchFilters.defaults;
  }
}

final pokemonSearchFiltersProvider =
    NotifierProvider<PokemonSearchFiltersNotifier, PokemonSearchFilters>(
  PokemonSearchFiltersNotifier.new,
);

final filteredPokemonProvider =
    Provider<AsyncValue<List<Pokemon>>>((ref) {
  final filters = ref.watch(pokemonSearchFiltersProvider);
  final dataState = ref.watch(pokemonListControllerProvider);
  return dataState.whenData(
    (pokemons) => _applyFilters(pokemons, filters),
  );
});

List<Pokemon> _applyFilters(
  List<Pokemon> pokemons,
  PokemonSearchFilters filters,
) {
  final query = filters.query.toLowerCase();
  final region = filters.region.toLowerCase();
  final generation = filters.generation.toLowerCase();
  final type = filters.type.toLowerCase();

  final filtered = pokemons.where((pokemon) {
    final matchesQuery = query.isEmpty ||
        pokemon.capitalizedName.toLowerCase().contains(query) ||
        pokemon.formattedId.toLowerCase().contains(query);

    final matchesRegion = filters.region == kAllRegionsLabel ||
        pokemon.region.toLowerCase() == region;

    final matchesGeneration = filters.generation == kAllGenerationsLabel ||
        pokemon.generation.toLowerCase() == generation;

    final matchesType = filters.type == kAllTypesLabel ||
        pokemon.displayTypes.any(
          (pokemonType) => pokemonType.toLowerCase() == type,
        );

    return matchesQuery && matchesRegion && matchesGeneration && matchesType;
  }).toList();

  switch (filters.sortOption) {
    case PokemonSortOption.numero:
      filtered.sort((a, b) => a.id.compareTo(b.id));
      break;
    case PokemonSortOption.tipo:
      filtered.sort((a, b) {
        final typeComparison =
            a.primaryType.compareTo(b.primaryType);
        if (typeComparison != 0) {
          return typeComparison;
        }
        return a.id.compareTo(b.id);
      });
      break;
    case PokemonSortOption.evolucion:
      filtered.sort((a, b) {
        final stageComparison =
            a.evolutionStage.compareTo(b.evolutionStage);
        if (stageComparison != 0) {
          return stageComparison;
        }
        return a.id.compareTo(b.id);
      });
      break;
  }

  return filtered;
}
