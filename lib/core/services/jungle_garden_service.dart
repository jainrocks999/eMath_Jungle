import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Something the child can place in My Jungle.
class JungleItem {
  const JungleItem({
    required this.id,
    required this.art,
    required this.price,
    this.friendOf,
    this.scale = 1,
  });

  final String id;

  /// File name in `assets/jungle/art`, without the extension.
  final String art;

  /// Seeds it costs. Taking it out again gives them back.
  final int price;

  /// Animals only move in once the child has finished this job.
  final String? friendOf;

  /// Size compared with the other items.
  final double scale;
}

/// The child's own jungle: which item stands on which spot.
class JungleGardenService {
  JungleGardenService._();

  static final JungleGardenService instance = JungleGardenService._();

  static const _plantedKey = 'my_jungle_planted_v1';

  static const List<JungleItem> catalog = [
    JungleItem(id: 'sprout', art: 'sprout', price: 1, scale: 0.6),
    JungleItem(id: 'fern', art: 'fern', price: 2, scale: 0.8),
    JungleItem(id: 'flower_pink', art: 'flower_pink', price: 2, scale: 0.75),
    JungleItem(id: 'flower_blue', art: 'flower_blue', price: 2, scale: 0.75),
    JungleItem(id: 'mushroom', art: 'mushroom', price: 3, scale: 0.6),
    JungleItem(id: 'rock', art: 'rock', price: 3, scale: 0.7),
    JungleItem(id: 'bamboo', art: 'bamboo', price: 4, scale: 1.1),
    JungleItem(id: 'palm', art: 'palm', price: 5, scale: 1.25),
    JungleItem(id: 'big_tree', art: 'big_tree', price: 6, scale: 1.3),
    JungleItem(id: 'pond', art: 'pond', price: 6, scale: 1.1),
    JungleItem(id: 'tent', art: 'tent', price: 8, scale: 1.05),
    JungleItem(
        id: 'frog', art: 'frog', price: 4, friendOf: 'find_correct_number'),
    JungleItem(
        id: 'toucan', art: 'toucan', price: 4, friendOf: 'count_objects'),
    JungleItem(id: 'bird', art: 'bird', price: 4, friendOf: 'match_numbers'),
    JungleItem(id: 'ant', art: 'ant', price: 4, friendOf: 'sequencing'),
    JungleItem(
        id: 'butterfly', art: 'butterfly', price: 4, friendOf: 'multiplication'),
    JungleItem(
        id: 'firefly', art: 'firefly', price: 4, friendOf: 'learn_numbers'),
    JungleItem(id: 'monkey', art: 'monkey', price: 6, friendOf: 'division'),
    JungleItem(id: 'sloth', art: 'sloth', price: 6, friendOf: 'subtraction'),
    JungleItem(id: 'owl', art: 'owl', price: 6, friendOf: 'mini_quiz'),
    JungleItem(id: 'tiger', art: 'tiger', price: 8, friendOf: 'addition'),
    JungleItem(id: 'gorilla', art: 'gorilla', price: 8, friendOf: 'patterns'),
    JungleItem(id: 'buddy', art: 'buddy', price: 10, friendOf: 'trace_numbers'),
  ];

  static JungleItem? itemById(String id) {
    final lookup = id == 'gaju' ? 'buddy' : id;
    for (final item in catalog) {
      if (item.id == lookup) return item;
    }
    return null;
  }

  /// Spot number → item id.
  Future<Map<int, String>> loadPlanted() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_plantedKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final planted = <int, String>{};
      for (final entry in decoded.entries) {
        final spot = int.tryParse('${entry.key}');
        final id = entry.value;
        if (spot != null && id is String && itemById(id) != null) {
          planted[spot] = id;
        }
      }
      return planted;
    } on FormatException {
      return {};
    }
  }

  Future<void> savePlanted(Map<int, String> planted) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _plantedKey,
      jsonEncode({for (final e in planted.entries) '${e.key}': e.value}),
    );
  }

  static int seedsSpent(Map<int, String> planted) => planted.values
      .fold(0, (sum, id) => sum + (itemById(id)?.price ?? 0));
}
