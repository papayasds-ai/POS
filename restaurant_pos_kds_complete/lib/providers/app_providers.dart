import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod/riverpod.dart';
import '../models/database.dart';
import '../models/models.dart';
import '../services/database_service.dart';

// Database provider
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService(ref.watch(databaseProvider));
});

// Current user provider
final currentUserProvider = StateProvider<User?>((ref) => null);

// Current order being built
final currentOrderProvider = StateProvider<Order?>((ref) => null);

// Current table for dine-in
final currentTableProvider = StateProvider<RestaurantTable?>((ref) => null);

// Order type selection
final orderTypeProvider = StateProvider<OrderType>((ref) => OrderType.dineIn);

// Takeout customer name
final takeoutNameProvider = StateProvider<String>((ref) => '');

// Menu state
final selectedCategoryProvider = StateProvider<int?>((ref) => null);
final searchQueryProvider = StateProvider<String>((ref) => '');

// KDS State
final kdsOrdersProvider = StateProvider<List<Order>>((ref) => []);
final kdsAutoRefreshProvider = StateProvider<bool>((ref) => true);

// Settings
final settingsProvider = FutureProvider<Map<String, String>>((ref) async {
  final dbService = ref.watch(databaseServiceProvider);
  return await dbService.getAllSettings();
});

// Printer settings
final printerSettingsProvider = FutureProvider<Map<String, String>>((ref) async {
  final dbService = ref.watch(databaseServiceProvider);
  final allSettings = await dbService.getAllSettings();
  return {
    'printer_type': allSettings['printer_type'] ?? 'network',
    'printer_ip': allSettings['printer_ip'] ?? '192.168.1.100',
    'printer_port': allSettings['printer_port'] ?? '9100',
    'paper_width': allSettings['paper_width'] ?? '80',
  };
});

// Notifiers for complex state
class OrderBuilderNotifier extends StateNotifier<Order?> {
  final DatabaseService _dbService;
  final double _taxRate;

  OrderBuilderNotifier(this._dbService, this._taxRate) : super(null);

  void startNewOrder({
    required OrderType type,
    required int waiterId,
    int? tableId,
    String? takeoutName,
  }) {
    state = Order(
      id: 0,
      orderNumber: '',
      type: type,
      tableId: tableId,
      takeoutName: takeoutName,
      waiterId: waiterId,
      status: OrderStatus.open,
      paymentStatus: PaymentStatus.unpaid,
      subtotal: 0,
      taxAmount: 0,
      discountAmount: 0,
      totalAmount: 0,
      paidAmount: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      syncStatus: 'pending',
      items: [],
    );
  }

  Future<void> addItem(MenuItem menuItem, {
    required int quantity,
    String? kitchenNotes,
    List<OrderItemModifier> modifiers = const [],
  }) async {
    if (state == null) return;

    final unitPrice = menuItem.price;
    final modifierPrice = modifiers.fold(0.0, (sum, m) => sum + m.priceAdjustment);
    final totalPrice = (unitPrice + modifierPrice) * quantity;

    final newItem = OrderItem(
      id: 0,
      orderId: state!.id,
      menuItemId: menuItem.id,
      quantity: quantity,
      unitPrice: unitPrice,
      totalPrice: totalPrice,
      kitchenNotes: kitchenNotes,
      status: 'pending',
      createdAt: DateTime.now(),
      menuItem: menuItem,
      modifiers: modifiers,
    );

    final updatedItems = [...state!.items, newItem];
    _recalculate(updatedItems);
  }

  void updateItemQuantity(int itemIndex, int quantity) {
    if (state == null || itemIndex < 0 || itemIndex >= state!.items.length) return;
    if (quantity <= 0) {
      removeItem(itemIndex);
      return;
    }

    final item = state!.items[itemIndex];
    final modifierPrice = item.modifiers.fold(0.0, (sum, m) => sum + m.priceAdjustment);
    final totalPrice = (item.unitPrice + modifierPrice) * quantity;

    final updatedItems = List<OrderItem>.from(state!.items);
    updatedItems[itemIndex] = OrderItem(
      id: item.id,
      orderId: item.orderId,
      menuItemId: item.menuItemId,
      quantity: quantity,
      unitPrice: item.unitPrice,
      totalPrice: totalPrice,
      kitchenNotes: item.kitchenNotes,
      status: item.status,
      createdAt: item.createdAt,
      preppedAt: item.preppedAt,
      readyAt: item.readyAt,
      menuItem: item.menuItem,
      modifiers: item.modifiers,
    );

    _recalculate(updatedItems);
  }

  void removeItem(int itemIndex) {
    if (state == null || itemIndex < 0 || itemIndex >= state!.items.length) return;

    final updatedItems = List<OrderItem>.from(state!.items)..removeAt(itemIndex);
    _recalculate(updatedItems);
  }

