import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../widgets/common_widgets.dart';
import 'order_builder_screen.dart';
import 'admin_settings_screen.dart';

class PosHomeScreen extends ConsumerStatefulWidget {
  const PosHomeScreen({super.key});

  @override
  ConsumerState<PosHomeScreen> createState() => _PosHomeScreenState();
}

class _PosHomeScreenState extends ConsumerState<PosHomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTab = 0; // 0 = Dine-In, 1 = Takeout

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() => _selectedTab = _tabController.index);
        ref.read(orderTypeProvider.notifier).state = _selectedTab == 0 ? OrderType.dineIn : OrderType.takeout;
        ref.read(currentTableProvider.notifier).state = null;
        ref.read(takeoutNameProvider.notifier).state = '';
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final currentOrder = ref.watch(orderBuilderProvider);

    return Scaffold(
      body: Row(
        children: [
          // Left Sidebar - Navigation
          _buildSidebar(user),

          // Main Content
          Expanded(
            child: Column(
              children: [
                // Top Bar
                _buildTopBar(user),

                // Tab Bar
                _buildTabBar(),

                // Content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildDineInView(),
                      _buildTakeoutView(),
                    ],
                  ),
                ),

                // Bottom Order Summary
                if (currentOrder != null && currentOrder.items.isNotEmpty)
                  _buildOrderSummary(currentOrder),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(User? user) {
    final theme = Theme.of(context);

    return Container(
      width: 280.w,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Column(
        children: [
          // User Profile
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2))),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30.r,
                  backgroundColor: theme.colorScheme.primary,
                  child: Text(
                    user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : '?',
                    style: GoogleFonts.inter(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Staff',
                        style: GoogleFonts.inter(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        user?.role.name.toUpperCase() ?? 'STAFF',
                        style: GoogleFonts.inter(
                          fontSize: 11.sp,
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Navigation Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              children: [
                _buildNavItem(
                  icon: Icons.restaurant,
                  label: 'New Order',
                  onTap: () {
                    ref.read(orderBuilderProvider.notifier).clear();
                    ref.read(currentTableProvider.notifier).state = null;
                    ref.read(takeoutNameProvider.notifier).state = '';
                  },
                ),
                _buildNavItem(
                  icon: Icons.history,
                  label: 'Recent Orders',
                  onTap: () => _showRecentOrders(),
                ),
                _buildNavItem(
                  icon: Icons.table_bar,
                  label: 'Table Overview',
                  onTap: () => _showTableOverview(),
                ),
                if (user?.role == UserRole.admin || user?.role == UserRole.manager)
                  _buildNavItem(
                    icon: Icons.settings,
                    label: 'Admin Settings',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AdminSettingsScreen()),
                    ),
                  ),
                _buildNavItem(
                  icon: Icons.logout,
                  label: 'Logout',
                  textColor: theme.colorScheme.error,
                  iconColor: theme.colorScheme.error,
                  onTap: () => _showLogoutDialog(),
                ),
              ],
            ),
          ),

          // Version Info
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2))),
            ),
            child: Text(
              'POS KDS v1.0.0',
              style: GoogleFonts.inter(
                fontSize: 11.sp,
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Row(
              children: [
                Icon(icon, size: 22.w, color: iconColor ?? theme.colorScheme.onSurface.withOpacity(0.7)),
                SizedBox(width: 12.w),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: textColor ?? theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(User? user) {
    final theme = Theme.of(context);
    final currentOrder = ref.watch(orderBuilderProvider);

    return Container(
      height: 70.h,
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(bottom: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2))),
      ),
      child: Row(
        children: [
          Text(
            'Point of Sale',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          const Spacer(),
          // Order indicator
          if (currentOrder != null && currentOrder.items.isNotEmpty)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart, size: 18.w, color: theme.colorScheme.onPrimaryContainer),
                  SizedBox(width: 8.w),
                  Text(
                    '${currentOrder.items.length} items • \$${currentOrder.totalAmount.toStringAsFixed(2)}',
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(width: 16.w),
          // Sync status
          _buildSyncIndicator(),
        ],
      ),
    );
  }

  Widget _buildSyncIndicator() {
    return Consumer(
      builder: (context, ref, _) {
        final connectivity = ref.watch(connectivityProvider);
        return Container(
          width: 12.w,
          height: 12.w,
          decoration: BoxDecoration(
            color: connectivity ? Colors.green : Colors.orange,
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  final connectivityProvider = StreamProvider<bool>((ref) async* {
    yield true; // Simplified - would use connectivity_plus in real app
  });

  Widget _buildTabBar() {
    final theme = Theme.of(context);

    return Container(
      height: 60.h,
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: theme.colorScheme.primary,
          borderRadius: BorderRadius.circular(10.r),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelStyle: GoogleFonts.inter(fontSize: 14.sp, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 14.sp, fontWeight: FontWeight.w500),
        labelColor: theme.colorScheme.onPrimary,
        unselectedLabelColor: theme.colorScheme.onSurface.withOpacity(0.6),
        tabs: const [
          Tab(icon: Icon(Icons.table_restaurant), text: 'Dine-In'),
          Tab(icon: Icon(Icons.takeout_dining), text: 'Takeout'),
        ],
      ),
    );
  }

  Widget _buildDineInView() {
    return Consumer(
      builder: (context, ref, _) {
        final tablesAsync = ref.watch(tablesProvider);
        final currentTable = ref.watch(currentTableProvider);

        return tablesAsync.when(
          data: (tables) {
            return Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section filter
                  _buildSectionFilter(tables),
                  SizedBox(height: 16.h),
                  // Tables Grid
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _getCrossAxisCount(context),
                        crossAxisSpacing: 12.w,
                        mainAxisSpacing: 12.h,
                        childAspectRatio: 1.0,
                      ),
                      itemCount: tables.length,
                      itemBuilder: (context, index) {
                        final table = tables[index];
                        final isSelected = currentTable?.id == table.id;
                        return TableCard(
                          table: table,
                          isSelected: isSelected,
                          onTap: table.status == TableStatus.available || isSelected
                              ? () {
                                  ref.read(currentTableProvider.notifier).state = table;
                                  _startDineInOrder(table);
                                }
                              : null,
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error loading tables: $e')),
        );
      },
    );
  }

  Widget _buildTakeoutView() {
    final takeoutName = ref.watch(takeoutNameProvider);

    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Takeout name input
          Text(
            'Customer Name / Pickup Number',
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),
          TextField(
            controller: TextEditingController(text: takeoutName),
            onChanged: (value) => ref.read(takeoutNameProvider.notifier).state = value,
            decoration: InputDecoration(
              hintText: 'Enter customer name or pickup number',
              hintStyle: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
              filled: true,
              prefixIcon: Icon(Icons.person_outline),
            ),
            style: GoogleFonts.inter(fontSize: 18.sp),
            textCapitalization: TextCapitalization.words,
          ),
          SizedBox(height: 24.h),
          // Quick pickup numbers
          Text(
            'Quick Pickup Numbers',
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: List.generate(20, (index) {
              final num = index + 1;
              return TouchButton(
                onPressed: () {
                  ref.read(takeoutNameProvider.notifier).state = 'Pickup #$num';
                  _startTakeoutOrder();
                },
                minWidth: 120.w,
                minHeight: 60.h,
                child: Text('Pickup #$num', style: GoogleFonts.inter(fontSize: 14.sp)),
              );
            }),
          ),
          SizedBox(height: 24.h),
          // Start order button
          SizedBox(
            width: double.infinity,
            child: TouchButton(
              onPressed: takeoutName.isNotEmpty ? _startTakeoutOrder : null,
              minHeight: 56.h,
              child: Text('START TAKEOUT ORDER', style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionFilter(List<RestaurantTable> tables) {
    final sections = tables.map((t) => t.section ?? 'Main').toSet().toList()..sort();
    final theme = Theme.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          TouchButton(
            onPressed: () {}, // Filter logic would go here
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            child: Text('All Tables'),
          ),
          ...sections.map((section) => Padding(
            padding: EdgeInsets.only(left: 8.w),
            child: TouchButton(
              onPressed: () {},
              child: Text(section),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(Order order) {
    final theme = Theme.of(context);

    return Container(
      height: 140.h,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Order Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: order.type == OrderType.dineIn
                            ? theme.colorScheme.primary
                            : theme.colorScheme.secondary,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        order.type == OrderType.dineIn
                            ? 'TABLE ${order.tableNumber ?? '?'}'
                            : 'TAKEOUT',
                        style: GoogleFonts.inter(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: order.type == OrderType.dineIn
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSecondary,
                        ),
                      ),
                    ),
                    if (order.type == OrderType.takeout && order.takeoutName != null) ...[
                      SizedBox(width: 8.w),
                      Text(
                        order.takeoutName!,
                        style: GoogleFonts.inter(fontSize: 13.sp, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  '${order.items.length} items • Subtotal: \$${order.subtotal.toStringAsFixed(2)}',
                  style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                Text(
                  'Total: \$${order.totalAmount.toStringAsFixed(2)}',
                  style: GoogleFonts.inter(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          // Actions
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TouchButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OrderBuilderScreen()),
                ),
                minWidth: 160.w,
                minHeight: 48.h,
                child: Text('VIEW / EDIT ORDER', style: GoogleFonts.inter(fontSize: 13.sp, fontWeight: FontWeight.w700)),
              ),
              SizedBox(height: 8.h),
              TouchButton(
                onPressed: () => _showPaymentDialog(order),
                backgroundColor: theme.colorScheme.secondary,
                foregroundColor: theme.colorScheme.onSecondary,
                minWidth: 160.w,
                minHeight: 48.h,
                child: Text('PAYMENT', style: GoogleFonts.inter(fontSize: 13.sp, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width - 280; // minus sidebar
    if (width > 1200) return 6;
    if (width > 900) return 5;
    if (width > 600) return 4;
    return 3;
  }

  void _startDineInOrder(RestaurantTable table) {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    ref.read(orderBuilderProvider.notifier).startNewOrder(
      type: OrderType.dineIn,
      waiterId: user.id,
      tableId: table.id,
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OrderBuilderScreen()),
    );
  }

  void _startTakeoutOrder() {
    final user = ref.read(currentUserProvider);
    final takeoutName = ref.read(takeoutNameProvider);
    if (user == null) return;

    ref.read(orderBuilderProvider.notifier).startNewOrder(
      type: OrderType.takeout,
      waiterId: user.id,
      takeoutName: takeoutName,
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OrderBuilderScreen()),
    );
  }

  void _showRecentOrders() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _RecentOrdersSheet(),
    );
  }

  void _showTableOverview() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _TableOverviewSheet(),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout', style: GoogleFonts.inter()),
        content: Text('Are you sure you want to logout?', style: GoogleFonts.inter()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(currentUserProvider.notifier).state = null;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: Text('Logout', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
  }

  void _showPaymentDialog(Order order) {
    showDialog(
      context: context,
      builder: (context) => _PaymentDialog(order: order),
    );
  }
}

class _RecentOrdersSheet extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dbService = ref.read(databaseServiceProvider);

    return FutureBuilder<List<Order>>(
      future: dbService.getOrdersByDateRange(
        DateTime.now().subtract(const Duration(days: 7)),
        DateTime.now(),
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final orders = snapshot.data!;
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          builder: (context, scrollController) {
            return Container(
              padding: EdgeInsets.all(16.w),
              child: Column(
                children: [
                  Text('Recent Orders', style: GoogleFonts.inter(fontSize: 18.sp, fontWeight: FontWeight.w700)),
                  SizedBox(height: 16.h),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: order.type == OrderType.dineIn
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.secondary,
                            child: Text(
                              order.type == OrderType.dineIn ? 'T' : 'O',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ),
                          title: Text(order.orderNumber, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            '${order.type == OrderType.dineIn ? 'Table ${order.tableNumber}' : 'Takeout'} • ${order.waiterName} • \$${order.totalAmount.toStringAsFixed(2)}',
                            style: GoogleFonts.inter(fontSize: 12.sp),
                          ),
                          trailing: Text(
                            order.status.name.toUpperCase(),
                            style: GoogleFonts.inter(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: order.status == OrderStatus.completed
                                  ? Colors.green
                                  : order.status == OrderStatus.cancelled
                                      ? Colors.red
                                      : Colors.orange,
                            ),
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
}

class _TableOverviewSheet extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tablesAsync = ref.watch(tablesProvider);

    return tablesAsync.when(
      data: (tables) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          builder: (context, scrollController) {
            return Container(
              padding: EdgeInsets.all(16.w),
              child: Column(
                children: [
                  Text('Table Overview', style: GoogleFonts.inter(fontSize: 18.sp, fontWeight: FontWeight.w700)),
                  SizedBox(height: 16.h),
                  Expanded(
                    child: GridView.builder(
                      controller: scrollController,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 12.w,
                        mainAxisSpacing: 12.h,
                        childAspectRatio: 1.0,
                      ),
                      itemCount: tables.length,
                      itemBuilder: (context, index) {
                        final table = tables[index];
                        return TableCard(table: table);
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _PaymentDialog extends ConsumerWidget {
  final Order order;

  const _PaymentDialog({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final balanceDue = order.balanceDue;
    final methods = ['Cash', 'Card', 'Mobile Pay', 'Gift Card', 'Split'];

    return AlertDialog(
      title: Text('Process Payment', style: GoogleFonts.inter()),
      content: SizedBox(
        width: 400.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Balance due
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Balance Due', style: GoogleFonts.inter(fontSize: 14.sp)),
                  Text(
                    '\$${balanceDue.toStringAsFixed(2)}',
                    style: GoogleFonts.inter(fontSize: 24.sp, fontWeight: FontWeight.w700, color: theme.colorScheme.primary),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            // Payment methods
            Text('Payment Method', style: GoogleFonts.inter(fontSize: 14.sp, fontWeight: FontWeight.w600)),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: methods.map((method) => ChoiceChip(
                label: Text(method, style: GoogleFonts.inter()),
                selected: false,
                onSelected: (_) => _processPayment(method, balanceDue),
              )).toList(),
            ),
            SizedBox(height: 16.h),
            // Quick cash amounts
            Text('Quick Cash', style: GoogleFonts.inter(fontSize: 14.sp, fontWeight: FontWeight.w600)),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [balanceDue, 10, 20, 50, 100].map((amt) => TouchButton(
                onPressed: () => _processPayment('Cash', amt.toDouble()),
                minWidth: 80.w,
                child: Text('\$${amt.toStringAsFixed(0)}'),
              )).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
      ],
    );
  }

  void _processPayment(String method, double amount) {
    // Implementation would go here
    Navigator.pop(navigatorKey.currentContext!);
  }
}

final navigatorKey = GlobalKey<NavigatorState>();