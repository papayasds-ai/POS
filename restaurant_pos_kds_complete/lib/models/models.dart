import 'package:drift/drift.dart';
import 'database.dart';

// User Model
class User {
  final int id;
  final String pin;
  final String name;
  final UserRole role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLogin;

  User({
    required this.id,
    required this.pin,
    required this.name,
    required this.role,
    required this.isActive,
    required this.createdAt,
    this.lastLogin,
  });

  factory User.fromDb(UserData data) => User(
    id: data.id,
    pin: data.pin,
    name: data.name,
    role: data.role,
    isActive: data.isActive,
    createdAt: data.createdAt,
    lastLogin: data.lastLogin,
  );

  UserData toDb() => UserData(
    id: Value(id),
    pin: pin,
    name: name,
    role: role,
    isActive: Value(isActive),
    createdAt: Value(createdAt),
    lastLogin: Value(lastLogin),
  );
}

// Table Model
class RestaurantTable {
  final int id;
  final int number;
  final String? section;
  final int capacity;
  final TableStatus status;
  final int? currentOrderId;
  final DateTime updatedAt;

  RestaurantTable({
    required this.id,
    required this.number,
    this.section,
    required this.capacity,
    required this.status,
    this.currentOrderId,
    required this.updatedAt,
  });

  factory RestaurantTable.fromDb(TableData data) => RestaurantTable(
    id: data.id,
    number: data.number,
    section: data.section,
    capacity: data.capacity,
    status: data.status,
    currentOrderId: data.currentOrderId,
    updatedAt: data.updatedAt,
  );

  String get displayName => section != null ? '$section - Table $number' : 'Table $number';
}

// Category Model
class Category {
  final int id;
  final String name;
  final String displayName;
  final int sortOrder;
  final bool isActive;
  final String? iconName;
  final String? colorHex;

  Category({
    required this.id,
    required this.name,
    required this.displayName,
    required this.sortOrder,
    required this.isActive,
    this.iconName,
    this.colorHex,
  });

  factory Category.fromDb(CategoryData data) => Category(
    id: data.id,
    name: data.name,
    displayName: data.displayName,
    sortOrder: data.sortOrder,
    isActive: data.isActive,
    iconName: data.iconName,
    colorHex: data.colorHex,
  );
}