  void _recalculate(List<OrderItem> items) {
    if (state == null) return;

    final subtotal = items.fold(0.0, (sum, item) => sum + item.totalPrice);
    final taxAmount = subtotal * _taxRate;
    final totalAmount = subtotal + taxAmount - state!.discountAmount;

    state = Order(
      id: state!.id,
      orderNumber: state!.orderNumber,
      type: state!.type,
      tableId: state!.tableId,
      takeoutName: state!.takeoutName,
      waiterId: state!.waiterId,
      status: state!.status,
      paymentStatus: state!.paymentStatus,
      subtotal: subtotal,
      taxAmount: taxAmount,
      discountAmount: state!.discountAmount,
      totalAmount: totalAmount,
      paidAmount: state!.paidAmount,
      notes: state!.notes,
      createdAt: state!.createdAt,
      updatedAt: DateTime.now(),
      syncedAt: state!.syncedAt,
      syncStatus: state!.syncStatus,
      items: items,
      waiterName: state!.waiterName,
      tableNumber: state!.tableNumber,
    );
  }

  void applyDiscount(double amount) {
    if (state == null) return;
    final newDiscount = amount.clamp(0.0, state!.subtotal);
    final totalAmount = state!.subtotal + state!.taxAmount - newDiscount;

    state = Order(
      id: state!.id,
      orderNumber: state!.orderNumber,
      type: state!.type,
      tableId: state!.tableId,
      takeoutName: state!.takeoutName,
      waiterId: state!.waiterId,
      status: state!.status,
      paymentStatus: state!.paymentStatus,
      subtotal: state!.subtotal,
      taxAmount: state!.taxAmount,
      discountAmount: newDiscount,
      totalAmount: totalAmount,
      paidAmount: state!.paidAmount,
      notes: state!.notes,
      createdAt: state!.createdAt,
      updatedAt: DateTime.now(),
      syncedAt: state!.syncedAt,
      syncStatus: state!.syncStatus,
      items: state!.items,
      waiterName: state!.waiterName,
      tableNumber: state!.tableNumber,
    );
  }

  void setNotes(String notes) {
    if (state == null) return;
    state = Order(
      id: state!.id,
      orderNumber: state!.orderNumber,
      type: state!.type,
      tableId: state!.tableId,
      takeoutName: state!.takeoutName,
      waiterId: state!.waiterId,
      status: state!.status,
      paymentStatus: state!.paymentStatus,
      subtotal: state!.subtotal,
      taxAmount: state!.taxAmount,
      discountAmount: state!.discountAmount,
      totalAmount: state!.totalAmount,
      paidAmount: state!.paidAmount,
      notes: notes,
      createdAt: state!.createdAt,
      updatedAt: DateTime.now(),
      syncedAt: state!.syncedAt,
      syncStatus: state!.syncStatus,
      items: state!.items,
      waiterName: state!.waiterName,
      tableNumber: state!.tableNumber,
    );
  }

  void clear() {
    state = null;
  }
}

final orderBuilderProvider = StateNotifierProvider<OrderBuilderNotifier, Order?>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  final settings = ref.watch(settingsProvider);
  final taxRate = settings.when(
    data: (s) => double.tryParse(s['tax_rate'] ?? '0.0825') ?? 0.0825,
    loading: () => 0.0825,
    error: (_, __) => 0.0825,
  );
  return OrderBuilderNotifier(dbService, taxRate);
});

// KDS Notifier
class KdsNotifier extends StateNotifier<List<Order>> {
  final DatabaseService _dbService;
  bool _autoRefresh = true;

  KdsNotifier(this._dbService) : super([]);

  Future<void> loadOrders() async {
    final orders = await _dbService.getOpenOrders();
    state = orders;
  }

  Future<void> refresh() async {
    if (!_autoRefresh) return;
    await loadOrders();
  }

  void setAutoRefresh(bool value) {
    _autoRefresh = value;
  }

  Future<void> markItemPrepped(int orderItemId) async {
    await _dbService.updateOrderItemStatus(orderItemId, 'prepping');
    await refresh();
  }

  Future<void> markItemReady(int orderItemId) async {
    await _dbService.updateOrderItemStatus(orderItemId, 'ready');
    await refresh();
  }

  Future<void> bumpOrder(int orderId) async {
    await _dbService.updateOrderStatus(orderId, OrderStatus.ready);
    await refresh();
  }

  Future<void> recallOrder(int orderId) async {
    await _dbService.updateOrderStatus(orderId, OrderStatus.inProgress);
    await refresh();
  }
}

final kdsProvider = StateNotifierProvider<KdsNotifier, List<Order>>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return KdsNotifier(dbService);
});