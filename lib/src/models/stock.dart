import 'package:decimal/decimal.dart';

class Stock {
  final String symbol;
  final String companyName;
  final String sector;
  final Decimal initialPrice;
  final Decimal dayHigh;
  final Decimal dayLow;
  final String volume;

  const Stock({
    required this.symbol,
    required this.companyName,
    required this.sector,
    required this.initialPrice,
    required this.dayHigh,
    required this.dayLow,
    required this.volume,
  });

  static final List<Stock> all = [
    Stock(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries Ltd.',
      sector: 'Energy & Retail',
      initialPrice: Decimal.parse('2500.00'),
      dayHigh: Decimal.parse('2545.50'),
      dayLow: Decimal.parse('2480.00'),
      volume: '12.4M',
    ),
    Stock(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services Ltd.',
      sector: 'IT Services',
      initialPrice: Decimal.parse('3300.00'),
      dayHigh: Decimal.parse('3360.00'),
      dayLow: Decimal.parse('3280.00'),
      volume: '8.2M',
    ),
    Stock(
      symbol: 'INFY',
      companyName: 'Infosys Limited',
      sector: 'IT Services',
      initialPrice: Decimal.parse('1500.00'),
      dayHigh: Decimal.parse('1532.00'),
      dayLow: Decimal.parse('1488.50'),
      volume: '15.1M',
    ),
    Stock(
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank Limited',
      sector: 'Banking & Finance',
      initialPrice: Decimal.parse('1500.00'),
      dayHigh: Decimal.parse('1524.00'),
      dayLow: Decimal.parse('1492.00'),
      volume: '22.8M',
    ),
    Stock(
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank Limited',
      sector: 'Banking & Finance',
      initialPrice: Decimal.parse('900.00'),
      dayHigh: Decimal.parse('918.40'),
      dayLow: Decimal.parse('892.00'),
      volume: '18.6M',
    ),
    Stock(
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      sector: 'Public Sector Banking',
      initialPrice: Decimal.parse('600.00'),
      dayHigh: Decimal.parse('614.50'),
      dayLow: Decimal.parse('594.00'),
      volume: '29.3M',
    ),
    Stock(
      symbol: 'ITC',
      companyName: 'ITC Limited',
      sector: 'FMCG',
      initialPrice: Decimal.parse('450.00'),
      dayHigh: Decimal.parse('458.20'),
      dayLow: Decimal.parse('446.00'),
      volume: '14.7M',
    ),
    Stock(
      symbol: 'LT',
      companyName: 'Larsen & Toubro Ltd.',
      sector: 'Engineering & Construction',
      initialPrice: Decimal.parse('2600.00'),
      dayHigh: Decimal.parse('2650.00'),
      dayLow: Decimal.parse('2580.00'),
      volume: '6.4M',
    ),
    Stock(
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel Limited',
      sector: 'Telecom',
      initialPrice: Decimal.parse('900.00'),
      dayHigh: Decimal.parse('915.00'),
      dayLow: Decimal.parse('888.00'),
      volume: '10.9M',
    ),
    Stock(
      symbol: 'AXISBANK',
      companyName: 'Axis Bank Limited',
      sector: 'Banking & Finance',
      initialPrice: Decimal.parse('1100.00'),
      dayHigh: Decimal.parse('1122.00'),
      dayLow: Decimal.parse('1085.00'),
      volume: '9.8M',
    ),
  ];
}
