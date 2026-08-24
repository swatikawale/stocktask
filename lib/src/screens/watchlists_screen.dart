import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/stock.dart';
import '../providers/watchlist_provider.dart';
import '../widgets/stock_card.dart';

class WatchlistsScreen extends StatefulWidget {
  const WatchlistsScreen({super.key});

  @override
  State<WatchlistsScreen> createState() => _WatchlistsScreenState();
}

class _WatchlistsScreenState extends State<WatchlistsScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    return Consumer<WatchlistProvider>(
      builder: (context, wp, _) {
        final lists = wp.lists;
        if (lists.isEmpty) {
          return const Center(child: Text('No watchlists available'));
        }

        _selectedId ??= lists.first.id;
        final currentWatchlist = lists.firstWhere(
          (e) => e.id == _selectedId,
          orElse: () => lists.first,
        );

        return Column(
          children: [
            // Top Watchlist Selector Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.cardBorder(context),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: lists.map((w) {
                          final isSelected = w.id == currentWatchlist.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('${w.name} (${w.symbols.length})'),
                              selected: isSelected,
                              onSelected: (_) => setState(() => _selectedId = w.id),
                              selectedColor: AppColors.primaryBlue,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : AppColors.textPrimary(context),
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  // Actions Dropdown
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert_rounded, color: AppColors.textPrimary(context)),
                    onSelected: (val) {
                      if (val == 'create') {
                        _createWatchlist(context);
                      } else if (val == 'rename') {
                        _renameWatchlist(context, currentWatchlist.id);
                      } else if (val == 'delete') {
                        _deleteWatchlist(context, currentWatchlist.id);
                      } else if (val == 'add_stock') {
                        _showAddStock(context, currentWatchlist.id);
                      }
                    },
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(
                        value: 'add_stock',
                        child: Row(
                          children: [
                            Icon(Icons.add_rounded, color: AppColors.primaryBlue),
                            SizedBox(width: 8),
                            Text('Add Stocks'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'create',
                        child: Row(
                          children: [
                            Icon(Icons.add_box_rounded),
                            SizedBox(width: 8),
                            Text('New Watchlist'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'rename',
                        child: Row(
                          children: [
                            Icon(Icons.edit_rounded),
                            SizedBox(width: 8),
                            Text('Rename'),
                          ],
                        ),
                      ),
                      if (lists.length > 1)
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline_rounded, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Delete', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Watchlist Content
            Expanded(
              child: currentWatchlist.symbols.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.playlist_add_rounded,
                            size: 64,
                            color: AppColors.textSecondary(context),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${currentWatchlist.name} is empty',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Add stocks to monitor live price movements',
                            style: TextStyle(color: AppColors.textSecondary(context), fontSize: 13),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => _showAddStock(context, currentWatchlist.id),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Add Stocks Now'),
                          ),
                        ],
                      ),
                    )
                  : ReorderableListView.builder(
                      itemCount: currentWatchlist.symbols.length,
                      onReorder: (a, b) => wp.reorder(currentWatchlist.id, a, b),
                      itemBuilder: (context, idx) {
                        final sym = currentWatchlist.symbols[idx];
                        return Dismissible(
                          key: ValueKey(sym),
                          onDismissed: (_) {
                            wp.removeSymbol(currentWatchlist.id, sym);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Removed $sym from ${currentWatchlist.name}'),
                              ),
                            );
                          },
                          background: Container(
                            color: AppColors.lossRed,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  'Remove',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.delete_rounded, color: Colors.white),
                              ],
                            ),
                          ),
                          child: StockCard(
                            key: ValueKey('card_$sym'),
                            symbol: sym,
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  void _showAddStock(BuildContext context, String watchlistId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        String filter = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final availableStocks = Stock.all.where((s) {
              if (filter.isEmpty) return true;
              final f = filter.toLowerCase();
              return s.symbol.toLowerCase().contains(f) ||
                  s.companyName.toLowerCase().contains(f);
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.7,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textSecondary(context).withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Add Stocks to Watchlist',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (v) => setModalState(() => filter = v),
                    decoration: const InputDecoration(
                      hintText: 'Search stocks...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: availableStocks.length,
                      itemBuilder: (ctx, idx) {
                        final s = availableStocks[idx];
                        final wp = Provider.of<WatchlistProvider>(context, listen: false);
                        final watchlist = wp.lists.firstWhere((e) => e.id == watchlistId);
                        final isInList = watchlist.symbols.contains(s.symbol);

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primaryBlue.withOpacity(0.12),
                            child: Text(
                              s.symbol.substring(0, 2),
                              style: const TextStyle(
                                color: AppColors.primaryBlue,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          title: Text(s.symbol, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(s.companyName, style: TextStyle(fontSize: 11, color: AppColors.textSecondary(context))),
                          trailing: IconButton(
                            icon: Icon(
                              isInList ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                              color: isInList ? AppColors.gainGreen : AppColors.primaryBlue,
                            ),
                            onPressed: () {
                              if (isInList) {
                                wp.removeSymbol(watchlistId, s.symbol);
                              } else {
                                wp.addSymbol(watchlistId, s.symbol);
                              }
                              setModalState(() {});
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _createWatchlist(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Create New Watchlist'),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Watchlist Name',
              hintText: 'e.g. Dividend Stocks',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (ctrl.text.trim().isNotEmpty) {
                  Provider.of<WatchlistProvider>(
                    context,
                    listen: false,
                  ).create(ctrl.text.trim());
                  Navigator.of(ctx).pop();
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  void _renameWatchlist(BuildContext context, String watchlistId) {
    final wp = Provider.of<WatchlistProvider>(context, listen: false);
    final w = wp.lists.firstWhere((e) => e.id == watchlistId);
    final ctrl = TextEditingController(text: w.name);

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Rename Watchlist'),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (ctrl.text.trim().isNotEmpty) {
                  wp.rename(watchlistId, ctrl.text.trim());
                  Navigator.of(ctx).pop();
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _deleteWatchlist(BuildContext context, String watchlistId) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Delete Watchlist'),
          content: const Text('Are you sure you want to delete this watchlist?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.lossRed),
              onPressed: () {
                Provider.of<WatchlistProvider>(
                  context,
                  listen: false,
                ).delete(watchlistId);
                Navigator.of(ctx).pop();
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
