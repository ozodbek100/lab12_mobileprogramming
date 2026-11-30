import 'package:flutter/material.dart';
import '../models/person.dart';
import '../screens/person_details_screen.dart';
import 'favourite_button.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({super.key, required this.person});
  final Person person;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => const SizedBox(
            width: 48,
            height: 48,
            child: Icon(Icons.person, size: 32),
          ),
        ),
      ),
      title: Text(person.fullName),
      subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
      trailing: FavouriteButton(person: person), // new in Part 5
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PersonDetailsScreen(person: person)),
      ),
    );
  }
}