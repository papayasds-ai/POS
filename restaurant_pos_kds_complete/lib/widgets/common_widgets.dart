import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';

// Custom button for touch interfaces
class TouchButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;
  final double? elevation;
  final BorderSide? border;
  final double minWidth;
  final double minHeight;

  const TouchButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.padding,
    this.borderRadius,
    this.elevation,
    this.border,
    this.minWidth = 48,
    this.minHeight = 48,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(borderRadius ?? 12.r),
        child: Container(
          constraints: BoxConstraints(
            minWidth: minWidth.w,
            minHeight: minHeight.h,
          ),
          padding: padding ?? EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: backgroundColor ?? theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(borderRadius ?? 12.r),
            border: border ?? Border.all(color: theme.colorScheme.primary, width: 1),
            boxShadow: onPressed != null
                ? [
                    BoxShadow(
                      color: theme.colorScheme.primary.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: DefaultTextStyle(
            style: GoogleFonts.inter(
              color: foregroundColor ?? theme.colorScheme.onPrimary,
              fontWeight: FontWeight.w600,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// Large touch button for POS
class LargeTouchButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final IconData? icon;
  final String? label;
  final double? fontSize;

  const LargeTouchButton({
    super.key,
    required this.onPressed,
    this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.icon,
    this.label,
    this.fontSize,
  }) : assert(child != null || (icon != null || label != null));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = backgroundColor ?? theme.colorScheme.primaryContainer;
    final fgColor = foregroundColor ?? theme.colorScheme.onPrimaryContainer;

    Widget content;
    if (child != null) {
      content = child!;
    } else if (icon != null && label != null) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32.w, color: fgColor),
          SizedBox(height: 8.h),
          Text(
            label!,
            style: GoogleFonts.inter(
              fontSize: fontSize ?? 14.sp,
              fontWeight: FontWeight.w600,
              color: fgColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    } else if (icon != null) {
      content = Icon(icon, size: 36.w, color: fgColor);
    } else {
      content = Text(
        label!,
        style: GoogleFonts.inter(
          fontSize: fontSize ?? 16.sp,
          fontWeight: FontWeight.w600,
          color: fgColor,
        ),
        textAlign: TextAlign.center,
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: theme.colorScheme.outline.withOpacity(0.3)),
            boxShadow: onPressed != null
                ? [
                    BoxShadow(
                      color: theme.colorScheme.primary.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: content,
        ),
      ),
    );
  }
}

// Table status card
class TableCard extends StatelessWidget {
  final RestaurantTable table;
  final VoidCallback? onTap;
  final bool isSelected;

  const TableCard({
    super.key,
    required this.table,
    this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color statusColor;
    IconData statusIcon;

    switch (table.status) {
      case TableStatus.available:
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case TableStatus.occupied:
        statusColor = Colors.orange;
        statusIcon = Icons.people;
        break;
      case TableStatus.needsBill:
        statusColor = Colors.red;
        statusIcon = Icons.receipt_long;
        break;
      case TableStatus.reserved:
        statusColor = Colors.blue;
        statusIcon = Icons.schedule;
        break;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primary.withOpacity(0.1)
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : statusColor.withOpacity(0.5),
              width: isSelected ? 3 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    statusIcon,
                    size: 40.w,
                    color: statusColor,
                  ),
                  if (table.currentOrderId != null)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.error,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '⚠',
                          style: TextStyle(fontSize: 10.sp),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                table.displayName,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 4.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  table.status.name.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
              if (table.currentOrderId != null) ...[
                SizedBox(height: 4.h),
                Text(
                  'Order #${table.currentOrderId}',
                  style: GoogleFonts.inter(
                    fontSize: 11.sp,
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Menu item card
class MenuItemCard extends StatelessWidget {
  final MenuItem item;
  final VoidCallback? onTap;
  final bool isPopular;

  const MenuItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.isPopular = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: theme.colorScheme.outline.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isPopular)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star, size: 10.sp, color: Colors.amber[700]),
                          SizedBox(width: 2.w),
                          Text(
                            'POPULAR',
                            style: GoogleFonts.inter(
                              fontSize: 8.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.amber[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              if (item.description != null) ...[
                SizedBox(height: 4.h),
                Text(
                  item.description!,
                  style: GoogleFonts.inter(
                    fontSize: 11.sp,
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              SizedBox(height: 8.h),
              Row(
                children: [
                  Text(
                    '\$${item.price.toStringAsFixed(2)}',
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  if (item.prepTimeMinutes > 0) ...[
                    const Spacer(),
                    Icon(
                      Icons.timer_outlined,
                      size: 14.sp,
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '${item.prepTimeMinutes}min',
                      style: GoogleFonts.inter(
                        fontSize: 11.sp,
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Order item tile for order builder
class OrderItemTile extends StatelessWidget {
  final OrderItem item;
  final int index;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onRemove;
  final VoidCallback? onEditNotes;
  final VoidCallback? onEditModifiers;

  const OrderItemTile({
    super.key,
    required this.item,
    required this.index,
    this.onIncrement,
    this.onDecrement,
    this.onRemove,
    this.onEditNotes,
    this.onEditModifiers,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Quantity controls
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.remove, size: 18.sp),
                      onPressed: onDecrement,
                      padding: EdgeInsets.all(8.w),
                      constraints: BoxConstraints(minWidth: 36.w, minHeight: 36.h),
                    ),
                    Text(
                      '${item.quantity}',
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add, size: 18.sp),
                      onPressed: onIncrement,
                      padding: EdgeInsets.all(8.w),
                      constraints: BoxConstraints(minWidth: 36.w, minHeight: 36.h),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              // Item details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayName,
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    if (item.modifiers.isNotEmpty)
                      Text(
                        item.modifiersDisplay,
                        style: GoogleFonts.inter(
                          fontSize: 11.sp,
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    if (item.kitchenNotes != null && item.kitchenNotes!.isNotEmpty)
                      Container(
                        margin: EdgeInsets.only(top: 4.h),
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(color: Colors.amber.withOpacity(0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.note_alt, size: 12.sp, color: Colors.amber[700]),
                            SizedBox(width: 4.w),
                            Expanded(
                              child: Text(
                                item.kitchenNotes!,
                                style: GoogleFonts.inter(
                                  fontSize: 11.sp,
                                  color: Colors.amber[700],
                                ),
                              ),
                            ),
                            if (onEditNotes != null)
                              IconButton(
                                icon: Icon(Icons.edit, size: 14.sp),
                                onPressed: onEditNotes,
                                padding: EdgeInsets.zero,
                                constraints: BoxConstraints(minWidth: 24.w, minHeight: 24.h),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              // Price and actions
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${item.totalPrice.toStringAsFixed(2)}',
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (onEditModifiers != null)
                        IconButton(
                          icon: Icon(Icons.tune, size: 18.sp),
                          onPressed: onEditModifiers,
                          padding: EdgeInsets.all(4.w),
                          constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
                          tooltip: 'Modifiers',
                        ),
                      IconButton(
                        icon: Icon(Icons.delete_outline, size: 18.sp, color: theme.colorScheme.error),
                        onPressed: onRemove,
                        padding: EdgeInsets.all(4.w),
                        constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
                        tooltip: 'Remove',
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// KDS Order Card
class KdsOrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback? onItemPrepped;
  final VoidCallback? onItemReady;
  final VoidCallback? onBumpOrder;
  final VoidCallback? onRecallOrder;

  const KdsOrderCard({
    super.key,
    required this.order,
    this.onItemPrepped,
    this.onItemReady,
    this.onBumpOrder,
    this.onRecallOrder,
  });

  Color _getElapsedColor(BuildContext context) {
    final elapsed = DateTime.now().difference(order.createdAt).inMinutes;
    final settings = context.read(settingsProvider);
    // Default warning: 15 min, critical: 30 min
    if (elapsed >= 30) return Colors.red;
    if (elapsed >= 15) return Colors.orange;
    return Colors.green;
  }

  String _formatElapsed() {
    final elapsed = DateTime.now().difference(order.createdAt);
    final minutes = elapsed.inMinutes;
    final seconds = elapsed.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final elapsedColor = _getElapsedColor(context);

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.vertical(top: Radius.circular(14.r)),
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
                SizedBox(width: 12.w),
                // Order ID
                Expanded(
                  child: Text(
                    order.orderNumber,
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                // Waiter
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    order.waiterName ?? 'Unknown',
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                // Timer
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: elapsedColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: elapsedColor),
                  ),
                  child: Text(
                    _formatElapsed(),
                    style: GoogleFonts.robotoMono(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: elapsedColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Items
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: order.items.where((i) => i.status != 'served').map((item) {
                return _buildKdsItem(context, item);
              }).toList(),
            ),
          ),
          // Footer Actions
          if (order.status != OrderStatus.ready && order.status != OrderStatus.completed)
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(14.r)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TouchButton(
                      onPressed: onBumpOrder,
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      minHeight: 48.h,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle, size: 20.w),
                          SizedBox(width: 8.w),
                          Text('ORDER READY', style: GoogleFonts.inter(fontSize: 14.sp, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (order.status == OrderStatus.ready)
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(14.r)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TouchButton(
                      onPressed: onRecallOrder,
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      minHeight: 48.h,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.undo, size: 20.w),
                          SizedBox(width: 8.w),
                          Text('UNDO / RECALL', style: GoogleFonts.inter(fontSize: 14.sp, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildKdsItem(BuildContext context, OrderItem item) {
    final theme = Theme.of(context);
    Color statusColor;
    String statusLabel;

    switch (item.status) {
      case 'pending':
        statusColor = Colors.grey;
        statusLabel = 'PENDING';
        break;
      case 'prepping':
        statusColor = Colors.blue;
        statusLabel = 'PREPPING';
        break;
      case 'ready':
        statusColor = Colors.green;
        statusLabel = 'READY';
        break;
      default:
        statusColor = Colors.grey;
        statusLabel = item.status.toUpperCase();
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: statusColor.withOpacity(0.5), width: 1.5),
      ),
      child: Row(
        children: [
          // Quantity
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: statusColor),
            ),
            child: Center(
              child: Text(
                '${item.quantity}',
                style: GoogleFonts.robotoMono(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          // Item details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.displayName,
                        style: GoogleFonts.inter(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        statusLabel,
                        style: GoogleFonts.inter(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                if (item.modifiers.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    item.modifiersDisplay,
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      color: theme.colorScheme.onSurface.withOpacity(0.8),
                    ),
                  ),
                ],
                if (item.kitchenNotes != null && item.kitchenNotes!.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: Colors.amber.withOpacity(0.5)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 16.sp, color: Colors.amber[700]),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            item.kitchenNotes!,
                            style: GoogleFonts.inter(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.amber[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Actions
          Column(
            children: [
              if (item.status == 'pending')
                TouchButton(
                  onPressed: () => onItemPrepped?.call(),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  minWidth: 80.w,
                  minHeight: 36.h,
                  child: Text('PREP', style: GoogleFonts.inter(fontSize: 11.sp, fontWeight: FontWeight.w700)),
                ),
              if (item.status == 'prepping') ...[
                if (item.status == 'prepping')
                  TouchButton(
                    onPressed: () => onItemReady?.call(),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    minWidth: 80.w,
                    minHeight: 36.h,
                    child: Text('READY', style: GoogleFonts.inter(fontSize: 11.sp, fontWeight: FontWeight.w700)),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// Search bar widget
class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;
  final VoidCallback? onClear;

  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hintText = 'Search...',
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.3)),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: GoogleFonts.inter(
            color: theme.colorScheme.onSurface.withOpacity(0.5),
            fontSize: 14.sp,
          ),
          prefixIcon: Icon(Icons.search, color: theme.colorScheme.onSurface.withOpacity(0.5)),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                    onClear?.call();
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        ),
        style: GoogleFonts.inter(fontSize: 14.sp),
      ),
    );
  }
}

// Category chip
class CategoryChip extends StatelessWidget {
  final Category category;
  final bool isSelected;
  final VoidCallback? onTap;

  const CategoryChip({
    super.key,
    required this.category,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = category.colorHex != null ? Color(int.parse(category.colorHex!.replaceFirst('#', '0xFF'))) : theme.colorScheme.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: color, width: isSelected ? 0 : 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (category.iconName != null)
                Icon(
                  _getIcon(category.iconName!),
                  size: 18.w,
                  color: isSelected ? Colors.white : color,
                ),
              if (category.iconName != null) SizedBox(width: 6.w),
              Text(
                category.displayName,
                style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIcon(String name) {
    switch (name) {
      case 'restaurant': return Icons.restaurant;
      case 'restaurant_menu': return Icons.restaurant_menu;
      case 'local_bar': return Icons.local_bar;
      case 'cake': return Icons.cake;
      case 'fastfood': return Icons.fastfood;
      case 'icecream': return Icons.icecream;
      case 'coffee': return Icons.coffee;
      default: return Icons.category;
    }
  }
}

// Modal bottom sheet for modifiers
class ModifierBottomSheet extends ConsumerWidget {
  final MenuItem menuItem;
  final List<Modifier> modifiers;
  final List<OrderItemModifier> selectedModifiers;
  final Function(List<OrderItemModifier>) onConfirm;

  const ModifierBottomSheet({
    super.key,
    required this.menuItem,
    required this.modifiers,
    required this.selectedModifiers,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedOptions = <int, ModifierOption>{};
    for (final mod in selectedModifiers) {
      if (mod.option != null) {
        selectedOptions[mod.modifierOptionId] = mod.option!;
      }
    }

    return StatefulBuilder(
      builder: (context, setState) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
              ),
              child: Column(
                children: [
                  // Handle
                  Container(
                    margin: EdgeInsets.only(top: 12.h),
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurface.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  // Header
                  Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Row(
                      children: [
                        Text(
                          'Customize ${menuItem.name}',
                          style: GoogleFonts.inter(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        TouchButton(
                          onPressed: () => Navigator.pop(context),
                          backgroundColor: theme.colorScheme.errorContainer,
                          foregroundColor: theme.colorScheme.onErrorContainer,
                          minWidth: 80.w,
                          child: Text('Cancel'),
                        ),
                        SizedBox(width: 8.w),
                        TouchButton(
                          onPressed: () {
                            final result = <OrderItemModifier>[];
                            for (final mod in modifiers) {
                              final option = selectedOptions.values.firstWhere(
                                (o) => o.modifierId == mod.id,
                                orElse: () => mod.options.firstWhere((o) => o.isDefault),
                              );
                              result.add(OrderItemModifier(
                                id: 0,
                                orderItemId: 0,
                                modifierOptionId: option.id,
                                priceAdjustment: option.priceAdjustment,
                                option: option,
                              ));
                            }
                            onConfirm(result);
                            Navigator.pop(context);
                          },
                          minWidth: 80.w,
                          child: Text('Done'),
                        ),
                      ],
                    ),
                  ),
                  // Modifiers List
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      itemCount: modifiers.length,
                      itemBuilder: (context, index) {
                        final mod = modifiers[index];
                        final selectedOption = selectedOptions.values.firstWhere(
                          (o) => o.modifierId == mod.id,
                          orElse: () => mod.options.firstWhere((o) => o.isDefault, orElse: () => mod.options.first),
                        );

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.h),
                              child: Row(
                                children: [
                                  Text(
                                    mod.name,
                                    style: GoogleFonts.inter(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (mod.isRequired)
                                    Container(
                                      margin: EdgeInsets.only(left: 8.w),
                                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.errorContainer,
                                        borderRadius: BorderRadius.circular(4.r),
                                      ),
                                      child: Text(
                                        'REQUIRED',
                                        style: GoogleFonts.inter(
                                          fontSize: 9.sp,
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.onErrorContainer,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Wrap(
                              spacing: 8.w,
                              runSpacing: 8.h,
                              children: mod.options.map((option) {
                                final isSelected = selectedOption.id == option.id;
                                return TouchButton(
                                  onPressed: () {
                                    setState(() {
                                      selectedOptions[mod.id] = option;
                                    });
                                  },
                                  backgroundColor: isSelected ? theme.colorScheme.primary : theme.colorScheme.surfaceContainerHighest,
                                  foregroundColor: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
                                  border: Border.all(
                                    color: isSelected ? theme.colorScheme.primary : theme.colorScheme.outline,
                                  ),
                                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        option.name,
                                        style: GoogleFonts.inter(fontSize: 13.sp, fontWeight: FontWeight.w500),
                                      ),
                                      if (option.priceAdjustment != 0) ...[
                                        SizedBox(width: 6.w),
                                        Text(
                                          option.priceAdjustment > 0
                                              ? '+\$${option.priceAdjustment.toStringAsFixed(2)}'
                                              : '\$${option.priceAdjustment.toStringAsFixed(2)}',
                                          style: GoogleFonts.inter(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600,
                                            color: isSelected
                                                ? theme.colorScheme.onPrimary
                                                : option.priceAdjustment > 0
                                                    ? Colors.red
                                                    : Colors.green,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                            if (index < modifiers.length - 1)
                              Divider(height: 24.h),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              );
          },
        );
      },
    );
  }
}

// Notes bottom sheet
class NotesBottomSheet extends ConsumerWidget {
  final String initialNotes;
  final Function(String) onSave;

  const NotesBottomSheet({
    super.key,
    required this.initialNotes,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(text: initialNotes);
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: EdgeInsets.only(bottom: 16.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Row(
            children: [
              Text(
                'Kitchen Notes / Special Instructions',
                style: GoogleFonts.inter(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          TextField(
            controller: controller,
            maxLines: 5,
            minLines: 3,
            decoration: InputDecoration(
              hintText: 'e.g., No onions, well done, allergy: nuts, extra sauce on side...',
              hintStyle: GoogleFonts.inter(
                color: theme.colorScheme.onSurface.withOpacity(0.4),
                fontSize: 14.sp,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerHighest,
            ),
            style: GoogleFonts.inter(fontSize: 16.sp),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: TouchButton(
                  onPressed: () => Navigator.pop(context),
                  backgroundColor: theme.colorScheme.errorContainer,
                  foregroundColor: theme.colorScheme.onErrorContainer,
                  minHeight: 48.h,
                  child: Text('Cancel'),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: TouchButton(
                  onPressed: () {
                    onSave(controller.text.trim());
                    Navigator.pop(context);
                  },
                  minHeight: 48.h,
                  child: Text('Save'),
                ),
              ),
            ],
          ),
          SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
        ],
      ),
    );
  }
}