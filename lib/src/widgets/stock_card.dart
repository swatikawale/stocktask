import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/stock.dart';
import '../providers/market_provider.dart';
import '../screens/trade_ticket.dart';
import '../utils/format.dart';
import 'sparkline_chart.dart';

class StockCard extends StatefulWidget {
  final String symbol;
  final VoidCallback? onTap;

  const StockCard({
    required this.symbol,
    super.key,
    this.onTap,
  });

  @override
  State<StockCard> createState() => _StockCardState();
}

class _StockCardState extends State<StockCard> {
  Decimal? _lastPrice;
  Color? _flashBg;

  @override
  Widget build(BuildContext context) {
    final stock = Stock.all.firstWhere(
      (s) => s.symbol == widget.symbol,
      orElse: () => Stock(
        symbol: widget.symbol,
        companyName: widget.symbol,
        sector: 'Equity',
        initialPrice: Decimal.parse('100.00'),
        dayHigh: Decimal.parse('105.00'),
        dayLow: Decimal.parse('95.00'),
        volume: '1M',
      ),
    );

    return Selector<MarketProvider, Decimal>(
      selector: (_, p) => p.priceFor(widget.symbol),
      builder: (context, price, _) {
        final mp = Provider.of<MarketProvider>(context, listen: false);
        final priceHistory = mp.priceHistoryFor(widget.symbol);

        // Flash animation on price change
        if (_lastPrice == null) {
          _lastPrice = price;
        } else if (price != _lastPrice) {
          final isUp = price > _lastPrice!;
          _flashBg = isUp ? AppColors.gainGreenBg : AppColors.lossRedBg;
          _lastPrice = price;
          Future.delayed(const Duration(milliseconds: 350), () {
            if (mounted) setState(() => _flashBg = null);
          });
        }

        final change = price - stock.initialPrice;
        final changePct = stock.initialPrice == Decimal.zero
            ? 0.0
            : (change.toDouble() / stock.initialPrice.toDouble()) * 100.0;
        final isDown = change < Decimal.zero;
        final changeColor = isDown ? AppColors.lossRed : AppColors.gainGreen;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: _flashBg ?? Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _flashBg != null
                  ? changeColor.withOpacity(0.5)
                  : AppColors.cardBorder(context).withOpacity(0.6),
              width: _flashBg != null ? 1.5 : 1.0,
            ),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: widget.onTap ??
                () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TradeTicket(symbol: widget.symbol),
                      ),
                    ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  // ── Avatar ──
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        widget.symbol.substring(
                            0, widget.symbol.length > 2 ? 2 : widget.symbol.length),
                        style: const TextStyle(
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // ── Symbol + Company (flex: 4) ──
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.symbol,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          stock.companyName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Mini sparkline (flex: 3) ──
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: SparklineChart(
                        data: priceHistory,
                        isPositive: !isDown,
                        height: 26,
                      ),
                    ),
                  ),

                  // ── Price + % badge (flex: 3) ──
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            fmtPrice(price),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppColors.textPrimary(context),
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            color: changeColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isDown
                                      ? Icons.arrow_drop_down_rounded
                                      : Icons.arrow_drop_up_rounded,
                                  size: 13,
                                  color: changeColor,
                                ),
                                Text(
                                  fmtPct(Decimal.parse(
                                      changePct.abs().toString())),
                                  style: TextStyle(
                                    color: changeColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
