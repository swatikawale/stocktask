import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../providers/market_provider.dart';
import '../widgets/market_indices_ticker.dart';
import '../widgets/stock_card.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MarketProvider>(
      builder: (context, mp, _) {
        final stocks = mp.filteredStocks;

        return Column(
          children: [
            // ── Market Indices Ticker ──
            const SizedBox(height: 6),
            const MarketIndicesTicker(),
            const SizedBox(height: 6),

            // ── Search Bar & Category Chips ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    onChanged: mp.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Search symbol or company…',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: mp.searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () => mp.setSearchQuery(''),
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Chips always in horizontal scroll so they never overflow
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children:
                          ['All', 'Top Gainers', 'Top Losers', 'Banking', 'IT']
                              .map((category) {
                        final isSelected = mp.selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(category),
                            selected: isSelected,
                            onSelected: (_) => mp.setSelectedCategory(category),
                            selectedColor: AppColors.primaryBlue,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary(context),
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              fontSize: 12,
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 4),

            // ── Stock List ──
            Expanded(
              child: stocks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off_rounded,
                              size: 48,
                              color: AppColors.textSecondary(context)),
                          const SizedBox(height: 12),
                          Text(
                            'No stocks match "${mp.searchQuery}"',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary(context),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: stocks.length,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, idx) =>
                          StockCard(symbol: stocks[idx].symbol),
                    ),
            ),
          ],
        );
      },
    );
  }
}
