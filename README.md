# 📈 StockTask - Professional Stock Trading App

A high-performance, responsive Flutter application designed for modern financial stock trading with live mock market feeds, multi-watchlist management, interactive buy/sell tickets, and real-time portfolio holdings tracking.

---

## 🌟 Key Features

### 1. 📋 Watchlist Management
- **Multi-Watchlist Support:** Create, rename, and delete multiple custom watchlists.
- **Stock Picker:** Easily add any of the top 10 stocks (`RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK`).
- **Drag-and-Drop Reordering:** Smoothly reorder stocks using `ReorderableListView` without breaking live price stream bindings.
- **Persistent Storage:** All watchlists, contents, and ordering persist across app restarts using `shared_preferences`.
- **Direct Trade Ticket Launch:** Tap any stock row to open the Buy/Sell ticket pre-filled for that stock.

### 2. ⚡ Live Prices Mimic (Mock Market Feed)
- **Single Source of Truth:** Centralized `MarketFeed` emitting real-time price ticks via `BroadcastStream`.
- **Selective UI Rebuilds:** Built with `Selector` and `Consumer` widgets so only affected stock cards rebuild when ticks arrive.
- **Dynamic Price Flash:** Visual flash highlight on price changes (emerald green for gains, crimson red for losses).
- **Configurable Tick Rate:** Interactive tick rate slider (1 to 10 ticks/sec per stock, stress testing up to 100+ ticks/sec app-wide) with zero dropped frames or UI jank.

### 3. 📝 Interactive Buy / Sell Ticket
- **Pre-filled Order Form:** Automatically populated when launched from Market, Watchlist, or Holdings screens.
- **Real-Time Price & Margin Check:** Computes total order value using live LTP at submission.
- **Decimal Precision:** Powered by the `decimal` package to prevent floating-point rounding errors in financial transactions.
- **Inline Validation:** Strict validation against fractional/negative quantities, insufficient wallet balance (Buy), or insufficient position size (Sell).
- **Transaction Logs & Persistence:** Maintains wallet balances and order history across restarts.

### 4. 💼 Portfolio Holdings & P&L Dashboard
- **Live Position Metrics:** Real-time calculation of Avg Buy Price, LTP, Current Value, and Unrealized P&L (₹ & %).
- **Dynamic Sorting:** Instant sorting by **P&L High-Low**, **Symbol A-Z**, or **Current Value**. Sorted lists automatically re-order in real time as market prices move across gain/loss boundaries.
- **Portfolio Summary Header:** Aggregates total invested, current value, total P&L, and return percentage at a glance.
- **Zero-Quantity Cleanup:** Selling 100% of a position automatically removes the holding from the portfolio view.

---

## 🏗️ Architecture & Folder Structure

The app follows a **Clean Feature-Based Provider Architecture** separating core constants, models, state providers, widgets, and presentation screens.

```
lib/src/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart         # Financial Slate/Midnight color system
│   │   └── app_constants.dart      # Standard stock metadata & market indices
│   └── theme/
│       └── app_theme.dart          # High-contrast Material 3 light & dark themes
├── models/
│   ├── stock.dart                  # Stock definition & initial metrics
│   ├── holding.dart                # Portfolio holding model
│   ├── order.dart                  # Executed trade order log
│   └── watchlist.dart              # Custom watchlist definition
├── providers/
│   ├── market_provider.dart       # Live tick subscription & historical price buffer
│   ├── watchlist_provider.dart    # Watchlist CRUD & persistent state
│   └── wallet_provider.dart       # Balance, holdings P&L, & order execution engine
├── services/
│   └── market_feed.dart           # Centralized mock market price feed stream
├── utils/
│   └── format.dart                # Currency, percentage, & timestamp formatting
├── widgets/
│   ├── app_logo_widget.dart        # Branded application logo
│   ├── market_header.dart          # Navigation header with live status & balance pill
│   ├── market_indices_ticker.dart  # Horizontal live index carousel
│   ├── sparkline_chart.dart        # CustomPainter price trajectory chart
│   ├── stock_card.dart             # Animated stock item card with sparklines
│   ├── holding_card.dart           # Detailed position card with metrics
│   ├── portfolio_summary_card.dart # Dynamic portfolio performance summary
│   └── add_funds_sheet.dart        # Virtual wallet deposit sheet
└── screens/
    ├── home.dart                   # Root shell with NavigationBar & theme toggle
    ├── market_screen.dart          # Market overview & category pills
    ├── watchlists_screen.dart      # Watchlist switcher & reorderable list
    ├── holdings_screen.dart        # Portfolio view & dynamic sorting
    ├── wallet_screen.dart          # Balance summary & order history timeline
    └── trade_ticket.dart           # Order entry form & execution sheet
```

---

## 🎨 Theme System & Responsiveness

- **High-Contrast Material 3 Themes:** Tailored dark and light mode color schemes designed specifically for readability of financial data.
- **Responsive Layouts:** Utilizes flexible containers (`Expanded`, `Flexible`, `FittedBox`, `Wrap`) ensuring zero layout overflows across mobile devices, tablets, and desktop displays.

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Stable channel, v3.x or higher)

### Run Instructions
Clone the repository and launch the app with standard Flutter commands:

```bash
# 1. Install dependencies
flutter pub get

# 2. Run the application
flutter run
```

---

## 🧪 Testing

To run the widget and unit test suite:

```bash
flutter test
```

To run static analysis:

```bash
flutter analyze
```

---

## 🧰 Dependencies

| Package | Purpose |
|---|---|
| `provider` | State management & reactive streams |
| `shared_preferences` | Persistent local storage for watchlists, wallet & holdings |
| `decimal` | High-precision decimal arithmetic for financial transactions |
| `intl` | Currency and number formatting |
