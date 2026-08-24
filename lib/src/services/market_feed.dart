import 'dart:async';
import 'dart:math';

import 'package:decimal/decimal.dart';
import '../models/stock.dart';

class PriceTick {
  final String symbol;
  final Decimal price;
  final DateTime timestamp;

  PriceTick(this.symbol, this.price) : timestamp = DateTime.now();
}

class MarketFeed {
  MarketFeed._internal() {
    _init();
  }

  static final MarketFeed instance = MarketFeed._internal();

  final _random = Random(42);
  final _controller = StreamController<PriceTick>.broadcast();
  Stream<PriceTick> get ticks => _controller.stream;

  final Map<String, Decimal> _prices = {};

  // Configurable tick rate per stock (ticks/sec)
  int tickRatePerStock = 1; // 1 tick/sec per stock by default

  Timer? _timer;
  bool isStopped = false;

  void _init() {
    for (var s in Stock.all) {
      _prices[s.symbol] = s.initialPrice;
    }
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = null;
    if (isStopped) return;
    final totalRate = max(1, tickRatePerStock * Stock.all.length);
    // Compute interval in ms, but keep a reasonable minimum to avoid spinning the timer at microsecond rates.
    final intervalMs = max(10, (1000 / totalRate).floor());
    _timer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      // update one or a few random stocks
      final updates = 1 + _random.nextInt(2);
      for (var i = 0; i < updates; i++) {
        final stock = Stock.all[_random.nextInt(Stock.all.length)];
        final cur = _prices[stock.symbol]!;
        // random walk percent change small
        final pct = Decimal.parse(
          (_random.nextDouble() * 0.002 - 0.001).toString(),
        );
        final change = (cur * pct);
        final next = (cur + change);
        final nextRounded = Decimal.parse(next.toStringAsFixed(2));
        _prices[stock.symbol] = nextRounded;
        _controller.add(PriceTick(stock.symbol, nextRounded));
      }
    });
  }

  Decimal getPrice(String symbol) => _prices[symbol] ?? Decimal.zero;

  void setTickRatePerStock(int rate) {
    tickRatePerStock = rate;
    _start();
  }

  void stop() {
    isStopped = true;
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    stop();
    _controller.close();
  }
}

extension DecimalFormatting on Decimal {
  String toStringAsFixed(int fractionDigits) {
    final n = toString();
    if (!n.contains('.')) {
      return n + '.' + '0' * fractionDigits;
    }
    final parts = n.split('.');
    final frac = (parts[1] + '0' * fractionDigits).substring(0, fractionDigits);
    return '${parts[0]}.$frac';
  }
}
