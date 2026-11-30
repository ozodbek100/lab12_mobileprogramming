import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({required this.people, required this.uuids, required this.count});
  final List<Person> people; // filtered by the search text
  final Set<String> uuids; // ALL favourites, for the star buttons
  final int count; // ALL favourites
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());
  final FavouritesDb _db;
  String _query = '';

  Future<void> load() async {
    final people = _query.isEmpty ? await _db.all() : await _db.search(_query);
    final ids = await _db.uuids();
    final count = await _db.count();
    if (isClosed) return;
    emit(FavouritesLoaded(people: people, uuids: ids, count: count));
  }

  Future<void> search(String text) {
    _query = text.trim();
    return load();
  }

  Future<void> toggle(Person person) async {
    if (await _db.isFavourite(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    await _db.remove(uuid);
    await load();
  }

  Future<void> setNote(String uuid, String note) async {
    final text = note.trim();
    await _db.updateNote(uuid, text.isEmpty ? null : text);
    await load();
  }
}