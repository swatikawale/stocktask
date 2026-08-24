import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/holding.dart';
import '../providers/market_provider.dart';
import '../providers/wallet_provider.dart';
import '../widgets/add_funds_sheet.dart';
import '../widgets/holding_card.dart';
import '../widgets/portfolio_summary_card.dart';

class HoldingsScreen extends StatefulWidget {
  const HoldingsScreen({super.key});

  @override
  State<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends State<HoldingsScreen> {
  String sortBy = 'pnl';

  @override
  Widget build(BuildContext context) {
    return Consumer2<WalletProvider, MarketProvider>(
      builder: (context, wp, mp, _) {
        final holdings = wp.holdings;

        Decimal totalInvested = Decimal.zero;
        Decimal totalCurrent = Decimal.zero;

        final detailed = holdings.map((h) {
          final ltp = mp.priceFor(h.symbol);
          final currentVal = ltp * h.qty;
          final invested = h.avgPrice * h.qty;
          final pnl = currentVal - invested;
          final pnlPct = invested == Decimal.zero
              ? 0.0
              : (pnl.toDouble() / invested.toDouble()) * 100.0;
          totalInvested += invested;
          totalCurrent += currentVal;
          return {
            'h': h,
            'ltp': ltp,
            'currentVal': currentVal,
            'invested': invested,
            'pnl': pnl,
            'pnlPct': pnlPct,
          };
        }).toList();

        if (sortBy == 'pnl') {
          detailed.sort(
            (a, b) => (b['pnl'] as Decimal).compareTo(a['pnl'] as Decimal),
          );
        } else if (sortBy == 'symbol') {
          detailed.sort(
            (a, b) => (a['h'] as Holding).symbol.compareTo(
              (b['h'] as Holding).symbol,
            ),
          );
        } else if (sortBy == 'value') {
          detailed.sort(
            (a, b) => (b['currentVal'] as Decimal).compareTo(
              a['currentVal'] as Decimal,
            ),
          );
        }

        final totalPnl = totalCurrent - totalInvested;
        final totalPnlPct = totalInvested == Decimal.zero
            ? 0.0
            : (totalPnl.toDouble() / totalInvested.toDouble()) * 100.0;

        return Column(
          children: [
            // Portfolio Summary Card
            PortfolioSummaryCard(
              totalInvested: totalInvested,
              totalCurrent: totalCurrent,
              totalPnl: totalPnl,
              totalPnlPct: totalPnlPct,
              onAddFunds: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const AddFundsSheet(),
                );
              },
            ),

            // Sorting Bar
            if (holdings.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Holdings (${holdings.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        children: [
                          const Text('Sort by: ', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          DropdownButton<String>(
                            value: sortBy,
                            underline: const SizedBox(),
                            isDense: true,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryBlue,
                            ),
                            items: const [
                              DropdownMenuItem(value: 'pnl', child: Text('P&L High-Low')),
                              DropdownMenuItem(value: 'symbol', child: Text('Symbol A-Z')),
                              DropdownMenuItem(value: 'value', child: Text('Current Value')),
                            ],
                            onChanged: (v) => setState(() => sortBy = v ?? 'pnl'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Holdings List or Empty State
            Expanded(
              child: holdings.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.pie_chart_outline_rounded,
                              size: 64,
                              color: Theme.of(context).disabledColor,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No active holdings',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24),
                              child: Text(
                                'Buy stocks from the Market tab to start building your portfolio',
                                style: TextStyle(color: Colors.grey, fontSize: 13),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: detailed.length,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (ctx, idx) {
                        final h = detailed[idx]['h'] as Holding;
                        return HoldingCard(holding: h);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
