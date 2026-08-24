import 'dart:async';
import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import '../models/stock.dart';
import '../services/market_feed.dart';

class MarketProvider extends ChangeNotifier {
  final _prices = <String, Decimal>{};
  final _lastTick = <String, DateTime>{};
  final _priceHistory = <String, List<double>>{};
  StreamSubscription<PriceTick>? _sub;
  final Map<String, Decimal> _pending = {};
  Timer? _flushTimer;

  String _searchQuery = '';
  String _selectedCategory = 'All';

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  MarketProvider() {
    final feed = MarketFeed.instance;
    for (var s in Stock.all) {
      final initial = feed.getPrice(s.symbol);
      _prices[s.symbol] = initial;
      _lastTick[s.symbol] = DateTime.now();

      // Seed mock historical sparkline points around initial price
      final base = double.parse(initial.toString());
      _priceHistory[s.symbol] = [
        base * 0.992,
        base * 0.995,
        base * 0.991,
        base * 0.998,
        base * 0.996,
        base * 1.002,
        base * 0.999,
        base * 1.001,
        base,
      ];
    }

    // Listen to raw ticks but batch UI notifications to reduce rebuild pressure
    _sub = feed.ticks.listen((t) {
      _pending[t.symbol] = t.price;
      _lastTick[t.symbol] = t.timestamp;
      
      // Update history buffer
      final history = _priceHistory[t.symbol] ?? [];
      final doublePrice = double.parse(t.price.toString());
      history.add(doublePrice);
      if (history.length > 20) {
        history.removeAt(0);
      }
      _priceHistory[t.symbol] = history;
    });

    // Flush pending updates at most every 150ms to keep UI smooth under load
    _flushTimer = Timer.periodic(const Duration(milliseconds: 150), (_) {
      if (_pending.isEmpty) return;
      _prices.addAll(_pending);
      _pending.clear();
      notifyListeners();
    });
  }

  Decimal priceFor(String symbol) => _prices[symbol] ?? Decimal.zero;

  DateTime? lastTickFor(String symbol) => _lastTick[symbol];

  List<double> priceHistoryFor(String symbol) {
    return _priceHistory[symbol] ?? [];
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  List<Stock> get filteredStocks {
    return Stock.all.where((stock) {
      // Category filter
      if (_selectedCategory == 'Banking' && !stock.sector.contains('Banking')) {
        return false;
      } else if (_selectedCategory == 'IT' && !stock.sector.contains('IT')) {
        return false;
      } else if (_selectedCategory == 'Top Gainers') {
        final current = priceFor(stock.symbol);
        final change = current - stock.initialPrice;
        if (change <= Decimal.zero) return false;
      } else if (_selectedCategory == 'Top Losers') {
        final current = priceFor(stock.symbol);
        final change = current - stock.initialPrice;
        if (change >= Decimal.zero) return false;
      }

      // Search filter
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesSymbol = stock.symbol.toLowerCase().contains(q);
        final matchesCompany = stock.companyName.toLowerCase().contains(q);
        final matchesSector = stock.sector.toLowerCase().contains(q);
        return matchesSymbol || matchesCompany || matchesSector;
      }

      return true;
    }).toList();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _flushTimer?.cancel();
    super.dispose();
  }
}
