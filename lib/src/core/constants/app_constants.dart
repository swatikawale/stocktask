class AppConstants {
  AppConstants._();

  static const String appName = 'StockTask';
  static const String appTagline = 'Real-time Stock Trading & Portfolio Platform';
  static const String logoAssetPath = 'assets/images/app_logo.png';

  // Mock Market Indices for top ticker bar
  static const List<Map<String, dynamic>> mockIndices = [
    {'symbol': 'NIFTY 50', 'value': '24,350.20', 'change': '+145.80', 'pct': '+0.60%', 'isUp': true},
    {'symbol': 'SENSEX', 'value': '80,120.45', 'change': '+410.15', 'pct': '+0.51%', 'isUp': true},
    {'symbol': 'NASDAQ', 'value': '17,890.30', 'change': '-65.40', 'pct': '-0.36%', 'isUp': false},
    {'symbol': 'BANK NIFTY', 'value': '52,180.90', 'change': '+290.50', 'pct': '+0.56%', 'isUp': true},
  ];
}
