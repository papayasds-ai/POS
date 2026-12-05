import 'package:drift/drift.dart';
import '../models/database.dart';
import '../models/models.dart';

class DatabaseService {
  final AppDatabase _db;

  DatabaseService(this._db);

  AppDatabase get db => _db;

  // User Operations
  Future<User?> getUserByPin(String pin) async {
    final query = _db.select(_db.users)..where((u) => u.pin.equals(pin) & u.isActive.equals(true));
    final result = await query.getSingleOrNull();
    return result != null ? User.fromDb(result) : null;
  }

  Future<List<User>> getAllUsers() async {
    final query = _db.select(_db.users)..where((u) => u.isActive.equals(true));
    final results = await query.get();
    return results.map(User.fromDb).toList();
  }

  Future<User?> getUserById(int id) async {
    final query = _db.select(_db.users)..where((u) => u.id.equals(id));
    final result = await query.getSingleOrNull();
    return result != null ? User.fromDb(result) : null;
  }

  Future<int> createUser(User user) async {
    return await _db.into(_db.users).insert(user.toDb());
  }

  Future<void> updateUser(User user) async {
    await _db.update(_db.users).replace(user.toDb());
  }

  Future<void> updateLastLogin(int userId) async {
    await (_db.update(_db.users)..where((u) => u.id.equals(userId)))
        .write(UsersCompanion(lastLogin: Value(DateTime.now())));
  }

  // Table Operations
  Future<List<RestaurantTable>> getAllTables() async {
    final query = _db.select(_db.tables)..orderBy([(t) => OrderingTerm.asc(t.number)]);
    final results = await query.get();
    return results.map(RestaurantTable.fromDb).toList();
  }

  Future<RestaurantTable?> getTableById(int id) async {
    final query = _db.select(_db.tables)..where((t) => t.id.equals(id));
    final result = await query.getSingleOrNull();
    return result != null ? RestaurantTable.fromDb(result) : null;
  }

  Future<RestaurantTable?> getTableByNumber(int number) async {
    final query = _db.select(_db.tables)..where((t) => t.number.equals(number));
    final result = await query.getSingleOrNull();
    return result != null ? RestaurantTable.fromDb(result) : null;
  }

  Future<void> updateTableStatus(int tableId, TableStatus status, {int? orderId}) async {
    final companion = TablesCompanion(
      status: Value(status),
      updatedAt: Value(DateTime.now()),
      currentOrderId: orderId != null ? Value(orderId) : const Value.absent(),
    );
    await (_db.update(_db.tables)..where((t) => t.id.equals(tableId))).write(companion);
  }

  Future<int> createTable(RestaurantTable table) async {
    return await _db.into(_db.tables).insert(TablesCompanion(
      number: Value(table.number),
      section: Value(table.section),
      capacity: Value(table.capacity),
      status: Value(table.status),
    ));
  }

  // Category Operations
  Future<List<Category>> getAllCategories({bool activeOnly = true}) async {
    final query = _db.select(_db.categories);
    if (activeOnly) {
      query.where((c) => c.isActive.equals(true));
    }
    query.orderBy([(c) => OrderingTerm.asc(c.sortOrder)]);
    final results = await query.get();
    return results.map(Category.fromDb).toList();
  }

  Future<Category?> getCategoryById(int id) async {
    final query = _db.select(_db.categories)..where((c) => c.id.equals(id));
    final result = await query.getSingleOrNull();
    return result != null ? Category.fromDb(result) : null;
  }

  Future<int> createCategory(Category category) async {
    return await _db.into(_db.categories).insert(CategoriesCompanion(
      name: Value(category.name),
      displayName: Value(category.displayName),
      sortOrder: Value(category.sortOrder),
      isActive: Value(category.isActive),
      iconName: Value(category.iconName),
      colorHex: Value(category.colorHex),
    ));
  }

  Future<void> updateCategory(Category category) async {
    await _db.update(_db.categories).replace(CategoriesCompanion(
      id: Value(category.id),
      name: Value(category.name),
      displayName: Value(category.displayName),
      sortOrder: Value(category.sortOrder),
      isActive: Value(category.isActive),
      iconName: Value(category.iconName),
      colorHex: Value(category.colorHex),
    ));
  }

