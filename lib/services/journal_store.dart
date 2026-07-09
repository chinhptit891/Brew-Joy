import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/journal_entry.dart';

/// Local persistence for journal entries, backed by `shared_preferences`.
///
/// Exposes a broadcast [stream] so every screen subscribed to it rebuilds
/// whenever an entry is added — giving live cross-screen updates without a
/// network or a full DB.
class JournalStore {
  JournalStore._();

  static final JournalStore instance = JournalStore._();

  static const String _key = 'journal_entries_v1';

  List<JournalEntry> _entries = const [];
  bool _loaded = false;

  final StreamController<List<JournalEntry>> _controller =
      StreamController<List<JournalEntry>>.broadcast();

  /// Emits the full entry list every time it changes.
  Stream<List<JournalEntry>> get stream => _controller.stream;

  /// Load the persisted list (idempotent). Call once at app start.
  Future<List<JournalEntry>> load() async {
    if (_loaded) return _entries;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      _entries = const [];
    } else {
      final list = jsonDecode(raw) as List<dynamic>;
      _entries = list
          .map((e) => JournalEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      _entries.sort((a, b) => b.date.compareTo(a.date));
    }
    _loaded = true;
    return _entries;
  }

  List<JournalEntry> get all => _entries;

  /// Entries recorded today (local time), newest first.
  List<JournalEntry> getToday() {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final end = start.add(const Duration(days: 1));
    return _entries
        .where((e) => e.date.isAtLeast(start) && e.date.isBefore(end))
        .toList();
  }

  /// Count of entries recorded in the given month.
  int countInMonth(int year, int month) => _entries
      .where((e) => e.date.year == year && e.date.month == month)
      .length;

  /// Distribution of ratings across all entries, keyed by rating index.
  Map<int, int> ratingDistribution() {
    final dist = <int, int>{};
    for (final e in _entries) {
      dist[e.ratingIndex] = (dist[e.ratingIndex] ?? 0) + 1;
    }
    return dist;
  }

  Future<void> _persist(List<JournalEntry> entries) async {
    _entries = entries;
    _controller.add(_entries);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  /// Insert a new entry (generates an id) and persists + broadcasts it.
  Future<JournalEntry> add(JournalEntry entry) async {
    final withId = entry.id.isEmpty
        ? entry.copyWith(id: _newId())
        : entry;
    await _persist([withId, ..._entries]);
    return withId;
  }

  Future<void> remove(String id) async {
    await _persist(_entries.where((e) => e.id != id).toList());
  }

  String _newId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${(_entries.length).toString()}';
}

extension _DateCompare on DateTime {
  bool isAtLeast(DateTime other) =>
      isAfter(other) || isAtSameMomentAs(other);
}
