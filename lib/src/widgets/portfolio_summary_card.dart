import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../utils/format.dart';

class PortfolioSummaryCard extends StatelessWidget {
  final Decimal totalInvested;
  final Decimal totalCurrent;
  final Decimal totalPnl;
  final double totalPnlPct;
  final VoidCallback? onAddFunds;

  const PortfolioSummaryCard({
    super.key,
    required this.totalInvested,
    required this.totalCurrent,
    required this.totalPnl,
    required this.totalPnlPct,
    this.onAddFunds,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = totalPnl >= Decimal.zero;
    final pnlColor = isPositive ? AppColors.gainGreen : AppColors.lossRed;

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPositive
              ? [const Color(0xFF0F172A), const Color(0xFF064E3B)]
              : [const Color(0xFF0F172A), const Color(0xFF451A03)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: pnlColor.withOpacity(0.3), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: pnlColor.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ──
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.account_balance_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PORTFOLIO VALUE',
                      style: TextStyle(
                        color: AppColors.darkTextSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Text(
                      'Live Performance',
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ],
                ),
              ),
              if (onAddFunds != null)
                ElevatedButton.icon(
                  onPressed: onAddFunds,
                  icon: const Icon(Icons.add_rounded, size: 14),
                  label: const Text(
                    'Add Funds',
                    style: TextStyle(fontSize: 11),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          // ── Total current value (scalable) ──
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              fmtPrice(totalCurrent),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ),

          const SizedBox(height: 14),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 12),

          // ── Metrics: two columns side by side ──
          Row(
            children: [
              Expanded(
                child: _MetricItem(
                  label: 'Invested',
                  value: fmtPrice(totalInvested),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricItem(
                  label: 'Total P&L',
                  value: fmtPrice(totalPnl),
                  subValue: fmtSignedPct(totalPnlPct),
                  valueColor: pnlColor,
                  isBold: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final String label;
  final String value;
  final String? subValue;
  final Color? valueColor;
  final bool isBold;

  const _MetricItem({
    required this.label,
    required this.value,
    this.subValue,
    this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.darkTextSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              color: valueColor ?? Colors.white,
              fontSize: 15,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ),
        if (subValue != null) ...[
          const SizedBox(height: 3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: (valueColor ?? Colors.white).withOpacity(0.18),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              subValue!,
              style: TextStyle(
                color: valueColor ?? Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