// Menu Item Model
class MenuItem {
  final int id;
  final int categoryId;
  final String name;
  final String? description;
  final double price;
  final bool isAvailable;
  final bool isPopular;
  final String? imagePath;
  final int prepTimeMinutes;
  final String? kitchenStation;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  MenuItem({
    required this.id,
    required this.categoryId,
    required this.name,
    this.description,
    required this.price,
    required this.isAvailable,
    required this.isPopular,
    this.imagePath,
    required this.prepTimeMinutes,
    this.kitchenStation,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MenuItem.fromDb(MenuItemData data) => MenuItem(
    id: data.id,
    categoryId: data.categoryId,
    name: data.name,
    description: data.description,
    price: data.price,
    isAvailable: data.isAvailable,
    isPopular: data.isPopular,
    imagePath: data.imagePath,
    prepTimeMinutes: data.prepTimeMinutes,
    kitchenStation: data.kitchenStation,
    sortOrder: data.sortOrder,
    createdAt: data.createdAt,
    updatedAt: data.updatedAt,
  );
}

// Modifier Model
class Modifier {
  final int id;
  final int menuItemId;
  final String name;
  final double priceAdjustment;
  final bool isRequired;
  final int maxSelections;
  final int sortOrder;
  final List<ModifierOption> options;

  Modifier({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.priceAdjustment,
    required this.isRequired,
    required this.maxSelections,
    required this.sortOrder,
    this.options = const [],
  });

  factory Modifier.fromDb(ModifierData data, List<ModifierOption> options) => Modifier(
    id: data.id,
    menuItemId: data.menuItemId,
    name: data.name,
    priceAdjustment: data.priceAdjustment,
    isRequired: data.isRequired,
    maxSelections: data.maxSelections,
    sortOrder: data.sortOrder,
    options: options,
  );
}

// Modifier Option Model
class ModifierOption {
  final int id;
  final int modifierId;
  final String name;
  final double priceAdjustment;
  final bool isDefault;
  final int sortOrder;

  ModifierOption({
    required this.id,
    required this.modifierId,
    required this.name,
    required this.priceAdjustment,
    required this.isDefault,
    required this.sortOrder,
  });

  factory ModifierOption.fromDb(ModifierOptionData data) => ModifierOption(
    id: data.id,
    modifierId: data.modifierId,
    name: data.name,
    priceAdjustment: data.priceAdjustment,
    isDefault: data.isDefault,
    sortOrder: data.sortOrder,
  );
}

// Order Model
class Order {
  final int id;
  final String orderNumber;
  final OrderType type;
  final int? tableId;
  final String? takeoutName;
  final int waiterId;
  final OrderStatus status;
  final PaymentStatus paymentStatus;
  final double subtotal;
  final double taxAmount;
  final double discountAmount;
  final double totalAmount;
  final double paidAmount;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final DateTime? syncedAt;
  final String syncStatus;
  final List<OrderItem> items;
  final String? waiterName;
  final String? tableNumber;

  Order({
    required this.id,
    required this.orderNumber,
    required this.type,
    this.tableId,
    this.takeoutName,
    required this.waiterId,
    required this.status,
    required this.paymentStatus,
    required this.subtotal,
    required this.taxAmount,
    required this.discountAmount,
    required this.totalAmount,
    required this.paidAmount,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.syncedAt,
    required this.syncStatus,
    this.items = const [],
    this.waiterName,
    this.tableNumber,
  });

  factory Order.fromDb(OrderData data, {
    List<OrderItem> items = const [],
    String? waiterName,
    String? tableNumber,
  }) => Order(
    id: data.id,
    orderNumber: data.orderNumber,
    type: data.type,
    tableId: data.tableId,
    takeoutName: data.takeoutName,
    waiterId: data.waiterId,
    status: data.status,
    paymentStatus: data.paymentStatus,
    subtotal: data.subtotal,
    taxAmount: data.taxAmount,
    discountAmount: data.discountAmount,
    totalAmount: data.totalAmount,
    paidAmount: data.paidAmount,
    notes: data.notes,
    createdAt: data.createdAt,
    updatedAt: data.updatedAt,
    completedAt: data.completedAt,
    syncedAt: data.syncedAt,
    syncStatus: data.syncStatus,
    items: items,
    waiterName: waiterName,
    tableNumber: tableNumber,
  );

  String get displayType => type == OrderType.dineIn
      ? (tableNumber != null ? 'Table $tableNumber' : 'Dine In')
      : 'Takeout${takeoutName != null ? ' - $takeoutName' : ''}';

  bool get isOpen => status == OrderStatus.open || status == OrderStatus.inProgress;
  bool get canBePaid => paymentStatus != PaymentStatus.paid && paymentStatus != PaymentStatus.refunded;
  double get balanceDue => totalAmount - paidAmount;
}

// Order Item Model
class OrderItem {
  final int id;
  final int orderId;
  final int menuItemId;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? kitchenNotes;
  final String status;
  final DateTime createdAt;
  final DateTime? preppedAt;
  final DateTime? readyAt;
  final MenuItem? menuItem;
  final List<OrderItemModifier> modifiers;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.menuItemId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.kitchenNotes,
    required this.status,
    required this.createdAt,
    this.preppedAt,
    this.readyAt,
    this.menuItem,
    this.modifiers = const [],
  });

  factory OrderItem.fromDb(OrderItemData data, {
    MenuItem? menuItem,
    List<OrderItemModifier> modifiers = const [],
  }) => OrderItem(
    id: data.id,
    orderId: data.orderId,
    menuItemId: data.menuItemId,
    quantity: data.quantity,
    unitPrice: data.unitPrice,
    totalPrice: data.totalPrice,
    kitchenNotes: data.kitchenNotes,
    status: data.status,
    createdAt: data.createdAt,
    preppedAt: data.preppedAt,
    readyAt: data.readyAt,
    menuItem: menuItem,
    modifiers: modifiers,
  );

