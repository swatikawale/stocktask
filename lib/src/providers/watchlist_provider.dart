import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/watchlist.dart';

class WatchlistProvider extends ChangeNotifier {
  static const _kKey = 'watchlists_v1';
  final List<Watchlist> _lists = [];

  List<Watchlist> get lists => List.unmodifiable(_lists);

  WatchlistProvider() {
    _load();
  }

  Future<void> _load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kKey);
    if (raw != null) {
      try {
        final arr = json.decode(raw) as List;
        _lists.clear();
        _lists.addAll(
          arr.map((e) => Watchlist.fromJson(Map<String, dynamic>.from(e))),
        );
        notifyListeners();
      } catch (_) {}
    } else {
      // Create initial rich watchlists
      _lists.addAll([
        Watchlist(
          id: const Uuid().v4(),
          name: 'Core Market',
          symbols: ['RELIANCE', 'TCS', 'HDFCBANK', 'INFY'],
        ),
        Watchlist(
          id: const Uuid().v4(),
          name: 'Banking Titans',
          symbols: ['HDFCBANK', 'ICICIBANK', 'SBIN', 'AXISBANK'],
        ),
        Watchlist(
          id: const Uuid().v4(),
          name: 'Tech Giants',
          symbols: ['TCS', 'INFY'],
        ),
      ]);
      _save();
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final sp = await SharedPreferences.getInstance();
    final raw = json.encode(_lists.map((e) => e.toJson()).toList());
    await sp.setString(_kKey, raw);
  }

  Future<void> create(String name) async {
    if (name.trim().isEmpty) return;
    final id = const Uuid().v4();
    _lists.add(Watchlist(id: id, name: name.trim()));
    await _save();
    notifyListeners();
  }

  Future<void> rename(String id, String name) async {
    if (name.trim().isEmpty) return;
    final w = _lists.firstWhere((e) => e.id == id);
    w.name = name.trim();
    await _save();
    notifyListeners();
  }

  Future<void> delete(String id) async {
    if (_lists.length <= 1) return; // keep at least one watchlist
    _lists.removeWhere((e) => e.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> addSymbol(String id, String symbol) async {
    final w = _lists.firstWhere((e) => e.id == id);
    if (!w.symbols.contains(symbol)) {
      w.symbols.add(symbol);
      await _save();
      notifyListeners();
    }
  }

  Future<void> removeSymbol(String id, String symbol) async {
    final w = _lists.firstWhere((e) => e.id == id);
    w.symbols.remove(symbol);
    await _save();
    notifyListeners();
  }

  Future<void> reorder(String id, int oldIndex, int newIndex) async {
    final w = _lists.firstWhere((e) => e.id == id);
    if (oldIndex < newIndex) newIndex -= 1;
    final item = w.symbols.removeAt(oldIndex);
    w.symbols.insert(newIndex, item);
    await _save();
    notifyListeners();
  }

  bool isSymbolInWatchlist(String symbol) {
    return _lists.any((w) => w.symbols.contains(symbol));
  }
}
