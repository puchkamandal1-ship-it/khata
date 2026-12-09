import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/khata.dart';

/// Saara khata phone me hi save hota hai (bina login, bina internet).
class KhataStore {
  static const _key = 'khata_v1';
  static const _flippedKey = 'khata_sign_flipped_v2';

  static Future<List<Person>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final people = <Person>[];
      for (final item in decoded) {
        if (item is Map) {
          people.add(Person.fromJson(item.cast<String, dynamic>()));
        }
      }
      // v1.0.0 me Diya/Liya ka sign ulta tha. Ek baar saari purani
      // entries ka sign flip karke naye matlab me badal do, phir save.
      final alreadyFlipped = prefs.getBool(_flippedKey) ?? false;
      if (!alreadyFlipped && people.isNotEmpty) {
        final fixed = flipAllSigns(people);
        await prefs.setBool(_flippedKey, true);
        await save(fixed);
        return fixed;
      }
      return people;
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(List<Person> people) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(people.map((p) => p.toJson()).toList());
      await prefs.setString(_key, encoded);
    } catch (_) {}
  }
}
