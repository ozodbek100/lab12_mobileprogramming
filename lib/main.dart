import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(PeopleBookApp(settings: SettingsStore(prefs)));
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({super.key, required this.settings});
  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: settings),
        RepositoryProvider(create: (_) => PeopleApi()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (c) => SettingsCubit(c.read<SettingsStore>())),
          BlocProvider(
            create: (c) => PeopleCubit(c.read<PeopleApi>(), c.read<SettingsStore>())..load(),
          ),
        ],
        child: BlocBuilder<SettingsCubit, Settings>(
          builder: (context, s) => MaterialApp(
            title: 'People Book',
            themeMode: s.darkMode ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
            darkTheme: ThemeData(
              colorSchemeSeed: Colors.indigo,
              brightness: Brightness.dark,
              useMaterial3: true,
            ),
            home: const PeopleScreen(),
          ),
        ),
      ),
    );
  }
}