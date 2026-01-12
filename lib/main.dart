import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/data/models/pokemon.dart';
import 'package:pokedex_app/state/pokemon_list_controller.dart';

void main() {
  runApp(const ProviderScope(child: PokedexApp()));
}

class PokedexApp extends StatelessWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokedex',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.redAccent),
        useMaterial3: true,
      ),
      home: const PokemonListPage(),
    );
  }
}

class PokemonListPage extends ConsumerWidget {
  const PokemonListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final baseState = ref.watch(pokemonListControllerProvider);
    final filteredState = ref.watch(filteredPokemonProvider);
    final controller = ref.read(pokemonListControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokedex'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Recargar',
            onPressed: () {
              controller.refreshPokemon();
            },
          )
        ],
      ),
      body: filteredState.when(
        data: (pokemons) {
          final baseIsEmpty = baseState.maybeWhen(
            data: (original) => original.isEmpty,
            orElse: () => false,
          );
          if (baseIsEmpty) {
            return _EmptyView(onRetry: controller.refreshPokemon);
          }

          return RefreshIndicator(
            onRefresh: controller.refreshPokemon,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(
                  child: PokemonFiltersBar(),
                ),
                if (pokemons.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: _NoResultsView(),
                  )
                else
                  PokemonGrid(pokemons: pokemons),
              ],
            ),
          );
        },
        error: (error, _) => _ErrorView(
          message: 'Ocurrio un error al cargar la Pokedex.\n$error',
          onRetry: controller.refreshPokemon,
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class PokemonGrid extends StatelessWidget {
  const PokemonGrid({super.key, required this.pokemons});

  final List<Pokemon> pokemons;

  @override
  Widget build(BuildContext context) {
    const spacing = 12.0;
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width > 1100
        ? 5
        : width > 900
            ? 4
            : width > 600
                ? 3
                : 2;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final pokemon = pokemons[index];
            return PokemonCard(pokemon: pokemon);
          },
          childCount: pokemons.length,
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          childAspectRatio: 0.7,
        ),
      ),
    );
  }
}

class PokemonCard extends StatelessWidget {
  const PokemonCard({super.key, required this.pokemon});

