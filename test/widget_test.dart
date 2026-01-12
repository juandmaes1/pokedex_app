import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/data/models/pokemon.dart';
import 'package:pokedex_app/main.dart';
import 'package:pokedex_app/state/pokemon_list_controller.dart';
import 'package:pokedex_app/data/repositories/pokemon_repository.dart';

void main() {
  testWidgets('renderiza el titulo y la lista de Pokemon', (tester) async {
    const samplePokemons = [
      Pokemon(
        id: 1,
        name: 'bulbasaur',
        url: 'https://pokeapi.co/api/v2/pokemon/1/',
        types: ['Grass', 'Poison'],
        generation: 'Generacion I',
        region: 'Kanto',
        description: 'Se nutre con luz solar.',
        habitat: 'Pradera',
        locations: ['Ruta 2'],
        evolutions: ['Bulbasaur', 'Ivysaur', 'Venusaur'],
        evolutionStage: 1,
        height: 7,
        weight: 69,
        abilities: ['Overgrow'],
        stats: [
          PokemonStat(name: 'HP', baseValue: 45, effort: 0),
          PokemonStat(name: 'Ataque', baseValue: 49, effort: 0),
        ],
        strengths: ['Water'],
        weaknesses: ['Fire'],
        resistances: ['Water'],
        immunities: ['Ninguna'],
        gameLocations: [
          PokemonGameLocation(
            game: 'Rojo Fuego',
            location: 'Ruta 2',
            method: 'Hierba',
            chance: 30,
            slug: 'kanto-route-2',
          ),
        ],
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pokemonRepositoryProvider.overrideWithValue(
            _FakePokemonRepository(samplePokemons),
          ),
        ],
        child: const PokedexApp(),
      ),
    );

    expect(find.text('Pokedex'), findsOneWidget);

    // Espera a que el controlador termine de cargar los datos simulados.
    await tester.pumpAndSettle();

    expect(find.text('Bulbasaur'), findsOneWidget);
  });
}

class _FakePokemonRepository implements PokemonRepository {
  const _FakePokemonRepository(this._pokemons);

  final List<Pokemon> _pokemons;

  @override
  Future<List<Pokemon>> getPokemonList({
    int limit = 151,
    int offset = 0,
  }) async {
    return _pokemons;
  }
}
