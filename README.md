# Restaurant POS & KDS - Cross-Platform Point of Sale & Kitchen Display System

A complete, production-ready restaurant management system built with Flutter for Windows, Android, and POS touchscreen terminals.

## 🎯 Features

### Front-of-House (POS)
- **Staff Login** - PIN-based authentication with role-based access (Admin, Manager, Waiter, Cashier, Chef)
- **Dine-In Management** - Interactive table grid with real-time status (Available, Occupied, Needs Bill)
- **Takeout Orders** - Customer name/pickup number with quick pickup number selection
- **Menu & Order Builder** - Categorized menu with search, quantity controls, modifiers/add-ons, kitchen notes
- **Order Management** - Split bills, discounts, payments, table closing

### Kitchen Display System (KDS)
- **Live Order Board** - Real-time order reception from all POS devices
- **Order Cards** - Strict isolation with Order ID, Type (Table/Takeout), Waiter, Timestamp, Elapsed Timer
- **Color-coded Timers** - Green → Yellow → Red based on configurable thresholds
- **Kitchen Summary** - Aggregated item counts across all active orders (e.g., "Burgers: 12, Fries: 15")
- **Workflow Controls** - Tap to mark items Prepped/Ready, Bump complete orders with Undo/Recall

### Thermal Printing
- **Customer Receipts** - Restaurant header, order details, itemized list, Wi-Fi credentials, footer
- **Kitchen Tickets** - Simplified format focusing on table/takeout, waiter, quantities, notes (no pricing)
- **Configurable** - 58mm/80mm paper, network/Bluetooth/USB printers

### Admin Panel
- **Menu Manager** - Categories, items, prices, modifiers, availability
- **Table Manager** - Configure tables, sections, capacities
- **Store Settings** - Restaurant details, tax rates, Wi-Fi credentials, receipt footer
- **Reports** - Daily sales, order history with filters by date/waiter/table/type

### Technical Features
- **Offline-First** - Local SQLite database with sync queue for network resilience
- **Real-time Sync** - WebSocket-based synchronization across devices
- **Touch-First UI** - Large buttons, high contrast, responsive layouts
- **Cross-Platform** - Single codebase for Windows EXE and Android APK

## 🏗️ Architecture

```
lib/
├── main.dart                 # App entry point
├── models/
│   ├── database.dart         # Drift/SQLite schema with all tables
│   └── models.dart           # Dart model classes
├── providers/
│   ├── app_providers.dart    # Riverpod state management
│   └── data_providers.dart   # Data providers for UI
├── screens/
│   ├── login_screen.dart     # PIN-based staff login
│   ├── pos_home_screen.dart  # Main POS interface (tables/takeout)
│   ├── order_builder_screen.dart # Menu selection & order building
│   ├── kds_screen.dart       # Kitchen Display System
│   └── admin_settings_screen.dart # Admin configuration
├── services/
│   ├── database_service.dart # Database operations & sync
│   └── printing_service.dart # Thermal receipt/kitchen printing
└── widgets/
    └── common_widgets.dart   # Reusable touch-friendly components
```

## 📊 Database Schema

| Table | Purpose |
|-------|---------|
| `users` | Staff accounts (PIN, name, role) |
| `tables` | Restaurant tables (number, section, capacity, status) |
| `categories` | Menu categories (starters, mains, drinks, desserts) |
| `menu_items` | Food/drink items with prices, prep time, kitchen station |
| `modifiers` | Customization groups (doneness, cheese, dressing) |
| `modifier_options` | Individual options within modifiers |
| `orders` | Order header (type, table, waiter, totals, status) |
| `order_items` | Line items with quantity, price, notes, modifiers |
| `order_item_modifiers` | Selected modifiers per line item |
| `payments` | Payment records (method, amount, reference) |
| `settings` | Key-value configuration (printer, Wi-Fi, tax, etc.) |
| `sync_log` | Offline sync queue for multi-device synchronization |

## 🚀 Quick Start

### Prerequisites
- **Flutter SDK** 3.19+ installed and in PATH
- **Windows 10/11** (for Windows builds)
- **Android SDK** (for Android builds)
- **Visual Studio 2022** with "Desktop development with C++" workload (Windows)

### Build & Run

```cmd
# Clone/navigate to project
cd C:\pos_kds_project

# Run the build script (builds both Windows EXE and Android APKs)
build.bat
```

The `build.bat` script will:
1. Clean previous builds
2. Fetch dependencies (`flutter pub get`)
3. Generate Drift database code (`build_runner`)
4. Build Windows release executable
5. Build Android release APKs (split by ABI)
6. Copy outputs to `build_output/` folder

