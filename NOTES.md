Part 1 – Setup and first request

1. Run peek.dart twice with the seed. Are the three people the same? Remove the seed and run twice more. What changed, and why does a seed matter for paging and tests?

With seed=lab12 the same three people came back both times. Without a seed every run gave different people. A seed makes the random generator start from the same point, so the result is repeatable. For paging this means page 2 with the same seed always continues page 1; without a seed, page 2 would be a new random set that has nothing to do with page 1. For tests it means the data is predictable.

2. In people.json: an object nested two levels deep, a number sent as a string, a unique id.

Nested two levels deep: location.coordinates (inside results[i], then location, then coordinates).
Number sent as a string: location.coordinates.latitude and longitude (for example "-69.8246").
Unique id: login.uuid.

3. results=20 with nat=us,gb,nl: runtimeType of every postcode.

I saw both String and int. (TODO: write which nationalities gave which type, for example GB/NL = String, US = int.) One field with two types is why the model uses postcode.toString().

4. Does gender=female work together with a seed?

TODO: write what you saw (are all people female? are they the same people on every run?).

5. info has no total. What does that mean for a Load more button?

The app cannot know how many people exist or which page is the last one. So Load more must always stay available and simply request the next page; it can never be hidden because "everything is loaded".

Part 2 – Models and API

1. coordinates.latitude arrives as "-69.8246". What happens with as double? What is the right call?

as double throws a TypeError at runtime because the value is a String, not a number. The right call is double.parse('${coordinates['latitude']}'), which converts the text to a double (and also works if a number is sent).

2. The response contains login.password and hashes. Why is ignoring every key you do not need the right default?

Because the model only reads the keys it needs. Extra or changing fields can then never break parsing, and sensitive data (password, hashes) never enters the app, the UI, or the database by accident. Asking for fewer fields with inc also makes the response smaller.

Part 3 – Cubit and list screen

1. Retry keeps the seed and pull to refresh changes it. Why is each right?

Retry means "the last request failed, try the same thing again", so the user expects the same list. Pull to refresh means "show me something new", and a new seed gives a new set of people. If refresh kept the seed, nothing would change.

2. Lab 11 needed a second request for details and this lab does not. What explains the difference?

In Lab 11 the list returned short records and a separate endpoint returned the full details by id. randomuser.me returns everything about a person already in the list response (and it has no endpoint to fetch one person by id), so the Person object is passed to the details screen directly.

Part 4 – shared_preferences

1. Belongs in shared_preferences or not?

Item	Belongs?	Reason
The theme	Yes	One small bool, needed at startup
A login token	No	Preferences are not encrypted; a token needs secure storage
500 favourite people	No	Many structured records; need sorting, searching, counting, so SQLite
The last seed	Yes	One small string setting

2. Misspell the key in one getter only. Does the compiler complain? What does the user see?

No, the compiler does not complain, because a key is just a string. The getter reads a key that was never written, gets null, and returns the default. The user sees a setting that "does not save" after restart, even though the write worked. That is why keys are constants.

3. Device Explorer: where are the values stored, what format, what do the keys look like?

File: data/data/com.example.people_book/shared_prefs/FlutterSharedPreferences.xml (TODO: check the package name on your emulator). The format is XML, and every key has the prefix flutter., for example flutter.page_size and flutter.dark_mode.

4. Uninstall and install again. What happened to the settings?

They were gone. Preferences are stored in the app's private data, which Android deletes when the app is uninstalled, so the app started with the defaults and a new seed.

Part 5 – SQLite

T16 – How I stored the birthday

As an INTEGER with birthday.millisecondsSinceEpoch (UTC). SQLite has no DateTime type, integers sort and compare correctly, and converting back is one line with DateTime.fromMillisecondsSinceEpoch(value, isUtc: true). Latitude and longitude are REAL. id_value is TEXT without NOT NULL because some nationalities send null.

1. Search written with string interpolation, searching for O'Brien. What happens, and what does whereArgs do differently?

The apostrophe closes the SQL string early, so the query becomes invalid and the database throws a syntax error. A crafted input could even change the meaning of the query (SQL injection). With whereArgs the value is sent separately from the SQL text and is always treated as data, so O'Brien works and cannot change the query.

2. After T16 the app fails with no such column. Why? Two ways to fix it, and which is acceptable for real users?

The database file on the phone was created by the old CREATE TABLE. onCreate runs only when the file does not exist, so the table never got the new columns, and the insert mentions columns that are not there. Fixes: (1) uninstall the app so the file is deleted and recreated; (2) raise the version and add onUpgrade with ALTER TABLE ... ADD COLUMN. For real users only the second is acceptable, because uninstalling deletes all their saved favourites.

3. Why does the table store the whole person and not only the uuid?

The API cannot return one person by id, and the favourites screen must work offline. With only the uuid there would be nothing to show: no name, photo, city or email.

4. App Inspection: SELECT nat, COUNT(*) FROM favourites GROUP BY nat

TODO: paste your real result, for example:

nat | COUNT(*)
GB  | 1
FR  | 1
Checkpoint questions

1. Trace one person from the HTTP response to a favourites row, and back onto the screen after a restart with no network.

randomuser.me answers with JSON text (String): response.body in PeopleApi._get (lib/data/people_api.dart).
jsonDecode turns it into a Map<String, dynamic> (same file).
PeoplePage.fromJson and Person.fromJson flatten it into a Person object (lib/models/people_page.dart, lib/models/person.dart).
PeopleCubit puts the list into a PeopleLoaded state (lib/cubit/people_cubit.dart), and PersonTile draws it.
The user taps the star: FavouritesCubit.toggle calls FavouritesDb.add (lib/cubit/favourites_cubit.dart, lib/data/favourites_db.dart).
Person.toMap makes a flat Map<String, Object?> row; insert stores it in the favourites table (SQLite file people_book.db).
After a restart with no network: query returns row maps, Person.fromMap rebuilds Person objects, FavouritesCubit.load emits FavouritesLoaded, and FavouritesScreen draws the list.

2. Three places for data: one thing kept there, and why it does not belong in the other two.

Network (randomuser.me): fresh random people. Not in preferences or SQLite because they are not owned by the user and change on every new seed.
shared_preferences: theme, page size, nationalities and seed. Not in SQLite because they are a few simple key/value settings that are read synchronously at startup; the network cannot store anything (the API is read-only).
SQLite: the favourite people. Not in preferences because there can be many structured records that need sorting, searching and counting; not on the network because randomuser.me cannot store them or return one person by id.

3. What do seed and page do together, and why does the app save the seed?

Together they identify one fixed list: the same seed with page 1, 2, 3 gives consecutive parts of the same sequence. The app saves the seed so the user sees the same people after a restart, and so Load more continues the same list instead of starting a different one.

4. When does onCreate run and when does onUpgrade run? What does a user lose if the fix is to reinstall?

onCreate runs only when the database file does not exist yet (a new install). onUpgrade runs when the file exists with a lower version than the version in the code. If the fix for a schema change is to reinstall the app, the user loses all their saved favourites and notes.

5. Why must every value go through ?, and why are preference keys constants? What bug does each rule prevent?

? arguments prevent SQL injection and syntax errors caused by characters like ' in the data. Constant keys prevent the typo bug where the getter and setter use different strings, which silently returns the default value and makes a setting look unsaved.