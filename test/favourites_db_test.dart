import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person makePerson(String uuid, String first) => Person(
      uuid: uuid,
      firstName: first,
      lastName: 'Test',
      email: '$first@example.com',
      phone: '123',
      city: 'Oslo',
      country: 'Norway',
      postcode: '0150',
      nat: 'NO',
      age: 30,
      thumbnail: 't',
      picture: 'p',
      birthday: DateTime.utc(1996, 1, 2),
      latitude: 59.9,
      longitude: 10.7,
    );

void main() {
  sqfliteFfiInit();
  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  test('newest first, and the same person twice keeps count at 2', () async {
    await db.add(makePerson('a', 'Ann'), savedAt: DateTime(2026, 1, 1));
    await db.add(makePerson('b', 'Bob'), savedAt: DateTime(2026, 1, 2));
    final all = await db.all();
    expect(all.map((p) => p.uuid).toList(), ['b', 'a']);

    await db.add(makePerson('a', 'Ann'), savedAt: DateTime(2026, 1, 3));
    expect(await db.count(), 2);
  });

  test('after remove, isFavourite is false', () async {
    await db.add(makePerson('a', 'Ann'));
    expect(await db.isFavourite('a'), true);
    await db.remove('a');
    expect(await db.isFavourite('a'), false);
  });
}