  String get displayName => menuItem?.name ?? 'Unknown Item';
  String get modifiersDisplay => modifiers.isEmpty
      ? ''
      : modifiers.map((m) => m.displayName).join(', ');
}

// Order Item Modifier Model
class OrderItemModifier {
  final int id;
  final int orderItemId;
  final int modifierOptionId;
  final double priceAdjustment;
  final ModifierOption? option;

  OrderItemModifier({
    required this.id,
    required this.orderItemId,
    required this.modifierOptionId,
    required this.priceAdjustment,
    this.option,
  });

  factory OrderItemModifier.fromDb(OrderItemModifierData data, {ModifierOption? option}) => OrderItemModifier(
    id: data.id,
    orderItemId: data.orderItemId,
    modifierOptionId: data.modifierOptionId,
    priceAdjustment: data.priceAdjustment,
    option: option,
  );

  String get displayName => option?.name ?? 'Unknown Modifier';
}

// Payment Model
class Payment {
  final int id;
  final int orderId;
  final String method;
  final double amount;
  final String? reference;
  final String status;
  final DateTime createdAt;
  final int processedBy;

  Payment({
    required this.id,
    required this.orderId,
    required this.method,
    required this.amount,
    this.reference,
    required this.status,
    required this.createdAt,
    required this.processedBy,
  });

  factory Payment.fromDb(PaymentData data) => Payment(
    id: data.id,
    orderId: data.orderId,
    method: data.method,
    amount: data.amount,
    reference: data.reference,
    status: data.status,
    createdAt: data.createdAt,
    processedBy: data.processedBy,
  );
}

// Setting Model
class Setting {
  final int id;
  final String key;
  final String value;
  final String? description;
  final String type;

  Setting({
    required this.id,
    required this.key,
    required this.value,
    this.description,
    required this.type,
  });

  factory Setting.fromDb(SettingData data) => Setting(
    id: data.id,
    key: data.key,
    value: data.value,
    description: data.description,
    type: data.type,
  );

  T getValue<T>() {
    switch (T) {
      case int:
        return int.tryParse(value) as T? ?? 0 as T;
      case double:
        return double.tryParse(value) as T? ?? 0.0 as T;
      case bool:
        return (value.toLowerCase() == 'true') as T;
      default:
        return value as T;
    }
  }
}

// Sync Log Model
class SyncLog {
  final int id;
  final String entityType;
  final int entityId;
  final String operation;
  final String payload;
  final DateTime createdAt;
  final bool isSynced;
  final DateTime? syncedAt;

  SyncLog({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payload,
    required this.createdAt,
    required this.isSynced,
    this.syncedAt,
  });

  factory SyncLog.fromDb(SyncLogData data) => SyncLog(
    id: data.id,
    entityType: data.entityType,
    entityId: data.entityId,
    operation: data.operation,
    payload: data.payload,
    createdAt: data.createdAt,
    isSynced: data.isSynced,
    syncedAt: data.syncedAt,
  );
}

// KDS Aggregated Data
class KdsSummary {
  final int activeOrdersCount;
  final Map<String, int> itemQuantities; // item name -> total quantity
  final Map<String, int> stationCounts; // station -> count

  KdsSummary({
    required this.activeOrdersCount,
    required this.itemQuantities,
    required this.stationCounts,
  });

  factory KdsSummary.fromOrders(List<Order> orders) {
    final itemQuantities = <String, int>{};
    final stationCounts = <String, int>{};

    for (final order in orders) {
      if (order.isOpen) {
        for (final item in order.items) {
          if (item.status != 'served') {
            final name = item.displayName;
            itemQuantities[name] = (itemQuantities[name] ?? 0) + item.quantity;

            final station = item.menuItem?.kitchenStation ?? 'general';
            stationCounts[station] = (stationCounts[station] ?? 0) + item.quantity;
          }
        }
      }
    }

    return KdsSummary(
      activeOrdersCount: orders.where((o) => o.isOpen).length,
      itemQuantities: itemQuantities,
      stationCounts: stationCounts,
    );
  }
}