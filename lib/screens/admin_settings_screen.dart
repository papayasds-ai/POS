import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../widgets/common_widgets.dart';
import '../services/database_service.dart';

class AdminSettingsScreen extends ConsumerStatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  ConsumerState<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends ConsumerState<AdminSettingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    if (user?.role != UserRole.admin && user?.role != UserRole.manager) {
      return Scaffold(
        appBar: AppBar(title: Text('Access Denied')),
        body: Center(child: Text('Admin access required')),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 280.w,
            color: theme.colorScheme.surfaceContainerHighest,
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2))),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.admin_panel_settings, size: 32.w, color: theme.colorScheme.primary),
                      SizedBox(width: 12.w),
                      Text(
                        'Admin Settings',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    children: [
                      _buildSidebarItem(0, 'General', Icons.settings),
                      _buildSidebarItem(1, 'Menu Manager', Icons.restaurant_menu),
                      _buildSidebarItem(2, 'Tables', Icons.table_bar),
                      _buildSidebarItem(3, 'Printer', Icons.print),
                      _buildSidebarItem(4, 'Reports', Icons.analytics),
                      const Divider(),
                      _buildSidebarItem(-1, 'Back to POS', Icons.arrow_back, isBack: true),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Main Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildGeneralTab(),
                _buildMenuTab(),
                _buildTablesTab(),
                _buildPrinterTab(),
                _buildReportsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(int index, String label, IconData icon, {bool isBack = false}) {
    final theme = Theme.of(context);
    final isSelected = _tabController.index == index;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (isBack) {
              Navigator.pop(context);
            } else {
              _tabController.animateTo(index);
            }
          },
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: isSelected && !isBack
                  ? theme.colorScheme.primaryContainer
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 22.w,
                  color: isSelected && !isBack
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurface.withOpacity(0.7),
                ),
                SizedBox(width: 12.w),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: isSelected && !isBack
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralTab() {
    final settingsAsync = ref.watch(settingsProvider);
    final dbService = ref.watch(databaseServiceProvider);

    return settingsAsync.when(
      data: (settings) {
        final controllers = <String, TextEditingController>{};

        return SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('General Settings', style: GoogleFonts.playfairDisplay(fontSize: 24.sp, fontWeight: FontWeight.w700)),
              SizedBox(height: 8.h),
              Text('Configure restaurant details and basic settings', style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
              SizedBox(height: 24.h),

              _buildSectionTitle('Restaurant Information'),
              _buildTextField('Restaurant Name', 'restaurant_name', settings, controllers),
              _buildTextField('Address', 'restaurant_address', settings, controllers, maxLines: 2),
              _buildTextField('Phone', 'restaurant_phone', settings, controllers),
              _buildTextField('Currency Symbol', 'currency_symbol', settings, controllers),

              SizedBox(height: 24.h),
              _buildSectionTitle('Wi-Fi Settings (Printed on Receipts)'),
              _buildTextField('Network Name (SSID)', 'wifi_ssid', settings, controllers),
              _buildTextField('Password', 'wifi_password', settings, controllers),

              SizedBox(height: 24.h),
              _buildSectionTitle('Tax & Receipt'),
              _buildNumberField('Tax Rate (%)', 'tax_rate', settings, controllers, isPercent: true),
              _buildTextField('Receipt Footer', 'receipt_footer', settings, controllers, maxLines: 3),

              SizedBox(height: 24.h),
              _buildSectionTitle('Order Timing'),
              _buildNumberField('Warning Timeout (minutes)', 'warning_timeout_minutes', settings, controllers),
              _buildNumberField('Critical Timeout (minutes)', 'order_timeout_minutes', settings, controllers),

              SizedBox(height: 32.h),
              SizedBox(
                width: double.infinity,
                child: TouchButton(
                  onPressed: () => _saveGeneralSettings(controllers),
                  minHeight: 56.h,
                  child: Text('SAVE GENERAL SETTINGS', style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildMenuTab() {
    return _MenuManagerTab();
  }

  Widget _buildTablesTab() {
    return _TablesManagerTab();
  }

  Widget _buildPrinterTab() {
    return _PrinterSettingsTab();
  }

  Widget _buildReportsTab() {
    return _ReportsTab();
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(top: 16.h, bottom: 12.h),
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 16.sp,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String key, Map<String, String> settings, Map<String, TextEditingController> controllers, {int maxLines = 1}) {
    final controller = controllers.putIfAbsent(key, () => TextEditingController(text: settings[key] ?? ''));
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.inter(),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerHighest,
        ),
        style: GoogleFonts.inter(fontSize: 14.sp),
      ),
    );
  }

  Widget _buildNumberField(String label, String key, Map<String, String> settings, Map<String, TextEditingController> controllers, {bool isPercent = false}) {
    final controller = controllers.putIfAbsent(key, () => TextEditingController(text: settings[key] ?? ''));
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.inter(),
          suffixText: isPercent ? '%' : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerHighest,
        ),
        style: GoogleFonts.inter(fontSize: 14.sp),
      ),
    );
  }

  Future<void> _saveGeneralSettings(Map<String, TextEditingController> controllers) async {
    final dbService = ref.read(databaseServiceProvider);

    for (final entry in controllers.entries) {
      await dbService.setSetting(entry.key, entry.value.text);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Settings saved successfully!', style: GoogleFonts.inter()), backgroundColor: Colors.green),
    );
  }
}

class _MenuManagerTab extends ConsumerStatefulWidget {
  @override
  ConsumerState<_MenuManagerTab> createState() => _MenuManagerTabState();
}

class _MenuManagerTabState extends ConsumerState<_MenuManagerTab> {
  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final menuItemsAsync = ref.watch(menuItemsProvider);

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            height: 60.h,
            margin: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: TabBar(
              indicator: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(10.r),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
              tabs: const [
                Tab(text: 'Categories'),
                Tab(text: 'Menu Items'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildCategoriesTab(categoriesAsync),
                _buildMenuItemsTab(menuItemsAsync, categoriesAsync),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesTab(AsyncValue<List<Category>> categoriesAsync) {
    return categoriesAsync.when(
      data: (categories) => ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          return _CategoryTile(category: cat);
        },
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildMenuItemsTab(AsyncValue<List<MenuItem>> menuItemsAsync, AsyncValue<List<Category>> categoriesAsync) {
    return menuItemsAsync.when(
      data: (items) => categoriesAsync.when(
        data: (categories) {
          final categoryMap = {for (var c in categories) c.id: c.displayName};

          return ListView.builder(
            padding: EdgeInsets.all(16.w),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return _MenuItemTile(
                item: item,
                categoryName: categoryMap[item.categoryId] ?? 'Unknown',
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  final Category category;

  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = category.colorHex != null ? Color(int.parse(category.colorHex!.replaceFirst('#', '0xFF'))) : theme.colorScheme.primary;

    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(_getIcon(category.iconName), color: Colors.white),
        ),
        title: Text(category.displayName, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        subtitle: Text(category.name, style: GoogleFonts.inter(fontSize: 12.sp, color: theme.colorScheme.onSurface.withOpacity(0.6))),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: category.isActive,
              onChanged: (val) => _toggleCategoryActive(val),
            ),
            IconButton(
              icon: Icon(Icons.edit, color: theme.colorScheme.primary),
              onPressed: () => _editCategory(),
            ),
            IconButton(
              icon: Icon(Icons.delete, color: theme.colorScheme.error),
              onPressed: () => _deleteCategory(),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon(String? name) {
    switch (name) {
      case 'restaurant': return Icons.restaurant;
      case 'restaurant_menu': return Icons.restaurant_menu;
      case 'local_bar': return Icons.local_bar;
      case 'cake': return Icons.cake;
      default: return Icons.category;
    }
  }

  void _toggleCategoryActive(bool val) {}
  void _editCategory() => _showCategoryDialog();
  void _deleteCategory() => _confirmDelete();

  void _showCategoryDialog() {
    showDialog(
      context: context,
      builder: (context) => _CategoryDialog(category: category),
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Category'),
        content: Text('Delete "${category.displayName}" and all its menu items?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          TextButton(onPressed: () { /* delete */ Navigator.pop(context); }, child: Text('Delete')),
        ],
      ),
    );
  }
}

class _MenuItemTile extends ConsumerWidget {
  final MenuItem item;
  final String categoryName;

  const _MenuItemTile({required this.item, required this.categoryName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      child: ListTile(
        leading: Container(
          width: 50.w,
          height: 50.w,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: item.isPopular ? Icon(Icons.star, color: Colors.amber) : null,
        ),
        title: Text(item.name, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('\$${item.price.toStringAsFixed(2)} • $categoryName', style: GoogleFonts.inter(fontSize: 12.sp)),
            if (item.prepTimeMinutes > 0)
              Text('Prep: ${item.prepTimeMinutes}min • Station: ${item.kitchenStation ?? 'N/A'}', style: GoogleFonts.inter(fontSize: 11.sp, color: theme.colorScheme.onSurface.withOpacity(0.6))),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: item.isAvailable,
              onChanged: (val) => _toggleAvailable(val),
            ),
            IconButton(
              icon: Icon(Icons.edit, color: theme.colorScheme.primary),
              onPressed: () => _editItem(),
            ),
            IconButton(
              icon: Icon(Icons.delete, color: theme.colorScheme.error),
              onPressed: () => _deleteItem(),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleAvailable(bool val) {}
  void _editItem() => showDialog(context: context, builder: (context) => _MenuItemDialog(item: item));
  void _deleteItem() => showDialog(context: context, builder: (context) => AlertDialog(
    title: Text('Delete Item'),
    content: Text('Delete "${item.name}"?'),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
      TextButton(onPressed: () { /* delete */ Navigator.pop(context); }, child: Text('Delete')),
    ],
  ));
}

class _CategoryDialog extends ConsumerStatefulWidget {
  final Category? category;

  const _CategoryDialog({this.category});

  @override
  ConsumerState<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends ConsumerState<_CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _displayController = TextEditingController();
  String _selectedIcon = 'restaurant';
  String _selectedColor = '#FF6B35';

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _nameController.text = widget.category!.name;
      _displayController.text = widget.category!.displayName;
      _selectedIcon = widget.category!.iconName ?? 'restaurant';
      _selectedColor = widget.category!.colorHex ?? '#FF6B35';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(widget.category == null ? 'Add Category' : 'Edit Category', style: GoogleFonts.inter()),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Internal Name (lowercase)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              SizedBox(height: 16.h),
              TextFormField(
                controller: _displayController,
                decoration: InputDecoration(labelText: 'Display Name', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              SizedBox(height: 16.h),
              DropdownButtonFormField<String>(
                value: _selectedIcon,
                decoration: InputDecoration(labelText: 'Icon', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                items: ['restaurant', 'restaurant_menu', 'local_bar', 'cake', 'fastfood', 'icecream', 'coffee']
                    .map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                onChanged: (v) => setState(() => _selectedIcon = v!),
              ),
              SizedBox(height: 16.h),
              TextFormField(
                initialValue: _selectedColor,
                decoration: InputDecoration(labelText: 'Color (Hex)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                onChanged: (v) => _selectedColor = v,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
        TouchButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              _saveCategory();
              Navigator.pop(context);
            }
          },
          child: Text('Save'),
        ),
      ],
    );
  }

  void _saveCategory() async {
    final dbService = ref.read(databaseServiceProvider);
    final cat = Category(
      id: widget.category?.id ?? 0,
      name: _nameController.text,
      displayName: _displayController.text,
      sortOrder: widget.category?.sortOrder ?? 0,
      isActive: widget.category?.isActive ?? true,
      iconName: _selectedIcon,
      colorHex: _selectedColor,
    );

    if (widget.category == null) {
      await dbService.createCategory(cat);
    } else {
      await dbService.updateCategory(cat);
    }
    ref.invalidate(categoriesProvider);
  }
}

class _MenuItemDialog extends ConsumerStatefulWidget {
  final MenuItem? item;

  const _MenuItemDialog({this.item});

  @override
  ConsumerState<_MenuItemDialog> createState() => _MenuItemDialogState();
}

class _MenuItemDialogState extends ConsumerState<_MenuItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _prepTimeController = TextEditingController();
  final _stationController = TextEditingController();
  int _selectedCategoryId = 0;
  bool _isAvailable = true;
  bool _isPopular = false;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _nameController.text = widget.item!.name;
      _descController.text = widget.item!.description ?? '';
      _priceController.text = widget.item!.price.toString();
      _prepTimeController.text = widget.item!.prepTimeMinutes.toString();
      _stationController.text = widget.item!.kitchenStation ?? '';
      _selectedCategoryId = widget.item!.categoryId;
      _isAvailable = widget.item!.isAvailable;
      _isPopular = widget.item!.isPopular;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoriesAsync = ref.watch(categoriesProvider);

    return AlertDialog(
      title: Text(widget.item == null ? 'Add Menu Item' : 'Edit Menu Item', style: GoogleFonts.inter()),
      content: categoriesAsync.when(
        data: (categories) {
          if (_selectedCategoryId == 0 && categories.isNotEmpty) {
            _selectedCategoryId = categories.first.id;
          }
          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: _selectedCategoryId,
                    decoration: InputDecoration(labelText: 'Category', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                    items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.displayName))).toList(),
                    onChanged: (v) => setState(() => _selectedCategoryId = v!),
                  ),
                  SizedBox(height: 16.h),
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(labelText: 'Name', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  SizedBox(height: 16.h),
                  TextFormField(
                    controller: _descController,
                    decoration: InputDecoration(labelText: 'Description', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                    maxLines: 2,
                  ),
                  SizedBox(height: 16.h),
                  TextFormField(
                    controller: _priceController,
                    decoration: InputDecoration(labelText: 'Price', prefixText: '\$', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    validator: (v) => double.tryParse(v ?? '') == null ? 'Valid price required' : null,
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _prepTimeController,
                          decoration: InputDecoration(labelText: 'Prep Time (min)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: TextFormField(
                          controller: _stationController,
                          decoration: InputDecoration(labelText: 'Kitchen Station', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Expanded(child: SwitchListTile(title: Text('Available'), value: _isAvailable, onChanged: (v) => setState(() => _isAvailable = v), contentPadding: EdgeInsets.zero)),
                      Expanded(child: SwitchListTile(title: Text('Popular'), value: _isPopular, onChanged: (v) => setState(() => _isPopular = v), contentPadding: EdgeInsets.zero)),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Error: $e'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
        TouchButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              _saveItem();
              Navigator.pop(context);
            }
          },
          child: Text('Save'),
        ),
      ],
    );
  }

  void _saveItem() async {
    final dbService = ref.read(databaseServiceProvider);
    final item = MenuItem(
      id: widget.item?.id ?? 0,
      categoryId: _selectedCategoryId,
      name: _nameController.text,
      description: _descController.text.isEmpty ? null : _descController.text,
      price: double.parse(_priceController.text),
      isAvailable: _isAvailable,
      isPopular: _isPopular,
      imagePath: null,
      prepTimeMinutes: int.tryParse(_prepTimeController.text) ?? 0,
      kitchenStation: _stationController.text.isEmpty ? null : _stationController.text,
      sortOrder: widget.item?.sortOrder ?? 0,
      createdAt: widget.item?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    if (widget.item == null) {
      await dbService.createMenuItem(item);
    } else {
      await dbService.updateMenuItem(item);
    }
    ref.invalidate(menuItemsProvider);
  }
}

class _TablesManagerTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tablesAsync = ref.watch(tablesProvider);
    final dbService = ref.watch(databaseServiceProvider);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              Text('Table Management', style: GoogleFonts.playfairDisplay(fontSize: 24.sp, fontWeight: FontWeight.w700)),
              const Spacer(),
              TouchButton(
                onPressed: () => _showAddTableDialog(context, ref),
                child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.add), SizedBox(width: 8.w), Text('Add Table')]),
              ),
            ],
          ),
        ),
        Expanded(
          child: tablesAsync.when(
            data: (tables) => GridView.builder(
              padding: EdgeInsets.all(16.w),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
                childAspectRatio: 1.0,
              ),
              itemCount: tables.length,
              itemBuilder: (context, index) {
                final table = tables[index];
                return _TableAdminCard(table: table);
              },
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }

  void _showAddTableDialog(BuildContext context, WidgetRef ref) {
    final numberController = TextEditingController();
    final sectionController = TextEditingController();
    final capacityController = TextEditingController(text: '4');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Table', style: GoogleFonts.inter()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: numberController, decoration: InputDecoration(labelText: 'Table Number'), keyboardType: TextInputType.number),
            SizedBox(height: 16.h),
            TextField(controller: sectionController, decoration: InputDecoration(labelText: 'Section (optional)')),
            SizedBox(height: 16.h),
            TextField(controller: capacityController, decoration: InputDecoration(labelText: 'Capacity'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          TouchButton(
            onPressed: () async {
              final dbService = ref.read(databaseServiceProvider);
              await dbService.createTable(RestaurantTable(
                id: 0,
                number: int.parse(numberController.text),
                section: sectionController.text.isEmpty ? null : sectionController.text,
                capacity: int.parse(capacityController.text),
                status: TableStatus.available,
                updatedAt: DateTime.now(),
              ));
              ref.invalidate(tablesProvider);
              Navigator.pop(context);
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _TableAdminCard extends ConsumerWidget {
  final RestaurantTable table;

  const _TableAdminCard({required this.table});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: () => _editTable(),
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(12.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Table ${table.number}', style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w700)),
              if (table.section != null) ...[
                SizedBox(height: 4.h),
                Text(table.section!, style: GoogleFonts.inter(fontSize: 11.sp, color: theme.colorScheme.onSurface.withOpacity(0.6))),
              ],
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _getStatusColor(table.status).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  table.status.name.toUpperCase(),
                  style: GoogleFonts.inter(fontSize: 10.sp, fontWeight: FontWeight.w600, color: _getStatusColor(table.status)),
                ),
              ),
              SizedBox(height: 8.h),
              Text('Capacity: ${table.capacity}', style: GoogleFonts.inter(fontSize: 11.sp, color: theme.colorScheme.onSurface.withOpacity(0.6))),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(TableStatus status) {
    switch (status) {
      case TableStatus.available: return Colors.green;
      case TableStatus.occupied: return Colors.orange;
      case TableStatus.needsBill: return Colors.red;
      case TableStatus.reserved: return Colors.blue;
    }
  }

  void _editTable() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Table ${table.number}'),
        content: Text('Table editing would go here'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Close'))],
      ),
    );
  }
}

class _PrinterSettingsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final dbService = ref.watch(databaseServiceProvider);

    return settingsAsync.when(
      data: (settings) {
        final controllers = <String, TextEditingController>{};

        return SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Printer Settings', style: GoogleFonts.playfairDisplay(fontSize: 24.sp, fontWeight: FontWeight.w700)),
              SizedBox(height: 8.h),
              Text('Configure thermal receipt printer connection', style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
              SizedBox(height: 24.h),

              _buildSectionTitle('Connection'),
              DropdownButtonFormField<String>(
                value: settings['printer_type'] ?? 'network',
                decoration: InputDecoration(labelText: 'Printer Type', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                items: ['network', 'bluetooth', 'usb'].map((t) => DropdownMenuItem(value: t, child: Text(t.toUpperCase()))).toList(),
                onChanged: (v) => controllers['printer_type'] = TextEditingController(text: v!),
              ),
              SizedBox(height: 16.h),
              _buildTextField('Printer IP Address', 'printer_ip', settings, controllers),
              _buildTextField('Printer Port', 'printer_port', settings, controllers),
              _buildNumberField('Paper Width (mm)', 'paper_width', settings, controllers),

              SizedBox(height: 24.h),
              _buildSectionTitle('Auto-Print Options'),
              SwitchListTile(
                title: Text('Auto-print Kitchen Ticket', style: GoogleFonts.inter()),
                value: settings['auto_print_kitchen_ticket'] == 'true',
                onChanged: (v) => controllers['auto_print_kitchen_ticket'] = TextEditingController(text: v.toString()),
              ),
              SwitchListTile(
                title: Text('Auto-print Customer Receipt', style: GoogleFonts.inter()),
                value: settings['auto_print_customer_receipt'] == 'true',
                onChanged: (v) => controllers['auto_print_customer_receipt'] = TextEditingController(text: v.toString()),
              ),

              SizedBox(height: 32.h),
              Row(
                children: [
                  Expanded(
                    child: TouchButton(
                      onPressed: () => _savePrinterSettings(controllers),
                      minHeight: 56.h,
                      child: Text('SAVE PRINTER SETTINGS'),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: TouchButton(
                      onPressed: () => _testPrint(),
                      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                      foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
                      minHeight: 56.h,
                      child: Text('TEST PRINT'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(top: 16.h, bottom: 12.h),
      child: Text(title, style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary)),
    );
  }

  Widget _buildTextField(String label, String key, Map<String, String> settings, Map<String, TextEditingController> controllers) {
    final controller = controllers.putIfAbsent(key, () => TextEditingController(text: settings[key] ?? ''));
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label, labelStyle: GoogleFonts.inter(), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)), filled: true, fillColor: theme.colorScheme.surfaceContainerHighest),
        style: GoogleFonts.inter(fontSize: 14.sp),
      ),
    );
  }

  Widget _buildNumberField(String label, String key, Map<String, String> settings, Map<String, TextEditingController> controllers) {
    final controller = controllers.putIfAbsent(key, () => TextEditingController(text: settings[key] ?? ''));
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label, labelStyle: GoogleFonts.inter(), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)), filled: true, fillColor: theme.colorScheme.surfaceContainerHighest),
        style: GoogleFonts.inter(fontSize: 14.sp),
      ),
    );
  }

  void _savePrinterSettings(Map<String, TextEditingController> controllers) async {
    final dbService = ref.read(databaseServiceProvider);
    for (final entry in controllers.entries) {
      await dbService.setSetting(entry.key, entry.value.text);
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Printer settings saved!')));
  }

  void _testPrint() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Test print sent to printer')));
  }
}

class _ReportsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dbService = ref.watch(databaseServiceProvider);

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            height: 60.h,
            margin: EdgeInsets.all(16.w),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12.r)),
            child: TabBar(
              indicator: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(10.r)),
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: const [Tab(text: 'Daily Sales'), Tab(text: 'Order History')],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _DailySalesReport(),
                _OrderHistoryReport(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DailySalesReport extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dbService = ref.watch(databaseServiceProvider);

    return FutureBuilder<List<Order>>(
      future: dbService.getOrdersByDateRange(DateTime.now().subtract(const Duration(days: 1)), DateTime.now()),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final orders = snapshot.data!;
        final completedOrders = orders.where((o) => o.status == OrderStatus.completed).toList();
        final totalSales = completedOrders.fold(0.0, (sum, o) => sum + o.totalAmount);
        final totalOrders = completedOrders.length;
        final avgOrder = totalOrders > 0 ? totalSales / totalOrders : 0.0;

        return SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Daily Sales Report', style: GoogleFonts.playfairDisplay(fontSize: 24.sp, fontWeight: FontWeight.w700)),
              SizedBox(height: 8.h),
              Text('${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}', style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
              SizedBox(height: 24.h),

              // Summary Cards
              Row(
                children: [
                  Expanded(child: _StatCard('Total Sales', '\$${totalSales.toStringAsFixed(2)}', Icons.attach_money, Colors.green)),
                  SizedBox(width: 16.w),
                  Expanded(child: _StatCard('Total Orders', '$totalOrders', Icons.receipt_long, Theme.of(context).colorScheme.primary)),
                  SizedBox(width: 16.w),
                  Expanded(child: _StatCard('Avg. Order', '\$${avgOrder.toStringAsFixed(2)}', Icons.trending_up, Theme.of(context).colorScheme.secondary)),
                ],
              ),

              SizedBox(height: 24.h),
              _buildSectionTitle('Orders by Type'),
              _buildTypeBreakdown(completedOrders),

              SizedBox(height: 24.h),
              _buildSectionTitle('Orders by Waiter'),
              _buildWaiterBreakdown(completedOrders),

              SizedBox(height: 24.h),
              _buildSectionTitle('Payment Methods'),
              _buildPaymentBreakdown(completedOrders, dbService),
            ],
          ),
        );
      },
    );
  }

  Widget _StatCard(String label, String value, IconData icon, Color color) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Icon(icon, color: color), const Spacer(), Text(value, style: GoogleFonts.robotoMono(fontSize: 20.sp, fontWeight: FontWeight.w700, color: color))]),
            SizedBox(height: 8.h),
            Text(label, style: GoogleFonts.inter(fontSize: 13.sp, color: theme.colorScheme.onSurface.withOpacity(0.6))),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Text(title, style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary)),
    );
  }

  Widget _buildTypeBreakdown(List<Order> orders) {
    final dineIn = orders.where((o) => o.type == OrderType.dineIn).length;
    final takeout = orders.where((o) => o.type == OrderType.takeout).length;

    return Row(
      children: [
        Expanded(child: _BreakdownCard('Dine-In', dineIn, Theme.of(context).colorScheme.primary)),
        SizedBox(width: 16.w),
        Expanded(child: _BreakdownCard('Takeout', takeout, Theme.of(context).colorScheme.secondary)),
      ],
    );
  }

  Widget _buildWaiterBreakdown(List<Order> orders) {
    final Map<String, int> waiterCounts = {};
    for (final o in orders) {
      waiterCounts[o.waiterName ?? 'Unknown'] = (waiterCounts[o.waiterName ?? 'Unknown'] ?? 0) + 1;
    }

    return Wrap(
      spacing: 12.w,
      runSpacing: 12.h,
      children: waiterCounts.entries.map((e) => _BreakdownCard(e.key, e.value, Theme.of(context).colorScheme.tertiary)).toList(),
    );
  }

  Widget _buildPaymentBreakdown(List<Order> orders, DatabaseService dbService) {
    // Simplified - would query payments in real app
    return _BreakdownCard('Cash/Card/Mobile', orders.length, Colors.green);
  }

  Widget _BreakdownCard(String label, int count, Color color) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            Text('$count', style: GoogleFonts.robotoMono(fontSize: 24.sp, fontWeight: FontWeight.w700, color: color)),
            Text(label, style: GoogleFonts.inter(fontSize: 13.sp, color: theme.colorScheme.onSurface.withOpacity(0.6))),
          ],
        ),
      ),
    );
  }
}