  // Menu Item Operations
  Future<List<MenuItem>> getAllMenuItems({bool availableOnly = true}) async {
    final query = _db.select(_db.menuItems);
    if (availableOnly) {
      query.where((m) => m.isAvailable.equals(true));
    }
    query.orderBy([
      (m) => OrderingTerm.asc(m.categoryId),
      (m) => OrderingTerm.asc(m.sortOrder),
    ]);
    final results = await query.get();
    return results.map(MenuItem.fromDb).toList();
  }

  Future<List<MenuItem>> getMenuItemsByCategory(int categoryId, {bool availableOnly = true}) async {
    final query = _db.select(_db.menuItems)..where((m) => m.categoryId.equals(categoryId));
    if (availableOnly) {
      query.where((m) => m.isAvailable.equals(true));
    }
    query.orderBy([(m) => OrderingTerm.asc(m.sortOrder)]);
    final results = await query.get();
    return results.map(MenuItem.fromDb).toList();
  }

  Future<MenuItem?> getMenuItemById(int id) async {
    final query = _db.select(_db.menuItems)..where((m) => m.id.equals(id));
    final result = await query.getSingleOrNull();
    return result != null ? MenuItem.fromDb(result) : null;
  }

  Future<int> createMenuItem(MenuItem item) async {
    return await _db.into(_db.menuItems).insert(MenuItemsCompanion(
      categoryId: Value(item.categoryId),
      name: Value(item.name),
      description: Value(item.description),
      price: Value(item.price),
      isAvailable: Value(item.isAvailable),
      isPopular: Value(item.isPopular),
      imagePath: Value(item.imagePath),
      prepTimeMinutes: Value(item.prepTimeMinutes),
      kitchenStation: Value(item.kitchenStation),
      sortOrder: Value(item.sortOrder),
    ));
  }

  Future<void> updateMenuItem(MenuItem item) async {
    await _db.update(_db.menuItems).replace(MenuItemsCompanion(
      id: Value(item.id),
      categoryId: Value(item.categoryId),
      name: Value(item.name),
      description: Value(item.description),
      price: Value(item.price),
      isAvailable: Value(item.isAvailable),
      isPopular: Value(item.isPopular),
      imagePath: Value(item.imagePath),
      prepTimeMinutes: Value(item.prepTimeMinutes),
      kitchenStation: Value(item.kitchenStation),
      sortOrder: Value(item.sortOrder),
      updatedAt: Value(DateTime.now()),
    ));
  }

  // Modifier Operations
  Future<List<Modifier>> getModifiersForItem(int menuItemId) async {
    final modifiersQuery = _db.select(_db.modifiers)..where((m) => m.menuItemId.equals(menuItemId));
    modifiersQuery.orderBy([(m) => OrderingTerm.asc(m.sortOrder)]);
    final modifiersData = await modifiersQuery.get();

    final modifiers = <Modifier>[];
    for (final modData in modifiersData) {
      final optionsQuery = _db.select(_db.modifierOptions)..where((o) => o.modifierId.equals(modData.id));
      optionsQuery.orderBy([(o) => OrderingTerm.asc(o.sortOrder)]);
      final optionsData = await optionsQuery.get();
      final options = optionsData.map(ModifierOption.fromDb).toList();

      modifiers.add(Modifier.fromDb(modData, options));
    }
    return modifiers;
  }

  // Order Operations
  Future<String> _generateOrderNumber() async {
    final now = DateTime.now();
    final dateStr = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final count = await (_db.select(_db.orders)
          ..where((o) => o.createdAt.isBetweenValues(
            DateTime(now.year, now.month, now.day),
            DateTime(now.year, now.month, now.day, 23, 59, 59),
          )))
        .get()
        .then((list) => list.length + 1);
    return 'ORD-$dateStr-${count.toString().padLeft(4, '0')}';
  }

  Future<int> createOrder(Order order) async {
    final orderNumber = await _generateOrderNumber();
    final orderId = await _db.into(_db.orders).insert(OrdersCompanion(
      orderNumber: Value(orderNumber),
      type: Value(order.type),
      tableId: Value(order.tableId),
      takeoutName: Value(order.takeoutName),
      waiterId: Value(order.waiterId),
      status: Value(order.status),
      paymentStatus: Value(order.paymentStatus),
      subtotal: Value(order.subtotal),
      taxAmount: Value(order.taxAmount),
      discountAmount: Value(order.discountAmount),
      totalAmount: Value(order.totalAmount),
      paidAmount: Value(order.paidAmount),
      notes: Value(order.notes),
      syncStatus: const Value('pending'),
    ));

    // Add sync log
    await _addSyncLog('orders', orderId, 'create', order);

    // Update table if dine-in
    if (order.type == OrderType.dineIn && order.tableId != null) {
      await updateTableStatus(order.tableId!, TableStatus.occupied, orderId: orderId);
    }

    return orderId;
  }

