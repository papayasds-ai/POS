import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
import 'package:flutter_screenutil/flutter_screenutil.dart'
import 'package:google_fonts/google_fonts.dart'
import 'package:flutter_animate/flutter_animate.dart'
import '../models/models.dart'
import '../providers/app_providers.dart'
import '../widgets/common_widgets.dart'

class OrderBuilderScreen extends ConsumerStatefulWidget {
  const OrderBuilderScreen({super.key})

  @override
  ConsumerState<OrderBuilderScreen> createState() => _OrderBuilderScreenState()
}

class _OrderBuilderScreenState extends ConsumerState<OrderBuilderScreen> with SingleTickerProviderStateMixin {
  late TabController _categoryTabController
  String _searchQuery = ''

  @override
  void initState() {
    super.initState()
    _categoryTabController = TabController(length: 1, vsync: this)
  }

  @override
  void dispose() {
    _categoryTabController.dispose()
    super.dispose()
  }

  @override
  Widget build(BuildContext context) {
    final order = ref.watch(orderBuilderProvider)
    final categoriesAsync = ref.watch(categoriesProvider)
    final menuItemsAsync = ref.watch(menuItemsProvider)

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Order Builder')),
        body: Center(child: Text('No active order. Start a new order from POS Home.')),
      )
    }

    return Scaffold(
      body: Row(
        children: [
          // Left Panel - Menu
          _buildMenuPanel(categoriesAsync, menuItemsAsync),

          // Divider
          VerticalDivider(width: 1, thickness: 1, color: Theme.of(context).colorScheme.outline.withOpacity(0.2)),

          // Right Panel - Order Details
          _buildOrderPanel(order),
        ],
      ),
    )
  }

  Widget _buildMenuPanel(AsyncValue<List<Category>> categoriesAsync, AsyncValue<List<MenuItem>> menuItemsAsync) {
    final theme = Theme.of(context)

    return SizedBox(
      width: 420.w,
      child: Column(
        children: [
          // Header
          Container(
            height: 70.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(bottom: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2))),
            ),
            child: Row(
              children: [
                Text(
                  'Menu',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const Spacer(),
                TouchButton(
                  onPressed: () => _showDiscountDialog(order!),
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  foregroundColor: theme.colorScheme.onSecondaryContainer,
                  child: Text('Discount'),
                ),
                SizedBox(width: 8.w),
                TouchButton(
                  onPressed: () => _showNotesDialog(order!),
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  foregroundColor: theme.colorScheme.onSecondaryContainer,
                  child: Text('Notes'),
                ),
              ],
            ),
          ),

          // Search Bar
          Container(
            padding: EdgeInsets.all(12.w),
            color: theme.colorScheme.surface,
            child: SearchBarWidget(
              controller: TextEditingController(text: _searchQuery),
              onChanged: (value) => setState(() => _searchQuery = value),
              hintText: 'Search menu items...',
            ),
          ),

          // Categories Tabs
          categoriesAsync.when(
            data: (categories) {
              if (categories.isEmpty) {
                return Expanded(child: Center(child: Text('No categories found')))
              }

              _categoryTabController = TabController(length: categories.length, vsync: this)

              return Container(
                color: theme.colorScheme.surface,
                child: TabBar(
                  controller: _categoryTabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  indicatorColor: theme.colorScheme.primary,
                  labelStyle: GoogleFonts.inter(fontSize: 13.sp, fontWeight: FontWeight.w600),
                  unselectedLabelStyle: GoogleFonts.inter(fontSize: 13.sp, fontWeight: FontWeight.w500),
                  labelColor: theme.colorScheme.primary,
                  unselectedLabelColor: theme.colorScheme.onSurface.withOpacity(0.6),
                  tabs: categories.map((c) => Tab(text: c.displayName)).toList(),
                ),
              )
            },
            loading: () => Container(
              height: 50.h,
              color: theme.colorScheme.surface,
              child: const Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Container(
              height: 50.h,
              color: theme.colorScheme.surface,
              child: Center(child: Text('Error: $e')),
            ),
          ),

          // Menu Items Grid
          Expanded(
            child: categoriesAsync.when(
              data: (categories) {
                if (categories.isEmpty) return const Center(child: Text('No categories'))

                return TabBarView(
                  controller: _categoryTabController,
                  children: categories.map((category) {
                    return _buildCategoryItems(category.id, menuItemsAsync)
                  }).toList(),
                )
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    )
  }

  Widget _buildCategoryItems(int categoryId, AsyncValue<List<MenuItem>> menuItemsAsync) {
    return menuItemsAsync.when(
      data: (items) {
        final categoryItems = items.where((item) => item.categoryId == categoryId && item.isAvailable).toList()

        if (_searchQuery.isNotEmpty) {
          final query = _searchQuery.toLowerCase()
          categoryItems.retainWhere((item) =>
            item.name.toLowerCase().contains(query) ||
            (item.description?.toLowerCase().contains(query) ?? false)
          )
        }

        if (categoryItems.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 48.w, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
                SizedBox(height: 16.h),
                Text(
                  _searchQuery.isEmpty ? 'No items in this category' : 'No items match your search',
                  style: GoogleFonts.inter(fontSize: 14.sp, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                ),
              ],
            ),
          )
        }

        return GridView.builder(
          padding: EdgeInsets.all(12.w),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            childAspectRatio: 0.85,
          ),
          itemCount: categoryItems.length,
          itemBuilder: (context, index) {
            final item = categoryItems[index]
            return MenuItemCard(
              item: item,
              isPopular: item.isPopular,
              onTap: () => _showItemDetail(item),
            )
          },
        )
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    )
  }

  Widget _buildOrderPanel(Order order) {
    final theme = Theme.of(context)

    return Expanded(
      child: Column(
        children: [
          // Order Header
          Container(
            height: 70.h,
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(bottom: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2))),
            ),
            child: Row(
              children: [
                // Order Type Badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: order.type == OrderType.dineIn
                        ? theme.colorScheme.primary
                        : theme.colorScheme.secondary,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    order.type == OrderType.dineIn
                        ? 'TABLE ${order.tableNumber ?? '?'}'
                        : 'TAKEOUT${order.takeoutName != null ? ' - ${order.takeoutName}' : ''}',
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: order.type == OrderType.dineIn
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSecondary,
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                // Waiter
                Text(
                  'Waiter: ${order.waiterName ?? 'Unknown'}',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                const Spacer(),
                // Order Number
                Text(
                  order.orderNumber.isNotEmpty ? order.orderNumber : 'New Order',
                  style: GoogleFonts.robotoMono(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),

          // Order Items List
          Expanded(
            child: order.items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_shopping_cart,
                          size: 64.w,
                          color: theme.colorScheme.onSurface.withOpacity(0.3),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'No items in order',
                          style: GoogleFonts.inter(
                            fontSize: 18.sp,
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Tap items from the menu to add them',
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            color: theme.colorScheme.onSurface.withOpacity(0.4),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.all(16.w),
                    itemCount: order.items.length,
                    itemBuilder: (context, index) {
                      final item = order.items[index]
                      return OrderItemTile(
                        item: item,
                        index: index,
                        onIncrement: () => ref.read(orderBuilderProvider.notifier).updateItemQuantity(index, item.quantity + 1),
                        onDecrement: () => ref.read(orderBuilderProvider.notifier).updateItemQuantity(index, item.quantity - 1),
                        onRemove: () => ref.read(orderBuilderProvider.notifier).removeItem(index),
                        onEditNotes: () => _showItemNotesDialog(item, index),
                        onEditModifiers: () => _showItemModifiersDialog(item, index),
                      )
                    },
                  ),
          ),

          // Order Totals & Actions
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(top: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2))),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Totals
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTotalRow('Subtotal', order.subtotal),
                          _buildTotalRow('Tax', order.taxAmount),
                          if (order.discountAmount > 0)
                            _buildTotalRow('Discount', -order.discountAmount, isDiscount: true),
                          Divider(height: 16.h),
                          _buildTotalRow('TOTAL', order.totalAmount, isTotal: true),
                        ],
                      ),
                    ),
                    SizedBox(width: 24.w),
                    // Action Buttons
                    Column(
                      children: [
                        SizedBox(
                          width: 180.w,
                          child: TouchButton(
                            onPressed: order.items.isNotEmpty ? _submitOrder : null,
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            minHeight: 56.h,
                            child: Text(
                              order.id > 0 ? 'UPDATE ORDER' : 'SUBMIT ORDER',
                              style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        SizedBox(
                          width: 180.w,
                          child: TouchButton(
                            onPressed: () => _showClearOrderDialog(),
                            backgroundColor: theme.colorScheme.errorContainer,
                            foregroundColor: theme.colorScheme.onErrorContainer,
                            minHeight: 48.h,
                            child: Text('CLEAR ORDER'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    )
  }

  Widget _buildTotalRow(String label, double amount, {bool isTotal = false, bool isDiscount = false}) {
    final theme = Theme.of(context)
    final color = isTotal
        ? theme.colorScheme.primary
        : isDiscount
            ? Colors.red
            : theme.colorScheme.onSurface

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: isTotal ? 16.sp : 14.sp,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
          Text(
            '${isDiscount ? '-' : ''}\$${amount.abs().toStringAsFixed(2)}',
            style: GoogleFonts.robotoMono(
              fontSize: isTotal ? 18.sp : 14.sp,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    )
  }

  void _showItemDetail(MenuItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ItemDetailSheet(
        item: item,
        onAdd: (quantity, notes, modifiers) {
          ref.read(orderBuilderProvider.notifier).addItem(
            item,
            quantity: quantity,
            kitchenNotes: notes,
            modifiers: modifiers,
          )
        },
      ),
    )
  }

  void _showItemNotesDialog(OrderItem item, int index) {
    showModalBottomSheet(
      context: context,
      builder: (context) => NotesBottomSheet(
        initialNotes: item.kitchenNotes ?? '',
        onSave: (notes) {
          // Would need to update the item with new notes
          // For now, just close
        },
      ),
    )
  }

  void _showItemModifiersDialog(OrderItem item, int index) {
    // Would show modifiers for this specific item
  }

  void _showDiscountDialog(Order order) {
    final controller = TextEditingController()
    final theme = Theme.of(context)

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Apply Discount', style: GoogleFonts.inter()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Discount Amount',
                prefixText: '\$',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
              style: GoogleFonts.inter(fontSize: 18.sp),
            ),
            SizedBox(height: 16.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [5, 10, 15, 20, 25].map((pct) => TouchButton(
                onPressed: () {
                  final discount = order.subtotal * (pct / 100)
                  controller.text = discount.toStringAsFixed(2)
                },
                child: Text('$pct%'),
              )).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          TouchButton(
            onPressed: () {
              final amount = double.tryParse(controller.text) ?? 0
              ref.read(orderBuilderProvider.notifier).applyDiscount(amount)
              Navigator.pop(context)
            },
            child: Text('Apply'),
          ),
        ],
      ),
    )
  }

  void _showNotesDialog(Order order) {
    final controller = TextEditingController(text: order.notes ?? '')

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order Notes', style: GoogleFonts.inter()),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'General notes for this order...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
          ),
          style: GoogleFonts.inter(fontSize: 16.sp),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          TouchButton(
            onPressed: () {
              ref.read(orderBuilderProvider.notifier).setNotes(controller.text)
              Navigator.pop(context)
            },
            child: Text('Save'),
          ),
        ],
      ),
    )
  }

  void _submitOrder() async {
    final order = ref.read(orderBuilderProvider)
    if (order == null || order.items.isEmpty) return

    final dbService = ref.read(databaseServiceProvider)

    try {
      if (order.id > 0) {
        // Update existing order
        await dbService.updateOrderTotals(
          order.id,
          subtotal: order.subtotal,
          tax: order.taxAmount,
          discount: order.discountAmount,
          total: order.totalAmount,
        )
        // Would also update items
      } else {
        // Create new order
        final orderId = await dbService.createOrder(order)
        for (final item in order.items) {
          await dbService.addOrderItem(orderId, item)
        }
      }

      if (!mounted) return

      // Update table status
      if (order.type == OrderType.dineIn && order.tableId != null) {
        await dbService.updateTableStatus(order.tableId!, TableStatus.occupied, orderId: order.id > 0 ? order.id : 0)
      }

      ref.read(orderBuilderProvider.notifier).clear()
      ref.read(currentTableProvider.notifier).state = null
      ref.read(takeoutNameProvider.notifier).state = ''

      Navigator.pop(context) // Return to POS Home

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order submitted successfully!', style: GoogleFonts.inter()),
          backgroundColor: Colors.green,
        ),
      )
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit order: $e', style: GoogleFonts.inter()),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      )
    }
  }

  void _showClearOrderDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear Order', style: GoogleFonts.inter()),
        content: Text('Are you sure you want to clear all items from this order?', style: GoogleFonts.inter()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          TouchButton(
            onPressed: () {
              ref.read(orderBuilderProvider.notifier).clear()
              Navigator.pop(context)
            },
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
            child: Text('Clear'),
          ),
        ],
      ),
    )
  }
}

