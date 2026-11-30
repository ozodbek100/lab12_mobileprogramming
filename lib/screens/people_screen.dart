import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/person_tile.dart';
import 'favourites_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, Settings>(
      // reload the list only when page size or nationalities change
      // (dark mode must not reload it)
      listenWhen: (p, c) =>
          p.pageSize != c.pageSize ||
          !listEquals(p.nationalities, c.nationalities),
      listener: (context, _) => context.read<PeopleCubit>().load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('People Book'),
          actions: [
            IconButton(
              icon: const Icon(Icons.star),
              tooltip: 'Favourites',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavouritesScreen()),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: 'Settings',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
          ],
        ),
        body: BlocBuilder<PeopleCubit, PeopleState>(
          builder: (context, state) => switch (state) {
            PeopleLoading() => const Center(child: CircularProgressIndicator()),
            PeopleError(:final message) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.read<PeopleCubit>().load(), // same seed
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            PeopleLoaded() => _PeopleList(state: state),
          },
        ),
      ),
    );
  }
}

class _PeopleList extends StatelessWidget {
  const _PeopleList({required this.state});
  final PeopleLoaded state;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<PeopleCubit>().refresh(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: state.people.length + 1,
        itemBuilder: (context, i) {
          if (i < state.people.length) return PersonTile(person: state.people[i]);
          return Padding(
            padding: const EdgeInsets.all(16),
            child: state.loadingMore
                ? const Center(child: CircularProgressIndicator())
                : OutlinedButton(
                    onPressed: () => context.read<PeopleCubit>().loadMore(),
                    child: Text('Load more (${state.people.length} shown)'),
                  ),
          );
        },
      ),
    );
  }
}