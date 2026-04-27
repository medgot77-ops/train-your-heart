import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/run.dart';
import '../models/user_profile.dart';

class StorageService {
  static const _kProfile = 'profile';
  static const _kRuns = 'runs';
  static const _kLoggedIn = 'loggedIn';

  Future<UserProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kProfile);
    if (raw == null) return null;
    return UserProfile.fromJson(json.decode(raw) as Map<String, dynamic>);
  }

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfile, json.encode(profile.toJson()));
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kLoggedIn) ?? false;
  }

  Future<void> setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLoggedIn, value);
  }

  Future<List<Run>> loadRuns() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kRuns) ?? [];
    return list
        .map((s) => Run.fromJson(json.decode(s) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
  }

  Future<void> addRun(Run run) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kRuns) ?? [];
    list.add(json.encode(run.toJson()));
    await prefs.setStringList(_kRuns, list);
  }

  Future<double> todaysDistanceKm() async {
    final runs = await loadRuns();
    final now = DateTime.now();
    double total = 0;
    for (final r in runs) {
      if (r.startTime.year == now.year &&
          r.startTime.month == now.month &&
          r.startTime.day == now.day) {
        total += r.distanceKm;
      }
    }
    return total;
  }
}
