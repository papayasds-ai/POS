import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

part 'database.g.dart';

/// Enums for order types and statuses
enum OrderType { dineIn, takeout }
enum OrderStatus { open, inProgress, ready, completed, cancelled, paid }
enum PaymentStatus { unpaid, partial, paid, refunded }
enum TableStatus { available, occupied, needsBill, reserved }
enum UserRole { admin, manager, waiter, cashier, chef }

/// Tables
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get pin => text().withLength(min: 4, max: 6)();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get role => text().map(const UserRoleConverter())();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastLogin => dateTime().nullable()();
}

class Tables extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get number => integer()();
  TextColumn get section => text().withLength(max: 50).nullable()();
  IntColumn get capacity => integer().withDefault(const Constant(4))();
  TextColumn get status => text().map(const TableStatusConverter()).withDefault(const Constant(TableStatus.available))();
  IntColumn get currentOrderId => integer().nullable().references(Orders, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get displayName => text().withLength(min: 1, max: 100)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get iconName => text().nullable()();
  TextColumn get colorHex => text().nullable()();
}

class MenuItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().references(Categories, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get description => text().nullable()();
  RealColumn get price => real()();
  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();
  BoolColumn get isPopular => boolean().withDefault(const Constant(false))();
  TextColumn get imagePath => text().nullable()();
  IntColumn get prepTimeMinutes => integer().withDefault(const Constant(0))();
  TextColumn get kitchenStation => text().nullable()(); // e.g., 'grill', 'fryer', 'salad', 'bar'
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class Modifiers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get menuItemId => integer().references(MenuItems, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  RealColumn get priceAdjustment => real().withDefault(const Constant(0.0))();
  BoolColumn get isRequired => boolean().withDefault(const Constant(false))();
  IntColumn get maxSelections => integer().withDefault(const Constant(1))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

class ModifierOptions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get modifierId => integer().references(Modifiers, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  RealColumn get priceAdjustment => real().withDefault(const Constant(0.0))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

class Orders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get orderNumber => text().unique()(); // Human-readable: ORD-20241205-0001
  TextColumn get type => text().map(const OrderTypeConverter())();
  IntColumn get tableId => integer().nullable().references(Tables, #id, onDelete: KeyAction.setNull)();
  TextColumn get takeoutName => text().nullable()(); // Customer name or pickup number for takeout
  IntColumn get waiterId => integer().references(Users, #id)();
  TextColumn get status => text().map(const OrderStatusConverter()).withDefault(const Constant(OrderStatus.open))();
  TextColumn get paymentStatus => text().map(const PaymentStatusConverter()).withDefault(const Constant(PaymentStatus.unpaid))();
  RealColumn get subtotal => real().withDefault(const Constant(0.0))();
  RealColumn get taxAmount => real().withDefault(const Constant(0.0))();
  RealColumn get discountAmount => real().withDefault(const Constant(0.0))();
  RealColumn get totalAmount => real().withDefault(const Constant(0.0))();
  RealColumn get paidAmount => real().withDefault(const Constant(0.0))();
  TextColumn get notes => text().nullable()(); // General order notes
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get syncedAt => dateTime().nullable()(); // For offline sync tracking
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))(); // pending, synced, conflict
}

class OrderItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get orderId => integer().references(Orders, #id, onDelete: KeyAction.cascade)();
  IntColumn get menuItemId => integer().references(MenuItems, #id)();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  RealColumn get unitPrice => real()(); // Price at time of order
  RealColumn get totalPrice => real()();
  TextColumn get kitchenNotes => text().nullable()(); // Special instructions per item
  TextColumn get status => text().withDefault(const Constant('pending'))(); // pending, prepping, ready, served
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get preppedAt => dateTime().nullable()();
  DateTimeColumn get readyAt => dateTime().nullable()();
}

class OrderItemModifiers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get orderItemId => integer().references(OrderItems, #id, onDelete: KeyAction.cascade)();
  IntColumn get modifierOptionId => integer().references(ModifierOptions, #id)();
  RealColumn get priceAdjustment => real().withDefault(const Constant(0.0))();
}

class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get orderId => integer().references(Orders, #id, onDelete: KeyAction.cascade)();
  TextColumn get method => text()(); // cash, card, mobile, gift_card, split
  RealColumn get amount => real()();
  TextColumn get reference => text().nullable()(); // Transaction ID, last 4 digits, etc.
  TextColumn get status => text().withDefault(const Constant('completed'))(); // completed, refunded, voided
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get processedBy => integer().references(Users, #id)();
}

class Settings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get key => text().unique()();
  TextColumn get value => text()();
  TextColumn get description => text().nullable()();
  TextColumn get type => text().withDefault(const Constant('string'))(); // string, int, double, bool, json
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class SyncLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()(); // orders, menu_items, tables, etc.
  IntColumn get entityId => integer()();
  TextColumn get operation => text()(); // create, update, delete
  TextColumn get payload => text()(); // JSON
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  DateTimeColumn get syncedAt => dateTime().nullable()();
}

/// Type Converters
class OrderTypeConverter extends TypeConverter<OrderType, String> {
  const OrderTypeConverter();
  @override
  OrderType fromSql(String fromDb) => OrderType.values.firstWhere(
    (e) => e.name == fromDb,
    orElse: () => OrderType.dineIn,
  );
  @override
  String toSql(OrderType value) => value.name;
}

class OrderStatusConverter extends TypeConverter<OrderStatus, String> {
  const OrderStatusConverter();
  @override
  OrderStatus fromSql(String fromDb) => OrderStatus.values.firstWhere(
    (e) => e.name == fromDb,
    orElse: () => OrderStatus.open,
  );
  @override
  String toSql(OrderStatus value) => value.name;
}

class PaymentStatusConverter extends TypeConverter<PaymentStatus, String> {
  const PaymentStatusConverter();
  @override
  PaymentStatus fromSql(String fromDb) => PaymentStatus.values.firstWhere(
    (e) => e.name == fromDb,
    orElse: () => PaymentStatus.unpaid,
  );
  @override
  String toSql(PaymentStatus value) => value.name;
}

class TableStatusConverter extends TypeConverter<TableStatus, String> {
  const TableStatusConverter();
  @override
  TableStatus fromSql(String fromDb) => TableStatus.values.firstWhere(
    (e) => e.name == fromDb,
    orElse: () => TableStatus.available,
  );
  @override
  String toSql(TableStatus value) => value.name;
}

class UserRoleConverter extends TypeConverter<UserRole, String> {
  const UserRoleConverter();
  @override
  UserRole fromSql(String fromDb) => UserRole.values.firstWhere(
    (e) => e.name == fromDb,
    orElse: () => UserRole.waiter,
  );
  @override
  String toSql(UserRole value) => value.name;
}

/// Database Class
@DriftDatabase(tables: [
  Users,
  Tables,
  Categories,
  MenuItems,
  Modifiers,
  ModifierOptions,
  Orders,
  OrderItems,
  OrderItemModifiers,
  Payments,
  Settings,
  SyncLog,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _seedInitialData();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Future migrations here
    },
  );

  Future<void> _seedInitialData() async {
    // Default admin user (PIN: 1234)
    await into(users).insert(UsersCompanion.insert(
      pin: '1234',
      name: 'Admin',
      role: UserRole.admin,
    ));

    // Default waiter (PIN: 1111)
    await into(users).insert(UsersCompanion.insert(
      pin: '1111',
      name: 'John Waiter',
      role: UserRole.waiter,
    ));

    // Default cashier (PIN: 2222)
    await into(users).insert(UsersCompanion.insert(
      pin: '2222',
      name: 'Jane Cashier',
      role: UserRole.cashier,
    ));

    // Default chef (PIN: 3333)
    await into(users).insert(UsersCompanion.insert(
      pin: '3333',
      name: 'Chef Mike',
      role: UserRole.chef,
    ));

    // Default tables (1-20)
    for (int i = 1; i <= 20; i++) {
      await into(tables).insert(TablesCompanion.insert(
        number: i,
        section: i <= 10 ? 'Main Floor' : 'Patio',
        capacity: i <= 5 ? 2 : (i <= 15 ? 4 : 6),
      ));
    }

    // Default categories
    final startersId = await into(categories).insert(CategoriesCompanion.insert(
      name: 'starters',
      displayName: 'Starters',
      sortOrder: 1,
      iconName: 'restaurant',
      colorHex: '#FF6B35',
    ));

    final mainsId = await into(categories).insert(CategoriesCompanion.insert(
      name: 'mains',
      displayName: 'Main Courses',
      sortOrder: 2,
      iconName: 'restaurant_menu',
      colorHex: '#2E86AB',
    ));

    final drinksId = await into(categories).insert(CategoriesCompanion.insert(
      name: 'drinks',
      displayName: 'Drinks',
      sortOrder: 3,
      iconName: 'local_bar',
      colorHex: '#A23B72',
    ));

    final dessertsId = await into(categories).insert(CategoriesCompanion.insert(
      name: 'desserts',
      displayName: 'Desserts',
      sortOrder: 4,
      iconName: 'cake',
      colorHex: '#F18F01',
    ));

    // Sample menu items
    final burgerId = await into(menuItems).insert(MenuItemsCompanion.insert(
      categoryId: mainsId,
      name: 'Classic Burger',
      description: 'Beef patty, lettuce, tomato, cheese, special sauce',
      price: 12.99,
      isPopular: true,
      prepTimeMinutes: 12,
      kitchenStation: 'grill',
      sortOrder: 1,
    ));

    final friesId = await into(menuItems).insert(MenuItemsCompanion.insert(
      categoryId: startersId,
      name: 'French Fries',
      description: 'Crispy golden fries with sea salt',
      price: 4.99,
      isPopular: true,
      prepTimeMinutes: 5,
      kitchenStation: 'fryer',
      sortOrder: 1,
    ));

    final saladId = await into(menuItems).insert(MenuItemsCompanion.insert(
      categoryId: startersId,
      name: 'Caesar Salad',
      description: 'Romaine, parmesan, croutons, caesar dressing',
      price: 8.99,
      prepTimeMinutes: 8,
      kitchenStation: 'salad',
      sortOrder: 2,
    ));

    final sodaId = await into(menuItems).insert(MenuItemsCompanion.insert(
      categoryId: drinksId,
      name: 'Soft Drink',
      description: 'Coke, Diet Coke, Sprite, Fanta',
      price: 2.99,
      prepTimeMinutes: 1,
      kitchenStation: 'bar',
      sortOrder: 1,
    ));

    final coffeeId = await into(menuItems).insert(MenuItemsCompanion.insert(
      categoryId: drinksId,
      name: 'Coffee',
      description: 'Freshly brewed coffee',
      price: 3.49,
      prepTimeMinutes: 2,
      kitchenStation: 'bar',
      sortOrder: 2,
    ));

    final iceCreamId = await into(menuItems).insert(MenuItemsCompanion.insert(
      categoryId: dessertsId,
      name: 'Ice Cream Sundae',
      description: 'Vanilla ice cream, chocolate sauce, whipped cream, cherry',
      price: 6.99,
      prepTimeMinutes: 5,
      kitchenStation: 'dessert',
      sortOrder: 1,
    ));

    // Modifiers for burger
    final donenessId = await into(modifiers).insert(ModifiersCompanion.insert(
      menuItemId: burgerId,
      name: 'Doneness',
      isRequired: true,
      maxSelections: 1,
      sortOrder: 1,
    ));

    await into(modifierOptions).insertAll([
      ModifierOptionsCompanion.insert(modifierId: donenessId, name: 'Rare', sortOrder: 1, isDefault: const Value(true)),
      ModifierOptionsCompanion.insert(modifierId: donenessId, name: 'Medium Rare', sortOrder: 2),
      ModifierOptionsCompanion.insert(modifierId: donenessId, name: 'Medium', sortOrder: 3),
      ModifierOptionsCompanion.insert(modifierId: donenessId, name: 'Medium Well', sortOrder: 4),
      ModifierOptionsCompanion.insert(modifierId: donenessId, name: 'Well Done', sortOrder: 5),
    ]);

    final cheeseId = await into(modifiers).insert(ModifiersCompanion.insert(
      menuItemId: burgerId,
      name: 'Cheese',
      priceAdjustment: 1.00,
      isRequired: false,
      maxSelections: 1,
      sortOrder: 2,
    ));

    await into(modifierOptions).insertAll([
      ModifierOptionsCompanion.insert(modifierId: cheeseId, name: 'American', priceAdjustment: 1.00, sortOrder: 1, isDefault: const Value(true)),
      ModifierOptionsCompanion.insert(modifierId: cheeseId, name: 'Cheddar', priceAdjustment: 1.00, sortOrder: 2),
      ModifierOptionsCompanion.insert(modifierId: cheeseId, name: 'Swiss', priceAdjustment: 1.00, sortOrder: 3),
      ModifierOptionsCompanion.insert(modifierId: cheeseId, name: 'Blue Cheese', priceAdjustment: 1.50, sortOrder: 4),
      ModifierOptionsCompanion.insert(modifierId: cheeseId, name: 'No Cheese', priceAdjustment: 0.00, sortOrder: 5),
    ]);

    // Modifiers for salad
    final dressingId = await into(modifiers).insert(ModifiersCompanion.insert(
      menuItemId: saladId,
      name: 'Dressing',
      isRequired: true,
      maxSelections: 1,
      sortOrder: 1,
    ));

    await into(modifierOptions).insertAll([
      ModifierOptionsCompanion.insert(modifierId: dressingId, name: 'Caesar', sortOrder: 1, isDefault: const Value(true)),
      ModifierOptionsCompanion.insert(modifierId: dressingId, name: 'Ranch', sortOrder: 2),
      ModifierOptionsCompanion.insert(modifierId: dressingId, name: 'Balsamic', sortOrder: 3),
      ModifierOptionsCompanion.insert(modifierId: dressingId, name: 'On the Side', sortOrder: 4),
    ]);

    // Default settings
    await into(settings).insertAll([
      SettingsCompanion.insert(
        key: 'restaurant_name',
        value: 'The Rustic Table',
        description: 'Restaurant name printed on receipts',
      ),
      SettingsCompanion.insert(
        key: 'restaurant_address',
        value: '123 Main Street, City, State 12345',
        description: 'Restaurant address printed on receipts',
      ),
      SettingsCompanion.insert(
        key: 'restaurant_phone',
        value: '(555) 123-4567',
        description: 'Restaurant phone printed on receipts',
      ),
      SettingsCompanion.insert(
        key: 'wifi_ssid',
        value: 'TheRusticTable_Guest',
        description: 'Wi-Fi network name printed on receipts',
      ),
      SettingsCompanion.insert(
        key: 'wifi_password',
        value: 'TastyFood2024!',
        description: 'Wi-Fi password printed on receipts',
      ),
      SettingsCompanion.insert(
        key: 'tax_rate',
        value: '0.0825',
        description: 'Tax rate (8.25%)',
        type: const Value('double'),
      ),
      SettingsCompanion.insert(
        key: 'currency_symbol',
        value: '\$',
        description: 'Currency symbol',
      ),
      SettingsCompanion.insert(
        key: 'receipt_footer',
        value: 'Thank you for dining with us!\nFollow us @TheRusticTable',
        description: 'Footer text on receipts',
      ),
      SettingsCompanion.insert(
        key: 'order_timeout_minutes',
        value: '30',
        description: 'Minutes before order turns red on KDS',
        type: const Value('int'),
      ),
      SettingsCompanion.insert(
        key: 'warning_timeout_minutes',
        value: '15',
        description: 'Minutes before order turns yellow on KDS',
        type: const Value('int'),
      ),
      SettingsCompanion.insert(
        key: 'auto_print_kitchen_ticket',
        value: 'true',
        description: 'Automatically print kitchen ticket when order placed',
        type: const Value('bool'),
      ),
      SettingsCompanion.insert(
        key: 'auto_print_customer_receipt',
        value: 'false',
        description: 'Automatically print customer receipt when order placed',
        type: const Value('bool'),
      ),
      SettingsCompanion.insert(
        key: 'printer_type',
        value: 'network',
        description: 'Printer type: bluetooth, usb, network',
      ),
      SettingsCompanion.insert(
        key: 'printer_ip',
        value: '192.168.1.100',
        description: 'Network printer IP address',
      ),
      SettingsCompanion.insert(
        key: 'printer_port',
        value: '9100',
        description: 'Network printer port',
      ),
      SettingsCompanion.insert(
        key: 'paper_width',
        value: '80',
        description: 'Paper width in mm (58 or 80)',
        type: const Value('int'),
      ),
    ]);
  }
}

/// Database connection
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'pos_kds.db'));
    return NativeDatabase.createInBackground(file);
  });
}