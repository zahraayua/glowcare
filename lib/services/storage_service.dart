import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/glow_models.dart';

/// Penyimpanan lokal (SharedPreferences) per username.
class StorageService {
  // ---------- Riwayat analisis kulit ----------
  static Future<List<AnalysisRecord>> getHistory(String user) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('history_$user') ?? <String>[];
    final result = <AnalysisRecord>[];
    for (final item in raw) {
      try {
        result.add(
          AnalysisRecord.fromJson(jsonDecode(item) as Map<String, dynamic>),
        );
      } catch (_) {
        // data rusak dilewati
      }
    }
    // terbaru di atas
    return result.reversed.toList();
  }

  static Future<AnalysisRecord?> getLatestAnalysis(String user) async {
    final history = await getHistory(user);
    return history.isEmpty ? null : history.first;
  }

  static Future<void> addAnalysis(String user, AnalysisRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('history_$user') ?? <String>[];
    raw.add(jsonEncode(record.toJson()));
    await prefs.setStringList('history_$user', raw);
  }

  static Future<void> clearHistory(String user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('history_$user');
  }

  // ---------- Checklist rutinitas harian ----------
  static Future<Set<String>> getRoutineDone(String user, String day) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList('routine_${user}_$day') ?? <String>[]).toSet();
  }

  static Future<void> setRoutineDone(
    String user,
    String day,
    Set<String> done,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('routine_${user}_$day', done.toList());
  }

  // ---------- Janji konsultasi ----------
  static Future<List<Booking>> getBookings(String user) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('bookings_$user') ?? <String>[];
    final result = <Booking>[];
    for (final item in raw) {
      try {
        result.add(Booking.fromJson(jsonDecode(item) as Map<String, dynamic>));
      } catch (_) {
        // data rusak dilewati
      }
    }
    result.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return result;
  }

  static Future<void> addBooking(String user, Booking booking) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('bookings_$user') ?? <String>[];
    raw.add(jsonEncode(booking.toJson()));
    await prefs.setStringList('bookings_$user', raw);
  }

  static Future<void> removeBooking(String user, String id) async {
    final all = await getBookings(user);
    all.removeWhere((b) => b.id == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'bookings_$user',
      all.map((b) => jsonEncode(b.toJson())).toList(),
    );
  }
}
