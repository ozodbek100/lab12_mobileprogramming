import 'package:flutter/material.dart';
import '../models/person.dart';
import '../widgets/favourite_button.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({super.key, required this.person});
  final Person person;

  @override
  Widget build(BuildContext context) {
    final date = person.birthday.toIso8601String().substring(0, 10);
    return Scaffold(
      appBar: AppBar(
  title: Text(person.fullName),
  actions: [FavouriteButton(person: person)],
),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipOval(
              child: Image.network(
                person.picture,
                width: 160,
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) =>
                    const SizedBox(width: 160, height: 160, child: Icon(Icons.person, size: 100)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _row(Icons.email, person.email),
          _row(Icons.phone, person.phone),
          _row(Icons.home, '${person.city}, ${person.country} ${person.postcode}'),
          _row(Icons.cake, '$date (age ${person.age})'),
          _row(Icons.place, '${person.latitude}, ${person.longitude}'),
          if (person.note != null) _row(Icons.edit_note, person.note!),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String text) =>
      ListTile(leading: Icon(icon), title: Text(text), dense: true);
}