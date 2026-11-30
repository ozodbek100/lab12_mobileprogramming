import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('fixture parses into 3 people', () {
    final json = jsonDecode(File('test/fixtures/people.json').readAsStringSync())
        as Map<String, dynamic>;
    final page = PeoplePage.fromJson(json);
    expect(page.people.length, 3);
    expect(page.seed, 'lab12');
    expect(page.people.first.postcode, isA<String>());
    expect(page.people.first.latitude, isA<double>());
  });

  test('int postcode and null id.value do not crash', () {
    final person = Person.fromJson({
      'login': {'uuid': 'abc'},
      'name': {'first': 'Ann', 'last': 'Lee'},
      'email': 'ann@example.com',
      'phone': '123',
      'location': {
        'city': 'Oslo',
        'country': 'Norway',
        'postcode': 12345,
        'coordinates': {'latitude': '-69.8246', 'longitude': '134.8719'},
      },
      'nat': 'NO',
      'dob': {'age': 30, 'date': '1996-01-02T03:04:05.000Z'},
      'picture': {'thumbnail': 't', 'large': 'l'},
      'id': {'name': 'FN', 'value': null},
    });
    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, -69.8246);
  });
}