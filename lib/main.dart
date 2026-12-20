import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'services/favourites_store.dart';
import 'services/player_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final favourites = FavouritesStore();
  await favourites.load();
  runApp(DreamojiApp(favourites: favourites));
}

class DreamojiApp extends StatelessWidget {
  const DreamojiApp({super.key, required this.favourites});

  final FavouritesStore favourites;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PlayerController()),
        ChangeNotifierProvider<FavouritesStore>.value(value: favourites),
      ],
      child: MaterialApp(
        title: 'Dreamoji Play',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const HomeScreen(),
      ),
    );
  }
}