  Future<void> addOrderItem(int orderId, OrderItem item) async {
    final itemId = await _db.into(_db.orderItems).insert(OrderItemsCompanion(
      orderId: Value(orderId),
      menuItemId: Value(item.menuItemId),
      quantity: Value(item.quantity),
      unitPrice: Value(item.unitPrice),
      totalPrice: Value(item.totalPrice),
      kitchenNotes: Value(item.kitchenNotes),
      status: Value(item.status),
    ));

    for (final mod in item.modifiers) {
      await _db.into(_db.orderItemModifiers).insert(OrderItemModifiersCompanion(
        orderItemId: Value(itemId),
        modifierOptionId: Value(mod.modifierOptionId),
        priceAdjustment: Value(mod.priceAdjustment),
      ));
    }

    await _addSyncLog('order_items', itemId, 'create', item);
  }

  Future<Order?> getOrderById(int id) async {
    final orderQuery = _db.select(_db.orders)..where((o) => o.id.equals(id));
    final orderData = await orderQuery.getSingleOrNull();
    if (orderData == null) return null;

    final itemsData = await (_db.select(_db.orderItems)..where((i) => i.orderId.equals(id))).get();
    final items = <OrderItem>[];

    for (final itemData in itemsData) {
      final menuItem = await getMenuItemById(itemData.menuItemId);
      final modsData = await (_db.select(_db.orderItemModifiers)..where((m) => m.orderItemId.equals(itemData.id))).get();
      final modifiers = <OrderItemModifier>[];

      for (final modData in modsData) {
        final optionQuery = _db.select(_db.modifierOptions)..where((o) => o.id.equals(modData.modifierOptionId));
        final optionData = await optionQuery.getSingleOrNull();
        modifiers.add(OrderItemModifier.fromDb(modData, option: optionData != null ? ModifierOption.fromDb(optionData) : null));
      }

      items.add(OrderItem.fromDb(itemData, menuItem: menuItem, modifiers: modifiers));
    }

    String? waiterName;
    String? tableNumber;

    if (orderData.waiterId != null) {
      final waiter = await getUserById(orderData.waiterId!);
      waiterName = waiter?.name;
    }

    if (orderData.tableId != null) {
      final table = await getTableById(orderData.tableId!);
      tableNumber = table?.number.toString();
    }

    return Order.fromDb(orderData, items: items, waiterName: waiterName, tableNumber: tableNumber);
  }

  Future<List<Order>> getOpenOrders() async {
    final query = _db.select(_db.orders)
      ..where((o) => o.status.isIn([OrderStatus.open, OrderStatus.inProgress]))
      ..orderBy([(o) => OrderingTerm.asc(o.createdAt)]);
    final ordersData = await query.get();

    final orders = <Order>[];
    for (final orderData in ordersData) {
      final order = await getOrderById(orderData.id);
      if (order != null) orders.add(order);
    }
    return orders;
  }

  Future<List<Order>> getOrdersByWaiter(int waiterId) async {
    final query = _db.select(_db.orders)..where((o) => o.waiterId.equals(waiterId))..orderBy([(o) => OrderingTerm.desc(o.createdAt)]);
    final ordersData = await query.get();

    final orders = <Order>[];
    for (final orderData in ordersData) {
      final order = await getOrderById(orderData.id);
      if (order != null) orders.add(order);
    }
    return orders;
  }

  Future<List<Order>> getOrdersByDateRange(DateTime start, DateTime end) async {
    final query = _db.select(_db.orders)
      ..where((o) => o.createdAt.isBetweenValues(start, end))
      ..orderBy([(o) => OrderingTerm.desc(o.createdAt)]);
    final ordersData = await query.get();

    final orders = <Order>[];
    for (final orderData in ordersData) {
      final order = await getOrderById(orderData.id);
      if (order != null) orders.add(order);
    }
    return orders;
  }

  Future<void> updateOrderStatus(int orderId, OrderStatus status) async {
    await (_db.update(_db.orders)..where((o) => o.id.equals(orderId)))
        .write(OrdersCompanion(
      status: Value(status),
      updatedAt: Value(DateTime.now()),
      completedAt: status == OrderStatus.completed ? Value(DateTime.now()) : const Value.absent(),
      syncStatus: const Value('pending'),
    ));
    await _addSyncLog('orders', orderId, 'update', {'status': status.name});
  }