### Output Structure
```
build_output/
├── windows/
│   ├── restaurant_pos_kds.exe      # Main executable
│   ├── launch_pos.bat              # Launches in POS mode
│   ├── launch_kds.bat              # Launches in KDS mode
│   └── [DLLs & data folder]
└── android/
    ├── app-arm64-v8a-release.apk   # 64-bit ARM (most devices)
    ├── app-armeabi-v7a-release.apk # 32-bit ARM (older devices)
    └── app-x86_64-release.apk      # x86_64 (emulators/Intel)
```

## 🖥️ Deployment

### Windows (POS Terminals / Desktops)
1. Copy the entire `build_output/windows` folder to target machine
2. Run `restaurant_pos_kds.exe` - no installation required
3. Use `launch_pos.bat` for POS mode, `launch_kds.bat` for Kitchen Display mode
4. Requires Windows 10/11 (x64)

### Android (Tablets / Phones / POS Devices)
1. Install appropriate APK for device architecture:
   - **arm64-v8a**: Modern 64-bit devices (most common)
   - **armeabi-v7a**: Older 32-bit devices
   - **x86_64**: Android emulators / Intel-based devices
2. Enable "Install from unknown sources" in Android settings
3. Minimum Android 5.0 (API 21)

### Network Configuration
- All devices must be on the **same local network**
- Configure printer IP in **Admin Settings → Printer**
- KDS screens auto-discover orders via local database sync
- For multi-location: configure sync server in settings (future enhancement)

## ⚙️ Configuration

### First Run Setup
1. Launch app → Login with **Admin PIN: 1234**
2. Go to **Admin Settings** (sidebar)
3. Configure:
   - **General** → Restaurant name, address, phone, Wi-Fi credentials
   - **Printer** → Connection type (Network/Bluetooth/USB), IP, port, paper width
   - **Menu Manager** → Add categories, items, modifiers
   - **Tables** → Set up table numbers, sections, capacities

### Default Credentials
| Role | PIN | Access |
|------|-----|--------|
| Admin | 1234 | Full system access |
| Manager | (create in admin) | Menu, tables, reports |
| Waiter | 1111 | POS ordering, tables |
| Cashier | 2222 | POS, payments |
| Chef | 3333 | KDS only |

### Printer Setup
Supported printers:
- **Network (TCP/IP)**: Epson, Star, Bixolon thermal printers on port 9100
- **Bluetooth**: Paired thermal printers
- **USB**: Direct USB connection (Windows)

Configure in Admin Settings → Printer:
- Printer Type: network/bluetooth/usb
- IP Address (network): e.g., 192.168.1.100
- Port (network): 9100
- Paper Width: 58 or 80 (mm)

## 🔧 Development

### Project Structure
```
pos_kds_project/
├── lib/                    # Flutter/Dart source code
├── android/                # Android-specific configuration
├── windows/                # Windows-specific configuration
├── assets/                 # Fonts, images, icons
├── build.bat               # Windows build script
├── build.yaml              # Drift code generation config
├── pubspec.yaml            # Dependencies & Flutter config
└── README.md               # This file
```

### Key Dependencies
| Package | Purpose |
|---------|---------|
| `drift` + `sqlite3_flutter_libs` | Type-safe SQLite database |
| `flutter_riverpod` | Reactive state management |
| `flutter_screenutil` | Responsive UI scaling |
| `printing` + `pdf` | PDF-based receipt generation |
| `esc_pos_*` | Direct thermal printer control |
| `connectivity_plus` | Network status monitoring |
| `flutter_secure_storage` | Encrypted credential storage |

### Running in Development
```cmd
# Run on Windows (debug)
flutter run -d windows

# Run on Android (debug)
flutter run -d android

# Run with KDS mode
flutter run -d windows -- --kds
```

### Code Generation
After modifying `database.dart`:
```cmd
dart run build_runner build --delete-conflicting-outputs
```

## 📱 Screenshots & UI Flow

