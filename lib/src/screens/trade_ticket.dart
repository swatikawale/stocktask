import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/stock.dart';
import '../providers/market_provider.dart';
import '../providers/wallet_provider.dart';
import '../utils/format.dart';
import '../widgets/bottom_safe_area.dart';
import '../widgets/sparkline_chart.dart';

class TradeTicket extends StatefulWidget {
  final String symbol;
  const TradeTicket({required this.symbol, super.key});

  @override
  State<TradeTicket> createState() => _TradeTicketState();
}

class _TradeTicketState extends State<TradeTicket> {
  bool isBuy = true;
  final qtyCtrl = TextEditingController(text: '1');
  String? error;

  @override
  void initState() {
    super.initState();
    qtyCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    qtyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mp = Provider.of<MarketProvider>(context);
    final wp = Provider.of<WalletProvider>(context);
    final ltp = mp.priceFor(widget.symbol);
    final priceHistory = mp.priceHistoryFor(widget.symbol);

    final stock = Stock.all.firstWhere(
      (s) => s.symbol == widget.symbol,
      orElse: () => Stock(
        symbol: widget.symbol,
        companyName: widget.symbol,
        sector: 'Equity',
        initialPrice: ltp,
        dayHigh: ltp * Decimal.parse('1.02'),
        dayLow: ltp * Decimal.parse('0.98'),
        volume: '5M',
      ),
    );

    Decimal qty = Decimal.zero;
    try {
      qty = Decimal.parse(qtyCtrl.text);
    } catch (_) {}

    final value = qty * ltp;
    final balance = wp.balance;
    final holding = wp.holdingFor(widget.symbol);
    final isDown = ltp < stock.initialPrice;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.symbol} Order Ticket'),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.account_balance_wallet_rounded, size: 14, color: AppColors.primaryBlue),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 100),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      fmtPrice(balance),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stock Overview Header Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkCardBorder
                        : AppColors.lightCardBorder,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                stock.symbol,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${stock.companyName} • ${stock.sector}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              fmtPrice(ltp),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: isDown ? AppColors.lossRed : AppColors.gainGreen,
                              ),
                            ),
                            Text(
                              'Vol: ${stock.volume}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Price Chart Preview
                    SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: SparklineChart(
                        data: priceHistory,
                        isPositive: !isDown,
                        height: 50,
                        width: double.infinity,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Buy / Sell Selector Segmented Control
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkCardBorder
                        : AppColors.lightCardBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          isBuy = true;
                          error = null;
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isBuy ? AppColors.gainGreen : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'BUY ${widget.symbol}',
                                style: TextStyle(
                                  color: isBuy ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          isBuy = false;
                          error = null;
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: !isBuy ? AppColors.lossRed : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'SELL ${widget.symbol}',
                                style: TextStyle(
                                  color: !isBuy ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Quantity Input
              TextField(
                controller: qtyCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Quantity (Shares)',
                  prefixIcon: const Icon(Icons.numbers_rounded),
                  suffixText: isBuy ? 'Available Cash: ${fmtPrice(balance)}' : 'Held: ${holding?.qty.toString() ?? '0'}',
                  suffixStyle: const TextStyle(fontSize: 11),
                ),
              ),

              const SizedBox(height: 10),

              // Quick Quantity Multipliers in Horizontal Scroll
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    const Text('Quick Qty: ', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(width: 4),
                    ...[1, 5, 10, 50, 100].map((q) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text('+$q'),
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            final curVal = int.tryParse(qtyCtrl.text) ?? 0;
                            qtyCtrl.text = (curVal + q).toString();
                          },
                        ),
                      );
                    }),
                    if (!isBuy && holding != null && holding.qty > Decimal.zero)
                      ActionChip(
                        label: const Text('Max'),
                        onPressed: () => qtyCtrl.text = holding.qty.toString(),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Order Summary Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primaryBlue.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  children: [
                    _OrderSummaryRow(
                      label: 'Execution Price (LTP)',
                      value: fmtPrice(ltp),
                    ),
                    const SizedBox(height: 8),
                    _OrderSummaryRow(
                      label: 'Order Value',
                      value: fmtPrice(value),
                      isBold: true,
                    ),
                    const SizedBox(height: 8),
                    _OrderSummaryRow(
                      label: isBuy ? 'Remaining Balance' : 'Resulting Cash Balance',
                      value: isBuy
                          ? fmtPrice(balance - value < Decimal.zero ? Decimal.zero : balance - value)
                          : fmtPrice(balance + value),
                      valueColor: isBuy ? null : AppColors.gainGreen,
                    ),
                  ],
                ),
              ),

              if (error != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lossRedBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.lossRed.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: AppColors.lossRed, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          error!,
                          style: const TextStyle(color: AppColors.lossRed, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 28),

              // Submit Order Button
              BottomSafeArea(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isBuy ? AppColors.gainGreen : AppColors.lossRed,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () async {
                      setState(() => error = null);
                      if (qty <= Decimal.zero) {
                        setState(() => error = 'Enter quantity > 0');
                        return;
                      }
                      if (isBuy && balance < value) {
                        setState(() => error = 'Insufficient wallet balance for this order');
                        return;
                      }
                      if (!isBuy && (holding == null || holding.qty < qty)) {
                        setState(() => error = 'Not enough stock quantity held to sell');
                        return;
                      }

                      final msg = await wp.placeOrder(
                        symbol: widget.symbol,
                        qty: qty,
                        ltp: ltp,
                        isBuy: isBuy,
                      );

                      if (msg != null) {
                        setState(() => error = msg);
                        return;
                      }

                      if (!mounted) return;
                      // Show celebration order success dialog
                      await showDialog(
                        context: context,
                        builder: (ctx) {
                          return AlertDialog(
                            title: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded, color: AppColors.gainGreen, size: 28),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    isBuy ? 'Buy Order Executed!' : 'Sell Order Executed!',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),
                              ],
                            ),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Successfully ${isBuy ? 'bought' : 'sold'} ${qty.toString()} shares of ${widget.symbol}.',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlue.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text('Price:'),
                                          Text(fmtPrice(ltp), style: const TextStyle(fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text('Total Value:'),
                                          Text(fmtPrice(value), style: const TextStyle(fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            actions: [
                              ElevatedButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: const Text('Done'),
                              ),
                            ],
                          );
                        },
                      );

                      if (mounted) Navigator.of(context).pop();
                    },
                    child: Text(
                      'CONFIRM ${isBuy ? 'BUY' : 'SELL'} ORDER',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  const _OrderSummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              fontSize: isBold ? 15 : 13,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