class _OrderHistoryReport extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dbService = ref.watch(databaseServiceProvider);

    return FutureBuilder<List<Order>>(
      future: dbService.getOrdersByDateRange(DateTime.now().subtract(const Duration(days: 30)), DateTime.now()),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final orders = snapshot.data!;

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  Text('Order History', style: GoogleFonts.playfairDisplay(fontSize: 24.sp, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  DropdownButton<String>(
                    value: 'All',
                    items: ['All', 'Dine-In', 'Takeout', 'Paid', 'Unpaid'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) {},
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return _OrderHistoryTile(order: order);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OrderHistoryTile extends ConsumerWidget {
  final Order order;

  const _OrderHistoryTile({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    Color statusColor;
    switch (order.status) {
      case OrderStatus.completed: statusColor = Colors.green; break;
      case OrderStatus.cancelled: statusColor = Colors.red; break;
      case OrderStatus.paid: statusColor = Colors.blue; break;
      default: statusColor = Colors.orange;
    }

    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: order.type == OrderType.dineIn ? theme.colorScheme.primary : theme.colorScheme.secondary,
          child: Text(order.type == OrderType.dineIn ? 'T' : 'O', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ),
        title: Row(
          children: [
            Text(order.orderNumber, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(color: statusColor.withOpacity(0.15), borderRadius: BorderRadius.circular(4.r)),
              child: Text(order.status.name.toUpperCase(), style: GoogleFonts.inter(fontSize: 10.sp, fontWeight: FontWeight.w600, color: statusColor)),
            ),
          ],
        ),
        subtitle: Text(
          '${order.type == OrderType.dineIn ? "Table ${order.tableNumber}" : "Takeout"} • ${order.waiterName} • ${order.items.length} items',
          style: GoogleFonts.inter(fontSize: 12.sp),
        ),
        trailing: Text('\$${order.totalAmount.toStringAsFixed(2)}', style: GoogleFonts.robotoMono(fontSize: 16.sp, fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
        onTap: () => _showOrderDetail(),
      ),
    );
  }

  void _showOrderDetail() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order ${order.orderNumber}'),
        content: Text('Order details would go here'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Close'))],
      ),
    );
  }
}