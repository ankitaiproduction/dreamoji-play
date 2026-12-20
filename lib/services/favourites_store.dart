import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Favourites are song ids, saved on the phone with SharedPreferences.
class FavouritesStore extends ChangeNotifier {
  static const String _key = 'dreamoji_favourite_ids';

  final Set<int> _ids = <int>{};

  bool contains(int id) => _ids.contains(id);

  int get count => _ids.length;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? <String>[];
    _ids
      ..clear()
      ..addAll(raw.map(int.tryParse).whereType<int>());
    notifyListeners();
  }

  Future<bool> toggle(int id) async {
    final nowFavourite = !_ids.contains(id);
    if (nowFavourite) {
      _ids.add(id);
    } else {
      _ids.remove(id);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _ids.map((e) => e.toString()).toList());
    return nowFavourite;
  }
}
