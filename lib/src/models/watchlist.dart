import 'dart:convert';

class Watchlist {
  String id;
  String name;
  List<String> symbols;

  Watchlist({required this.id, required this.name, List<String>? symbols})
    : symbols = symbols ?? [];

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'symbols': symbols};

  factory Watchlist.fromJson(Map<String, dynamic> j) => Watchlist(
    id: j['id'],
    name: j['name'],
    symbols: List<String>.from(j['symbols'] ?? []),
  );

  String encode() => json.encode(toJson());
}