```
┌─────────────────────────────────────────────────────────────┐
│                      LOGIN SCREEN                           │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐          │
│  │   Admin     │  │  Waiter     │  │  Cashier    │  ...     │
│  │   (1234)    │  │  (1111)     │  │  (2222)     │          │
│  └─────────────┘  └─────────────┘  └─────────────┘          │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      POS HOME (Waiter/Cashier)              │
│  ┌──────────┐  ┌────────────────────────────────────────┐  │
│  │ Sidebar  │  │  TABS: [DINE-IN] [TAKEOUT]             │  │
│  │ • New    │  │  ┌───┬───┬───┬───┐  (table grid)       │  │
│  │ • Recent │  │  │ T1│ T2│ T3│ T4│                     │  │
│  │ • Tables │  │  ├───┼───┼───┼───┤                     │  │
│  │ • Admin  │  │  │ T5│ T6│ T7│ T8│  (green=available)  │  │
│  └──────────┘  │  └───┴───┴───┴───┘                     │  │
│                └────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────┐  │
│  │ ORDER SUMMARY (bottom bar)                           │  │
│  │ Table 3 • 3 items • $42.50   [VIEW/EDIT] [PAYMENT]   │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    ORDER BUILDER                            │
│  ┌──────────────────────────┐  ┌────────────────────────┐   │
│  │ MENU (left panel)        │  │ ORDER DETAILS (right)  │   │
│  │ [Starters][Mains][Drinks]│  │ Table 3                │   │
│  │ 🔍 Search...             │  │ ┌──────────────────┐  │   │
│  │ ┌─────┐ ┌─────┐ ┌─────┐  │  │ │ 2x Burger  $25.98│  │   │
│  │ │Burger│ │Fries│ │Salad│  │  │ │   + Cheese     │  │   │
│  │ │$12.99│ │$4.99│ │$8.99│  │  │ │ 1x Fries  $4.99 │  │   │
│  │ └─────┘ └─────┘ └─────┘  │  │ │ 1x Soda   $2.99 │  │   │
│  └──────────────────────────┘  │ ├──────────────────┤  │   │
│                                │ │ Subtotal $33.96  │  │   │
│                                │ │ Tax      $2.80   │  │   │
│                                │ │ TOTAL    $36.76  │  │   │
│                                │ │ [SUBMIT] [PAY]   │  │   │
│                                │ └──────────────────┘  │   │
│                                └────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                              │
                    (auto-sync via local DB)
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    KDS SCREEN (Chef)                        │
│  ┌────────────────────────────────────────────────────────┐ │
│  │ Kitchen Display System              [Auto Refresh ON]  │ │
│  │ Active: 8  Items: 31  Grill: 12  Fryer: 8  Salad: 4    │ │
│  │ [ALL] [GRILL] [FRYER] [SALAD] [BAR] [DESSERT]          │ │
│  └────────────────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────────────────┐ │
│  │ ████ ORDER ORD-20241205-0001  TABLE 3  John W.  12:34 │ │
│  │ ┌────────────────────────────────────────────────────┐ │ │
│  │ │ 2x  CLASSIC BURGER          [PREP]                 │ │ │
│  │ │     - Medium Rare, Cheddar                         │ │ │
│  │ │     >>> NO ONIONS <<<  ⚠                           │ │ │
│  │ ├────────────────────────────────────────────────────┤ │ │
│  │ │ 1x  FRENCH FRIES            [PREP]                 │ │ │
│  │ └────────────────────────────────────────────────────┘ │ │
│  │                    [ORDER READY]                        │ │
│  └────────────────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────────────────┐ │
│  │ ████ ORDER ORD-20241205-0002  TAKEOUT #5  Jane C. 12:35│ │
│  │ ┌────────────────────────────────────────────────────┐ │ │
│  │ │ 1x  CAESAR SALAD              [PREPPING] 🟡        │ │ │
│  │ │     - Dressing on Side                             │ │ │
│  │ └────────────────────────────────────────────────────┘ │ │
│  │                    [ORDER READY]                        │ │
│  └────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

## 🔒 Security & Data

- **Local-first**: All data stored in encrypted SQLite on device
- **PIN authentication**: 4-6 digit PINs with role-based access
- **No cloud dependency**: Works entirely offline on local network
- **Sync queue**: Changes queued locally, synced when network available
- **Secure storage**: Sensitive settings encrypted via `flutter_secure_storage`

## 🐛 Troubleshooting

### Build Issues
| Issue | Solution |
|-------|----------|
| `flutter` not found | Install Flutter SDK and add to PATH |
| Windows build fails | Install Visual Studio 2022 with C++ workload |
| Android build fails | Install Android SDK, accept licenses (`flutter doctor --android-licenses`) |
| Drift generation fails | Run `dart run build_runner clean` then rebuild |

### Runtime Issues
| Issue | Solution |
|-------|----------|
| Printer not printing | Check IP/port in Admin Settings, verify network connectivity |
| KDS not receiving orders | Ensure both devices on same network, check firewall |
| Database locked | Close other instances, delete `pos_kds.db` in app data folder |
| Touch not responsive | Calibrate touchscreen, check display scaling (100% recommended) |

### Logs
- **Windows**: `%LOCALAPPDATA%\Restaurant_POS_KDS\logs\`
- **Android**: `adb logcat | grep -i poskds`

## 📄 License

Proprietary - All rights reserved. Built for restaurant operational use.

## 🤝 Support

For technical support or feature requests, contact the development team.

---

**Built with Flutter** • **Powered by Drift/SQLite** • **Designed for Restaurant Operations**