  Future<void> updateOrderPaymentStatus(int orderId, PaymentStatus status, {double? paidAmount}) async {
    final companion = OrdersCompanion(
      paymentStatus: Value(status),
      updatedAt: Value(DateTime.now()),
      syncStatus: const Value('pending'),
    );
    if (paidAmount != null) {
      companion.paidAmount = Value(paidAmount);
    }
    await (_db.update(_db.orders)..where((o) => o.id.equals(orderId))).write(companion);
    await _addSyncLog('orders', orderId, 'update', {'paymentStatus': status.name, 'paidAmount': paidAmount});
  }

  Future<void> updateOrderTotals(int orderId, {required double subtotal, required double tax, required double discount, required double total}) async {
    await (_db.update(_db.orders)..where((o) => o.id.equals(orderId))).write(OrdersCompanion(
      subtotal: Value(subtotal),
      taxAmount: Value(tax),
      discountAmount: Value(discount),
      totalAmount: Value(total),
      updatedAt: Value(DateTime.now()),
      syncStatus: const Value('pending'),
    ));
  }

  Future<void> addPayment(Payment payment) async {
    await _db.into(_db.payments).insert(PaymentsCompanion(
      orderId: Value(payment.orderId),
      method: Value(payment.method),
      amount: Value(payment.amount),
      reference: Value(payment.reference),
      status: Value(payment.status),
      processedBy: Value(payment.processedBy),
    ));
    await _addSyncLog('payments', payment.id, 'create', payment);
  }

  Future<List<Payment>> getPaymentsForOrder(int orderId) async {
    final query = _db.select(_db.payments)..where((p) => p.orderId.equals(orderId))..orderBy([(p) => OrderingTerm.desc(p.createdAt)]);
    final results = await query.get();
    return results.map(Payment.fromDb).toList();
  }

  // Order Item Operations
  Future<void> updateOrderItemStatus(int orderItemId, String status) async {
    final companion = OrderItemsCompanion(
      status: Value(status),
      preppedAt: status == 'prepping' ? Value(DateTime.now()) : const Value.absent(),
      readyAt: status == 'ready' ? Value(DateTime.now()) : const Value.absent(),
    );
    await (_db.update(_db.orderItems)..where((i) => i.id.equals(orderItemId))).write(companion);
    await _addSyncLog('order_items', orderItemId, 'update', {'status': status});
  }

  // Settings Operations
  Future<String?> getSetting(String key) async {
    final query = _db.select(_db.settings)..where((s) => s.key.equals(key));
    final result = await query.getSingleOrNull();
    return result?.value;
  }

  Future<void> setSetting(String key, String value, {String? description, String type = 'string'}) async {
    await _db.into(_db.settings).insertOnConflictUpdate(SettingsCompanion(
      key: Value(key),
      value: Value(value),
      description: Value(description),
      type: Value(type),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<Map<String, String>> getAllSettings() async {
    final results = await _db.select(_db.settings).get();
    return {for (var s in results) s.key: s.value};
  }

  // Sync Operations
  Future<void> _addSyncLog(String entityType, int entityId, String operation, dynamic payload) async {
    await _db.into(_db.syncLog).insert(SyncLogCompanion(
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      payload: Value(payload.toString()),
    ));
  }

  Future<List<SyncLog>> getUnsyncedLogs() async {
    final query = _db.select(_db.syncLog)..where((s) => s.isSynced.equals(false))..orderBy([(s) => OrderingTerm.asc(s.createdAt)]);
    final results = await query.get();
    return results.map(SyncLog.fromDb).toList();
  }

  Future<void> markSynced(int logId) async {
    await (_db.update(_db.syncLog)..where((s) => s.id.equals(logId))).write(SyncLogCompanion(
      isSynced: const Value(true),
      syncedAt: Value(DateTime.now()),
    ));
  }

  Future<void> markOrderSynced(int orderId) async {
    await (_db.update(_db.orders)..where((o) => o.id.equals(orderId))).write(OrdersCompanion(
      syncStatus: const Value('synced'),
      syncedAt: Value(DateTime.now()),
    ));
  }

  // Close
  Future<void> close() async {
    await _db.close();
  }
}