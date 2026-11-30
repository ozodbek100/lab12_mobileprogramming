import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import 'person_details_screen.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<FavouritesCubit>().search(''); // clear the filter and reload
  }

  Future<void> _editNote(Person p) async {
    final controller = TextEditingController(text: p.note ?? '');
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Note for ${p.firstName}'),
        content: TextField(controller: controller, autofocus: true, maxLength: 120),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    // Person is immutable: never write p.note = ...
    // The note is saved in the database and the list reloads.
    if (text != null && mounted) {
      context.read<FavouritesCubit>().setNote(p.uuid, text);
    }
  }

  Widget _buildTile(Person p) {
    final hasNote = p.note != null && p.note!.isNotEmpty;
    return Dismissible(
      key: ValueKey(p.uuid),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => context.read<FavouritesCubit>().remove(p.uuid),
      child: ListTile(
        leading: ClipOval(
          child: Image.network(
            p.thumbnail,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) =>
                const SizedBox(width: 48, height: 48, child: Icon(Icons.person)),
          ),
        ),
        title: Text(p.fullName),
        subtitle: Text(
          hasNote ? 'Note: ${p.note}' : '${p.city}, ${p.country} · ${p.nat}',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit_note),
          tooltip: 'Edit note',
          onPressed: () => _editNote(p),
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PersonDetailsScreen(person: p)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by name',
                border: OutlineInputBorder(),
              ),
              onChanged: (t) => context.read<FavouritesCubit>().search(t),
            ),
          ),
          Expanded(
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, state) => switch (state) {
                FavouritesLoading() => const Center(child: CircularProgressIndicator()),
                FavouritesLoaded() => Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text('${state.count} favourites'),
                        ),
                      ),
                      Expanded(
                        child: state.people.isEmpty
                            ? const Center(child: Text('Nothing here yet'))
                            : ListView.builder(
                                itemCount: state.people.length,
                                itemBuilder: (context, i) => _buildTile(state.people[i]),
                              ),
                      ),
                    ],
                  ),
              },
            ),
          ),
        ],
      ),
    );
  }
}