  final Pokemon pokemon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) => FractionallySizedBox(
              heightFactor: 0.95,
              child: PokemonDetailSheet(pokemon: pokemon),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      pokemon.formattedId,
                      style: textTheme.labelSmall
                          ?.copyWith(color: Colors.grey[600]),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      pokemon.generationLabel,
                      style: textTheme.labelSmall,
                      textAlign: TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                pokemon.regionLabel,
                style: textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: pokemon.displayTypes
                    .map(
                      (type) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          type,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Hero(
                  tag: 'pokemon-${pokemon.id}',
                  child: Image.network(
                    pokemon.imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.hide_image),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                pokemon.capitalizedName,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                pokemon.descriptionSnippet,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                pokemon.habitatLabel,
                style: textTheme.labelSmall?.copyWith(color: Colors.grey[600]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'Ubicacion: ${pokemon.primaryLocation}',
                style: textTheme.labelSmall?.copyWith(color: Colors.grey[600]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                pokemon.evolutionStageLabel,
                style: textTheme.labelSmall?.copyWith(color: Colors.grey[600]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                pokemon.evolutionSummary,
                style: textTheme.labelSmall?.copyWith(color: Colors.grey[600]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PokemonFiltersBar extends ConsumerStatefulWidget {
  const PokemonFiltersBar({super.key});

  @override
  ConsumerState<PokemonFiltersBar> createState() =>
      _PokemonFiltersBarState();
}

class _PokemonFiltersBarState
    extends ConsumerState<PokemonFiltersBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final filters = ref.read(pokemonSearchFiltersProvider);
    _controller = TextEditingController(text: filters.query);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(pokemonSearchFiltersProvider);
    final notifier = ref.read(pokemonSearchFiltersProvider.notifier);

    if (_controller.text != filters.query) {
      _controller.value = _controller.value.copyWith(
        text: filters.query,
        selection: TextSelection.collapsed(
          offset: filters.query.length,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Card(
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                onChanged: notifier.updateQuery,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Buscar por nombre o numero',
                  suffixIcon: filters.query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          tooltip: 'Limpiar busqueda',
                          onPressed: () {
                            _controller.clear();
                            notifier.updateQuery('');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 720;
                  final dropdownWidth =
                      isWide ? 280.0 : double.infinity;
                  final dropdowns = [
                    _FilterDropdown(
                      label: 'Region',
                      value: filters.region,
                      options: kPokemonRegionOptions,
                      onChanged: notifier.updateRegion,
                      maxWidth: dropdownWidth,
                    ),
                    _FilterDropdown(
                      label: 'Generacion',
                      value: filters.generation,
                      options: kPokemonGenerationOptions,
                      onChanged: notifier.updateGeneration,
                      maxWidth: dropdownWidth,
                    ),
                    _FilterDropdown(
                      label: 'Tipo',
                      value: filters.type,
                      options: kPokemonTypeOptions,
                      onChanged: notifier.updateType,
                      maxWidth: dropdownWidth,
                    ),
                    _SortDropdown(
                      value: filters.sortOption,
                      onChanged: notifier.updateSort,
                      maxWidth: dropdownWidth,
                    ),
                  ];

                  if (isWide) {
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: dropdowns,
                    );
                  }

                  return Column(
                    children: [
                      for (final dropdown in dropdowns) ...[
                        dropdown,
                        const SizedBox(height: 12),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: notifier.reset,
                  icon: const Icon(Icons.filter_alt_off),
                  label: const Text('Limpiar filtros'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    required this.maxWidth,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String?> onChanged;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final effectiveValue =
        options.contains(value) ? value : options.first;

    final dropdown = DropdownButtonFormField<String>(
        key: ValueKey('$label-$effectiveValue'),
        initialValue: effectiveValue,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        items: options
            .map(
              (option) => DropdownMenuItem<String>(
                value: option,
                child: Text(option),
              ),
            )
            .toList(),
        onChanged: onChanged,
      );

    if (maxWidth.isFinite) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: dropdown,
      );
    }

    return SizedBox(
      width: double.infinity,
      child: dropdown,
    );
  }
}

class _SortDropdown extends StatelessWidget {
  const _SortDropdown({
    required this.value,
    required this.onChanged,
    required this.maxWidth,
  });

  final PokemonSortOption value;
  final ValueChanged<PokemonSortOption?> onChanged;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final dropdown = DropdownButtonFormField<PokemonSortOption>(
        key: ValueKey('sort-${value.name}'),
        initialValue: value,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: 'Ordenar por',
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        items: PokemonSortOption.values
            .map(
              (option) => DropdownMenuItem<PokemonSortOption>(
                value: option,
                child: Text(kPokemonSortLabels[option]!),
              ),
            )
            .toList(),
        onChanged: onChanged,
      );

    if (maxWidth.isFinite) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: dropdown,
      );
    }

    return SizedBox(
      width: double.infinity,
      child: dropdown,
    );
  }
}

class PokemonDetailSheet extends StatelessWidget {
  const PokemonDetailSheet({required this.pokemon, super.key});

  final Pokemon pokemon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 48,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pokemon.capitalizedName,
                              style: textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${pokemon.formattedId} · ${pokemon.generationLabel}',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: pokemon.displayTypes
                                  .map(
                                    (type) => Chip(
                                      label: Text(type),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Hero(
                        tag: 'pokemon-${pokemon.id}',
                        child: Image.network(
                          pokemon.imageUrl,
                          width: 120,
                          height: 120,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.hide_image, size: 80),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    pokemon.descriptionSnippet,
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  PokemonAttributesSection(pokemon: pokemon),
                  const SizedBox(height: 16),
                  PokemonStatsSection(stats: pokemon.stats),
                  const SizedBox(height: 16),
                  PokemonMatchupsSection(
                    weaknesses: pokemon.weaknesses,
                    resistances: pokemon.resistances,
                    immunities: pokemon.immunities,
                    strengths: pokemon.strengths,
                  ),
                  const SizedBox(height: 16),
                  PokemonLocationsSection(locations: pokemon.gameLocations),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PokemonAttributesSection extends StatelessWidget {
  const PokemonAttributesSection({required this.pokemon, super.key});

  final Pokemon pokemon;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _AttributeTile(
        label: 'Altura',
        value: pokemon.heightLabel,
        icon: Icons.height,
      ),
      _AttributeTile(
        label: 'Peso',
        value: pokemon.weightLabel,
        icon: Icons.fitness_center,
      ),
      _AttributeTile(
        label: 'Habitat',
        value: pokemon.habitatLabel,
        icon: Icons.nature_people,
      ),
      _AttributeTile(
        label: 'Habilidades',
        value: pokemon.abilitiesLabel,
        icon: Icons.bolt,
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: tiles,
        ),
      ),
    );
  }
}

class PokemonStatsSection extends StatelessWidget {
  const PokemonStatsSection({required this.stats, super.key});

  final List<PokemonStat> stats;

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No tenemos stats registrados para este Pokemon.'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Atributos base',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...stats.map(
              (stat) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(stat.name),
                        Text(stat.baseValue.toString()),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: stat.ratio,
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PokemonMatchupsSection extends StatelessWidget {
  const PokemonMatchupsSection({
    required this.weaknesses,
    required this.resistances,
    required this.immunities,
    required this.strengths,
    super.key,
  });

  final List<String> weaknesses;
  final List<String> resistances;
  final List<String> immunities;
  final List<String> strengths;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fortalezas y debilidades',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _MatchupCategory(title: 'Debilidades', values: weaknesses),
            _MatchupCategory(title: 'Fortalezas defensivas', values: resistances),
            _MatchupCategory(title: 'Inmunidades', values: immunities),
            _MatchupCategory(title: 'Fortalezas ofensivas', values: strengths),
          ],
        ),
      ),
    );
  }
}

class PokemonLocationsSection extends StatelessWidget {
  const PokemonLocationsSection({required this.locations, super.key});

  final List<PokemonGameLocation> locations;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Juegos y ubicaciones',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (locations.isEmpty)
              const Text('No tenemos datos de aparicion para este Pokemon.')
            else
              SizedBox(
                height: 200,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: locations.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final location = locations[index];
                    return _LocationCard(location: location);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AttributeTile extends StatelessWidget {
  const _AttributeTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      width: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchupCategory extends StatelessWidget {
  const _MatchupCategory({
    required this.title,
    required this.values,
  });

  final String title;
  final List<String> values;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: values
                .map(
                  (value) => Chip(
                    label: Text(value),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.location});

  final PokemonGameLocation location;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: Image.network(
                location.mapImageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey[200],
                  child: const Center(child: Icon(Icons.map)),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  location.game,
                  style: textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  location.location,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  location.formattedMethod,
                  style: textTheme.labelSmall,
                ),
                Text(
                  location.formattedChance,
                  style: textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                onRetry();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            )
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('No encontramos ningun Pokemon.'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              onRetry();
            },
            child: const Text('Volver a intentar'),
          )
        ],
      ),
    );
  }
}

class _NoResultsView extends ConsumerWidget {
  const _NoResultsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(pokemonSearchFiltersProvider.notifier);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'No encontramos coincidencias para esos filtros.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: notifier.reset,
            icon: const Icon(Icons.filter_alt_off),
            label: const Text('Limpiar filtros'),
          )
        ],
      ),
    );
  }
}
