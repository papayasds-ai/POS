import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../widgets/common_widgets.dart';
import '../services/printing_service.dart';

class KdsScreen extends ConsumerStatefulWidget {
  const KdsScreen({super.key});

  @override
  ConsumerState<KdsScreen> createState() => _KdsScreenState();
}

class _KdsScreenState extends ConsumerState<KdsScreen> with TickerProviderStateMixin {
  late TabController _stationTabController;
  String _selectedStation = 'all';

  @override
  void initState() {
    super.initState();
    _stationTabController = TabController(length: 1, vsync: this);
    // Load initial orders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(kdsProvider.notifier).loadOrders();
    });

    // Auto-refresh timer
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 10));
      if (mounted && ref.read(kdsAutoRefreshProvider)) {
        ref.read(kdsProvider.notifier).refresh();
      }
      return mounted;
    });
  }

  @override
  void dispose() {
    _stationTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(kdsProvider);
    final summary = KdsSummary.fromOrders(orders);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      body: Column(
        children: [
          // Header
          _buildHeader(user, summary),

          // Station Tabs
          _buildStationTabs(summary),

          // Orders List
          Expanded(
            child: orders.isEmpty
                ? _buildEmptyState()
                : _buildOrdersList(orders),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(User? user, KdsSummary summary) {
    final theme = Theme.of(context);

    return Container(
      height: 100.h,
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(bottom: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2))),
      ),
      child: Row(
        children: [
          // Logo & Title
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(Icons.kitchen, size: 28.w, color: theme.colorScheme.onPrimary),
              ),
              SizedBox(width: 16.w),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kitchen Display System',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Text(
                    'Chef: ${user?.name ?? 'Kitchen Staff'}',
                    style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const Spacer(),

          // Summary Stats
          Row(
            children: [
              _buildStatCard(
                'Active Orders',
                '${summary.activeOrdersCount}',
                Icons.receipt_long,
                theme.colorScheme.primary,
              ),
              SizedBox(width: 16.w),
              _buildStatCard(
                'Items to Prep',
                '${summary.itemQuantities.values.fold(0, (a, b) => a + b)}',
                Icons.inventory_2,
                theme.colorScheme.secondary,
              ),
              SizedBox(width: 16.w),
              // Auto-refresh toggle
              Consumer(
                builder: (context, ref, _) {
                  final autoRefresh = ref.watch(kdsAutoRefreshProvider);
                  return TouchButton(
                    onPressed: () => ref.read(kdsAutoRefreshProvider.notifier).state = !autoRefresh,
                    backgroundColor: autoRefresh ? Colors.green : theme.colorScheme.surfaceContainerHighest,
                    foregroundColor: autoRefresh ? Colors.white : theme.colorScheme.onSurface,
                    minWidth: 140.w,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(autoRefresh ? Icons.sync : Icons.sync_disabled, size: 18.w),
                        SizedBox(width: 8.w),
                        Text(autoRefresh ? 'Auto Refresh ON' : 'Auto Refresh OFF'),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20.w, color: color),
          SizedBox(width: 10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: GoogleFonts.robotoMono(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 11.sp,
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStationTabs(KdsSummary summary) {
    final theme = Theme.of(context);
    final stations = ['all', ...summary.stationCounts.keys.toList()..sort()];

    _stationTabController = TabController(length: stations.length, vsync: this);

    return Container(
      height: 56.h,
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: TabBar(
        controller: _stationTabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicator: BoxDecoration(
          color: theme.colorScheme.primary,
          borderRadius: BorderRadius.circular(10.r),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelStyle: GoogleFonts.inter(fontSize: 12.sp, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 12.sp, fontWeight: FontWeight.w500),
        labelColor: theme.colorScheme.onPrimary,
        unselectedLabelColor: theme.colorScheme.onSurface.withOpacity(0.6),
        onTap: (index) => setState(() => _selectedStation = stations[index]),
        tabs: stations.map((station) {
          final count = station == 'all'
              ? summary.itemQuantities.values.fold(0, (a, b) => a + b)
              : summary.stationCounts[station] ?? 0;
          return Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(station == 'all' ? 'ALL' : station.toUpperCase()),
                SizedBox(width: 6.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onPrimary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    '$count',
                    style: GoogleFonts.robotoMono(fontSize: 10.sp, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/animations/kitchen_empty.json',
            width: 200.w,
            height: 200.w,
            errorBuilder: (_, __, ___) => Icon(
              Icons.kitchen_outlined,
              size: 100.w,
              color: theme.colorScheme.onSurface.withOpacity(0.3),
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            'No Active Orders',
            style: GoogleFonts.inter(
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Orders will appear here automatically',
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersList(List<Order> orders) {
    final filteredOrders = _selectedStation == 'all'
        ? orders
        : orders.where((o) => o.items.any((i) => i.menuItem?.kitchenStation == _selectedStation)).toList();

    if (filteredOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.filter_list_off, size: 64.w, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
            SizedBox(height: 16.h),
            Text(
              'No orders for ${_selectedStation.toUpperCase()} station',
              style: GoogleFonts.inter(fontSize: 16.sp, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: filteredOrders.length,
      itemBuilder: (context, index) {
        final order = filteredOrders[index];
        return KdsOrderCard(
          order: order,
          onItemPrepped: () => _markItemPrepped(order),
          onItemReady: () => _markItemReady(order),
          onBumpOrder: () => _bumpOrder(order),
          onRecallOrder: () => _recallOrder(order),
        ).animate().fadeIn(delay: Duration(milliseconds: 50 * index)).slideX(begin: 0.2);
      },
    );
  }

  Future<void> _markItemPrepped(Order order) async {
    // Find first pending item
    final pendingItem = order.items.firstWhere(
      (i) => i.status == 'pending',
      orElse: () => order.items.first,
    );
    await ref.read(kdsProvider.notifier).markItemPrepped(pendingItem.id);
  }

  Future<void> _markItemReady(Order order) async {
    // Find first prepping item
    final preppingItem = order.items.firstWhere(
      (i) => i.status == 'prepping',
      orElse: () => order.items.first,
    );
    await ref.read(kdsProvider.notifier).markItemReady(preppingItem.id);
  }

  Future<void> _bumpOrder(Order order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Mark Order Ready', style: GoogleFonts.inter()),
        content: Text('Mark entire order as ready for pickup/serving?', style: GoogleFonts.inter()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel')),
          TouchButton(onPressed: () => Navigator.pop(context, true), child: Text('Yes, Ready')),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(kdsProvider.notifier).bumpOrder(order.id);

      // Print kitchen ticket if enabled
      final dbService = ref.read(databaseServiceProvider);
      final autoPrint = await dbService.getSetting('auto_print_kitchen_ticket');
      if (autoPrint == 'true') {
        await PrintingService.printKitchenTicket(order);
      }
    }
  }

  Future<void> _recallOrder(Order order) async {
    await ref.read(kdsProvider.notifier).recallOrder(order.id);
  }
}