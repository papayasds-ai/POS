import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:esc_pos_bluetooth/esc_pos_bluetooth.dart';
import 'package:esc_pos_usb/esc_pos_usb.dart';
import 'package:esc_pos_network/esc_pos_network.dart';
import '../models/models.dart';
import '../models/database.dart';
import '../services/database_service.dart';

class PrintingService {
  static Future<void> printCustomerReceipt(Order order, {DatabaseService? dbService}) async {
    final settings = dbService != null ? await dbService.getAllSettings() : <String, String>{};
    final restaurantName = settings['restaurant_name'] ?? 'Restaurant';
    final restaurantAddress = settings['restaurant_address'] ?? '';
    final restaurantPhone = settings['restaurant_phone'] ?? '';
    final wifiSsid = settings['wifi_ssid'] ?? '';
    final wifiPassword = settings['wifi_password'] ?? '';
    final receiptFooter = settings['receipt_footer'] ?? '';
    final currencySymbol = settings['currency_symbol'] ?? '\$';
    final paperWidth = int.tryParse(settings['paper_width'] ?? '80') ?? 80;

    final pdf = pw.Document();
    final pageWidth = paperWidth == 58 ? 200.0 : 280.0;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(pageWidth * PdfPageFormat.mm, 1000 * PdfPageFormat.mm, marginAll: 0),
        build: (context) => pw.Container(
          padding: pw.EdgeInsets.all(8),
          width: pageWidth,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Text(
                  restaurantName,
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                ),
              ),
              if (restaurantAddress.isNotEmpty)
                pw.Center(
                  child: pw.Text(
                    restaurantAddress,
                    style: pw.TextStyle(fontSize: 9),
                  ),
                ),
              if (restaurantPhone.isNotEmpty)
                pw.Center(
                  child: pw.Text(
                    restaurantPhone,
                    style: pw.TextStyle(fontSize: 9),
                  ),
                ),
              pw.SizedBox(height: 8),
              pw.Divider(),

              // Order Info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    order.type == OrderType.dineIn ? 'TABLE ${order.tableNumber}' : 'TAKEOUT',
                    style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    order.orderNumber,
                    style: pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
              if (order.type == OrderType.takeout && order.takeoutName != null)
                pw.Text('Customer: ${order.takeoutName}', style: pw.TextStyle(fontSize: 10)),
              pw.Text('Waiter: ${order.waiterName ?? 'Unknown'}', style: pw.TextStyle(fontSize: 10)),
              pw.Text('Date: ${_formatDateTime(order.createdAt)}', style: pw.TextStyle(fontSize: 10)),
              pw.Divider(),

              // Items
              pw.Text('ITEMS', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              ...order.items.map((item) => pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          '${item.quantity}x ${item.displayName}',
                          style: pw.TextStyle(fontSize: 10),
                        ),
                      ),
                      pw.Text(
                        '${currencySymbol}${item.totalPrice.toStringAsFixed(2)}',
                        style: pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                  if (item.modifiers.isNotEmpty)
                    pw.Padding(
                      padding: pw.EdgeInsets.only(left: 10),
                      child: pw.Text(
                        item.modifiersDisplay,
                        style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                      ),
                    ),
                  if (item.kitchenNotes != null && item.kitchenNotes!.isNotEmpty)
                    pw.Padding(
                      padding: pw.EdgeInsets.only(left: 10),
                      child: pw.Text(
                        'Note: ${item.kitchenNotes}',
                        style: pw.TextStyle(fontSize: 9, color: PdfColors.red),
                      ),
                    ),
                  pw.SizedBox(height: 3),
                ],
              )),

              pw.Divider(),

              // Totals
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Subtotal', style: pw.TextStyle(fontSize: 10)),
                  pw.Text('${currencySymbol}${order.subtotal.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10)),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Tax', style: pw.TextStyle(fontSize: 10)),
                  pw.Text('${currencySymbol}${order.taxAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10)),
                ],
              ),
              if (order.discountAmount > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Discount', style: pw.TextStyle(fontSize: 10, color: PdfColors.red)),
                    pw.Text('-${currencySymbol}${order.discountAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10, color: PdfColors.red)),
                  ],
                ),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TOTAL', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.Text('${currencySymbol}${order.totalAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                ],
              ),

              pw.SizedBox(height: 12),

              // Payment info
              if (order.paidAmount > 0) ...[
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Paid', style: pw.TextStyle(fontSize: 10)),
                    pw.Text('${currencySymbol}${order.paidAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10)),
                  ],
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Balance', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Text('${currencySymbol}${order.balanceDue.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.SizedBox(height: 12),
              ],

              // WiFi
              if (wifiSsid.isNotEmpty) ...[
                pw.Divider(),
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text('FREE Wi-Fi', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      pw.Text('Network: $wifiSsid', style: pw.TextStyle(fontSize: 9)),
                      pw.Text('Password: $wifiPassword', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                ),
              ],

              // Footer
              if (receiptFooter.isNotEmpty) ...[
                pw.SizedBox(height: 8),
                pw.Center(
                  child: pw.Text(
                    receiptFooter,
                    style: pw.TextStyle(fontSize: 9),
                    textAlign: pw.TextAlign.center,
                  ),
                ),
              ],

              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text(
                  'Thank you for dining with us!',
                  style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (_) => pdf.save());
  }

  static Future<void> printKitchenTicket(Order order, {DatabaseService? dbService}) async {
    final settings = dbService != null ? await dbService.getAllSettings() : <String, String>{};
    final restaurantName = settings['restaurant_name'] ?? 'Restaurant';
    final currencySymbol = settings['currency_symbol'] ?? '\$';
    final paperWidth = int.tryParse(settings['paper_width'] ?? '80') ?? 80;

    final pdf = pw.Document();
    final pageWidth = paperWidth == 58 ? 200.0 : 280.0;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(pageWidth * PdfPageFormat.mm, 1000 * PdfPageFormat.mm, marginAll: 0),
        build: (context) => pw.Container(
          padding: pw.EdgeInsets.all(8),
          width: pageWidth,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Text(
                  restaurantName,
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  'KITCHEN TICKET',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Divider(),

              // Order Info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    order.type == OrderType.dineIn ? 'TABLE ${order.tableNumber}' : 'TAKEOUT',
                    style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    order.orderNumber,
                    style: pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
              if (order.type == OrderType.takeout && order.takeoutName != null)
                pw.Text('Pickup: ${order.takeoutName}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
              pw.Text('Waiter: ${order.waiterName ?? 'Unknown'}', style: pw.TextStyle(fontSize: 10)),
              pw.Text('Time: ${_formatTime(order.createdAt)}', style: pw.TextStyle(fontSize: 10)),
              if (order.notes != null && order.notes!.isNotEmpty)
                pw.Text('Notes: ${order.notes}', style: pw.TextStyle(fontSize: 10)),
              pw.Divider(),

              // Items grouped by station
              ..._groupItemsByStation(order.items).entries.map((entry) {
                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      entry.key.toUpperCase(),
                      style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.SizedBox(height: 3),
                    ...entry.value.map((item) => pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Expanded(
                              child: pw.Text(
                                '${item.quantity}x ${item.displayName}',
                                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        if (item.modifiers.isNotEmpty)
                          pw.Padding(
                            padding: pw.EdgeInsets.only(left: 10),
                            child: pw.Text(
                              item.modifiersDisplay,
                              style: pw.TextStyle(fontSize: 9),
                            ),
                          ),
                        if (item.kitchenNotes != null && item.kitchenNotes!.isNotEmpty)
                          pw.Padding(
                            padding: pw.EdgeInsets.only(left: 10),
                            child: pw.Text(
                              '>>> ${item.kitchenNotes} <<<',
                              style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.red),
                            ),
                          ),
                        pw.SizedBox(height: 3),
                      ],
                    )),
                    pw.SizedBox(height: 6),
                  ],
                );
              }),

              pw.Divider(),
              pw.Center(
                child: pw.Text(
                  '--- END OF TICKET ---',
                  style: pw.TextStyle(fontSize: 10),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (_) => pdf.save());
  }

  static Map<String, List<OrderItem>> _groupItemsByStation(List<OrderItem> items) {
    final grouped = <String, List<OrderItem>>{};
    for (final item in items) {
      if (item.status == 'served') continue;
      final station = item.menuItem?.kitchenStation ?? 'general';
      grouped.putIfAbsent(station, () => []).add(item);
    }
    return grouped;
  }

  static Future<void> printToThermalPrinter(Order order, {bool isKitchen = false, DatabaseService? dbService}) async {
    final settings = dbService != null ? await dbService.getAllSettings() : <String, String>{};
    final printerType = settings['printer_type'] ?? 'network';
    final printerIp = settings['printer_ip'] ?? '192.168.1.100';
    final printerPort = int.tryParse(settings['printer_port'] ?? '9100') ?? 9100;
    final paperWidth = int.tryParse(settings['paper_width'] ?? '80') ?? 80;

    try {
      if (printerType == 'network') {
        await _printNetwork(order, printerIp, printerPort, paperWidth, isKitchen: isKitchen);
      } else if (printerType == 'bluetooth') {
        await _printBluetooth(order, paperWidth, isKitchen: isKitchen);
      } else if (printerType == 'usb') {
        await _printUsb(order, paperWidth, isKitchen: isKitchen);
      }
    } catch (e) {
      throw Exception('Print failed: $e');
    }
  }

  static Future<void> _printNetwork(Order order, String ip, int port, int paperWidth, {bool isKitchen = false}) async {
    final printer = NetworkPrinter(paperWidth: paperWidth, ip: ip, port: port);
    await _sendToPrinter(printer, order, isKitchen: isKitchen);
    await printer.disconnect();
  }

  static Future<void> _printBluetooth(Order order, int paperWidth, {bool isKitchen = false}) async {
    // Bluetooth printing implementation
    // Would require device discovery and pairing
  }

  static Future<void> _printUsb(Order order, int paperWidth, {bool isKitchen = false}) async {
    // USB printing implementation
  }

  static Future<void> _sendToPrinter(dynamic printer, Order order, {bool isKitchen = false}) async {
    // ESC/POS commands would go here
    // This is a placeholder for actual thermal printer commands
  }

  static String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  static String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}