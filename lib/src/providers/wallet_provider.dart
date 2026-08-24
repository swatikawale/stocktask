import 'dart:convert';
import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/holding.dart';
import '../models/order.dart';

class WalletProvider extends ChangeNotifier {
  static const _kKey = 'wallet_v1';
  Decimal balance = Decimal.parse('100000.00'); // default starting balance
  final Map<String, Holding> _holdings = {};
  final List<Order> _orders = [];

  WalletProvider() {
    _load();
  }

  List<Holding> get holdings => _holdings.values.toList();
  List<Order> get orders => List.unmodifiable(_orders);

  Future<void> _load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kKey);
    if (raw != null) {
      try {
        final j = json.decode(raw) as Map<String, dynamic>;
        balance = Decimal.parse(j['balance'] ?? '100000.00');
        _holdings.clear();
        _orders.clear();
        final arr = j['holdings'] as List<dynamic>? ?? [];
        for (var e in arr) {
          final h = Holding.fromJson(Map<String, dynamic>.from(e));
          _holdings[h.symbol] = h;
        }
        final od = j['orders'] as List<dynamic>? ?? [];
        for (var e in od) {
          try {
            _orders.add(Order.fromJson(Map<String, dynamic>.from(e)));
          } catch (_) {}
        }
        notifyListeners();
      } catch (_) {}
    }
  }

  Future<void> _save() async {
    final sp = await SharedPreferences.getInstance();
    final j = {
      'balance': balance.toString(),
      'holdings': _holdings.values.map((h) => h.toJson()).toList(),
      'orders': _orders.map((o) => o.toJson()).toList(),
    };
    await sp.setString(_kKey, json.encode(j));
  }

  Holding? holdingFor(String symbol) => _holdings[symbol];

  Future<void> addFunds(Decimal amount) async {
    if (amount <= Decimal.zero) return;
    balance = balance + amount;
    await _save();
    notifyListeners();
  }

  Future<bool> withdrawFunds(Decimal amount) async {
    if (amount <= Decimal.zero || balance < amount) return false;
    balance = balance - amount;
    await _save();
    notifyListeners();
    return true;
  }

  Future<String?> placeOrder({
    required String symbol,
    required Decimal qty,
    required Decimal ltp,
    required bool isBuy,
  }) async {
    if (qty <= Decimal.zero) return 'Quantity must be > 0';
    final value = qty * ltp;
    final orderId = const Uuid().v4();
    if (isBuy) {
      if (balance < value) return 'Insufficient balance';
      // update holding
      final existing = _holdings[symbol];
      if (existing == null) {
        _holdings[symbol] = Holding(symbol: symbol, qty: qty, avgPrice: ltp);
      } else {
        final totalCost = existing.avgPrice * existing.qty + value;
        final totalQty = existing.qty + qty;
        final newAvg = Decimal.parse((totalCost / totalQty).toString());
        existing.qty = totalQty;
        existing.avgPrice = newAvg;
      }
      balance = balance - value;
    } else {
      final existing = _holdings[symbol];
      if (existing == null || existing.qty < qty) {
        return 'Not enough quantity to sell';
      }
      final remaining = existing.qty - qty;
      balance = balance + value;
      if (remaining == Decimal.zero) {
        _holdings.remove(symbol);
      } else {
        existing.qty = remaining;
      }
    }
    // record order
    _orders.insert(
      0,
      Order(id: orderId, symbol: symbol, isBuy: isBuy, qty: qty, price: ltp),
    );
    await _save();
    notifyListeners();
    return null;
  }
}
