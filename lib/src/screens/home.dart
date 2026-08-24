import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../services/market_feed.dart';
import '../widgets/add_funds_sheet.dart';
import '../widgets/market_header.dart';
import 'holdings_screen.dart';
import 'market_screen.dart';
import 'wallet_screen.dart';
import 'watchlists_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    MarketScreen(),
    WatchlistsScreen(),
    HoldingsScreen(),
    WalletScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MarketHeader(
        onTickRatePressed: () => _showTickRateDialog(context),
        onWalletPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => const AddFundsSheet(),
          );
        },
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.show_chart_rounded),
            selectedIcon: Icon(Icons.show_chart_rounded, color: AppColors.primaryBlue),
            label: 'Market',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_outline_rounded),
            selectedIcon: Icon(Icons.star_rounded, color: AppColors.primaryBlue),
            label: 'Watchlists',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded, color: AppColors.primaryBlue),
            label: 'Holdings',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded, color: AppColors.primaryBlue),
            label: 'Wallet',
          ),
        ],
      ),
    );
  }

  void _showTickRateDialog(BuildContext context) {
    int currentRate = MarketFeed.instance.tickRatePerStock;
    final ctrl = TextEditingController(text: currentRate.toString());

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                children: const [
                  Icon(Icons.speed_rounded, color: AppColors.primaryBlue),
                  SizedBox(width: 10),
                  Text('Market Feed Speed'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Adjust price tick updates per stock (ticks/second):',
                    style: TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: ctrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Ticks per second',
                      suffixText: 'tick(s)/sec',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [1, 2, 5, 10].map((rate) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('${rate}x'),
                            selected: ctrl.text == rate.toString(),
                            onSelected: (_) {
                              setDialogState(() {
                                ctrl.text = rate.toString();
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final v = int.tryParse(ctrl.text) ?? 1;
                    MarketFeed.instance.setTickRatePerStock(v);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Market feed tick speed set to $v tick(s)/sec'),
                      ),
                    );
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