class _ItemDetailSheet extends ConsumerStatefulWidget {
  final MenuItem item
  final Function(int, String?, List<OrderItemModifier>) onAdd

  const _ItemDetailSheet({
    required this.item,
    required this.onAdd,
  })

  @override
  ConsumerState<_ItemDetailSheet> createState() => _ItemDetailSheetState()
}

class _ItemDetailSheetState extends ConsumerState<_ItemDetailSheet> {
  int _quantity = 1
  String _notes = ''
  List<OrderItemModifier> _selectedModifiers = []

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context)
    final dbService = ref.read(databaseServiceProvider)

    return FutureBuilder<List<Modifier>>(
      future: dbService.getModifiersForItem(widget.item.id),
      builder: (context, snapshot) {
        final modifiers = snapshot.data ?? []

        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          builder: (context, scrollController) {
            return Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
              ),
              child: Column(
                children: [
                  // Handle
                  Container(
                    width: 40.w,
                    height: 4.h,
                    margin: EdgeInsets.only(bottom: 16.h),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurface.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),

                  // Item Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.item.name,
                              style: GoogleFonts.inter(fontSize: 20.sp, fontWeight: FontWeight.w700),
                            ),
                            if (widget.item.description != null) ...[
                              SizedBox(height: 4.h),
                              Text(
                                widget.item.description!,
                                style: GoogleFonts.inter(fontSize: 13.sp, color: theme.colorScheme.onSurface.withOpacity(0.7)),
                              ),
                            ],
                            SizedBox(height: 8.h),
                            Text(
                              '\$${widget.item.price.toStringAsFixed(2)}',
                              style: GoogleFonts.inter(fontSize: 24.sp, fontWeight: FontWeight.w700, color: theme.colorScheme.primary),
                            ),
                          ],
                        ),
                      ),
                      // Quantity Control
                      Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.remove, size: 20.w),
                              onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                              padding: EdgeInsets.all(12.w),
                            ),
                            Text(
                              '$_quantity',
                              style: GoogleFonts.inter(fontSize: 20.sp, fontWeight: FontWeight.w700, color: theme.colorScheme.onPrimaryContainer),
                            ),
                            IconButton(
                              icon: Icon(Icons.add, size: 20.w),
                              onPressed: () => setState(() => _quantity++),
                              padding: EdgeInsets.all(12.w),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16.h),

                  // Modifiers
                  if (modifiers.isNotEmpty) ...[
                    Text('Customizations', style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w700)),
                    SizedBox(height: 12.h),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: modifiers.length,
                        itemBuilder: (context, index) {
                          final mod = modifiers[index]
                          return _buildModifierSection(mod)
                        },
                      ),
                    ),
                  ] else ...[
                    Expanded(child: SizedBox()),
                  ],

                  // Notes
                  TextField(
                    controller: TextEditingController(text: _notes),
                    onChanged: (value) => _notes = value,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Kitchen Notes / Special Instructions',
                      hintText: 'e.g., No onions, well done, allergy alert...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                    style: GoogleFonts.inter(fontSize: 14.sp),
                  ),

                  SizedBox(height: 16.h),

                  // Add Button
                  SizedBox(
                    width: double.infinity,
                    child: TouchButton(
                      onPressed: () {
                        widget.onAdd(_quantity, _notes.isEmpty ? null : _notes, _selectedModifiers)
                        Navigator.pop(context)
                      },
                      minHeight: 56.h,
                      child: Text('ADD TO ORDER', style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w700)),
                    ),
                  ),

                  SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
                ],
              ),
            )
          },
        )
      },
    )
  }

  Widget _buildModifierSection(Modifier modifier) {
    final theme = Theme.of(context)
    final selectedOption = _selectedModifiers
        .where((m) => modifier.options.any((o) => o.id == m.modifierOptionId))
        .firstOrNull
    final selectedOptionData = selectedOption?.option ?? modifier.options.firstWhere((o) => o.isDefault, orElse: () => modifier.options.first)

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Row(
            children: [
              Text(modifier.name, style: GoogleFonts.inter(fontSize: 14.sp, fontWeight: FontWeight.w600)),
              if (modifier.isRequired)
                Container(
                  margin: EdgeInsets.only(left: 8.w),
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text('REQUIRED', style: GoogleFonts.inter(fontSize: 9.sp, fontWeight: FontWeight.w700, color: theme.colorScheme.onErrorContainer)),
                ),
            ],
          ),
        ),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: modifier.options.map((option) {
            final isSelected = selectedOptionData.id == option.id
            return TouchButton(
              onPressed: () {
                setState(() {
                  _selectedModifiers.removeWhere((m) => modifier.options.any((o) => o.id == m.modifierOptionId))
                  _selectedModifiers.add(OrderItemModifier(
                    id: 0,
                    orderItemId: 0,
                    modifierOptionId: option.id,
                    priceAdjustment: option.priceAdjustment,
                    option: option,
                  ))
                })
              },
              backgroundColor: isSelected ? theme.colorScheme.primary : theme.colorScheme.surfaceContainerHighest,
              foregroundColor: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
              border: Border.all(color: isSelected ? theme.colorScheme.primary : theme.colorScheme.outline),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(option.name, style: GoogleFonts.inter(fontSize: 13.sp, fontWeight: FontWeight.w500)),
                  if (option.priceAdjustment != 0) ...[
                    SizedBox(width: 6.w),
                    Text(
                      option.priceAdjustment > 0 ? '+\$${option.priceAdjustment.toStringAsFixed(2)}' : '\$${option.priceAdjustment.toStringAsFixed(2)}',
                      style: GoogleFonts.inter(fontSize: 12.sp, fontWeight: FontWeight.w600, color: isSelected ? theme.colorScheme.onPrimary : (option.priceAdjustment > 0 ? Colors.red : Colors.green)),
                    ),
                  ],
                ],
              ),
            )
          }).toList(),
        ),
        Divider(height: 24.h),
      ],
    )
  }
}