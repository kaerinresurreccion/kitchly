import 'package:flutter/material.dart';

import 'database_helper.dart';
import 'main.dart' show KitchlyColors, KitchlyColorsContext;

class ShoppingScreen extends StatefulWidget {
  const ShoppingScreen({super.key});

  @override
  State<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends State<ShoppingScreen> {
  KitchlyColors get kc => context.kitchly;
  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  List<Map<String, dynamic>> shoppingItems = [];
  List<Map<String, String>> suggestions = [];
  bool isLoading = true;
  bool showPurchased = false;

  final TextEditingController quickAddController = TextEditingController();

  // Category order used for grouping the list
  static const List<String> categoryOrder = [
    'Fruits',
    'Vegetables',
    'Meat',
    'Seafood',
    'Dairy',
    'Grains',
    'Pantry',
    'Household',
    'Other',
  ];

  static const List<String> shoppingUnits = [
    'pieces',
    'grams',
    'kilograms',
    'milliliters',
    'liters',
    'packs',
    'bottles',
    'cans',
    'boxes',
  ];

  @override
  void initState() {
    super.initState();
    loadShoppingItems();
  }

  @override
  void dispose() {
    quickAddController.dispose();
    super.dispose();
  }

  Future<void> loadShoppingItems() async {
    try {
      final items = await DatabaseHelper.instance.getShoppingItems();
      final inventory = await DatabaseHelper.instance.getFoodItems();
      if (!mounted) return;
      setState(() {
        shoppingItems = items;
        suggestions = buildSuggestions(inventory, items);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showMessage('Unable to load shopping list.');
    }
  }

  List<Map<String, dynamic>> get pendingItems => shoppingItems
      .where((item) => (item['is_purchased'] as int? ?? 0) == 0)
      .toList();

  List<Map<String, dynamic>> get purchasedItems => shoppingItems
      .where((item) => (item['is_purchased'] as int? ?? 0) == 1)
      .toList();

  // SUGGESTIONS FROM INVENTORY
  // Items expiring today/tomorrow (or already expired), or nearly used up
  // (2 pieces or fewer), that are not already on the "to buy" list.
  List<Map<String, String>> buildSuggestions(
    List<Map<String, dynamic>> inventory,
    List<Map<String, dynamic>> currentList,
  ) {
    final pendingNames = currentList
        .where((item) => (item['is_purchased'] as int? ?? 0) == 0)
        .map((item) => item['name'].toString().trim().toLowerCase())
        .toSet();

    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final results = <Map<String, String>>[];
    final seen = <String>{};

    for (final food in inventory) {
      final name = food['name']?.toString().trim() ?? '';
      if (name.isEmpty) continue;

      final key = name.toLowerCase();
      if (pendingNames.contains(key) || seen.contains(key)) continue;

      final expiry = DateTime.tryParse(
        food['expiration_date']?.toString() ?? '',
      );
      final quantity = (food['quantity'] as num?)?.toDouble() ?? 0;
      final unit = food['unit']?.toString() ?? 'pieces';

      String? reason;
      if (expiry != null) {
        final days = DateTime.utc(
          expiry.year,
          expiry.month,
          expiry.day,
        ).difference(today).inDays;
        if (days < 0) {
          reason = 'Expired in your ${food['storage'] ?? 'kitchen'}';
        } else if (days == 0) {
          reason = 'Expires today';
        } else if (days == 1) {
          reason = 'Expires tomorrow';
        }
      }
      if (reason == null && unit == 'pieces' && quantity > 0 && quantity <= 2) {
        final q = quantity == quantity.roundToDouble()
            ? quantity.toInt().toString()
            : quantity.toString();
        reason = 'Only $q ${quantity == 1 ? 'piece' : 'pieces'} left';
      }
      if (reason == null) continue;

      seen.add(key);
      results.add({
        'name': name,
        'reason': reason,
        'category': categoryOrder.contains(food['category'])
            ? food['category'].toString()
            : 'Other',
        'unit': shoppingUnits.contains(unit) ? unit : 'pieces',
      });

      if (results.length == 3) break;
    }

    return results;
  }

  Future<void> insertItem({
    required String name,
    required String category,
    required double quantity,
    required String unit,
  }) async {
    final now = DateTime.now();
    await DatabaseHelper.instance.insertShoppingItem({
      'id': now.microsecondsSinceEpoch.toString(),
      'name': name,
      'category': category,
      'quantity': quantity,
      'unit': unit,
      'is_purchased': 0,
      'date_added': now.toIso8601String(),
    });
  }

  // QUICK ADD (name only, 1 piece, category Other)
  Future<void> quickAdd() async {
    final name = quickAddController.text.trim();
    if (name.isEmpty) {
      await openAddItem();
      return;
    }

    try {
      await insertItem(
        name: name,
        category: 'Other',
        quantity: 1,
        unit: 'pieces',
      );
      quickAddController.clear();
      await loadShoppingItems();
      if (!mounted) return;
      setState(() => showPurchased = false);
      showMessage('$name added to your list.');
    } catch (e) {
      if (!mounted) return;
      showMessage('Unable to add item. Please try again.');
    }
  }

  Future<void> addSuggestion(Map<String, String> suggestion) async {
    try {
      await insertItem(
        name: suggestion['name']!,
        category: suggestion['category']!,
        quantity: 1,
        unit: suggestion['unit']!,
      );
      await loadShoppingItems();
      if (!mounted) return;
      showMessage('${suggestion['name']} added to your list.');
    } catch (e) {
      if (!mounted) return;
      showMessage('Unable to add item. Please try again.');
    }
  }

  // FULL ADD DIALOG (prefilled with whatever is typed in quick add)
  Future<void> openAddItem() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) =>
          ShoppingItemDialog(initialName: quickAddController.text.trim()),
    );
    if (result == null) return;

    try {
      await insertItem(
        name: result['name'] as String,
        category: result['category'] as String,
        quantity: result['quantity'] as double,
        unit: result['unit'] as String,
      );
      quickAddController.clear();
      await loadShoppingItems();
      if (!mounted) return;
      setState(() => showPurchased = false);
      showMessage('Item added to your shopping list.');
    } catch (e) {
      if (!mounted) return;
      showMessage('Unable to add item. Please try again.');
    }
  }

  Future<void> openEditItem(Map<String, dynamic> item) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => ShoppingItemDialog(item: item),
    );
    if (result == null) return;

    final updatedItem = {
      'name': result['name'],
      'category': result['category'],
      'quantity': result['quantity'],
      'unit': result['unit'],
      'is_purchased': item['is_purchased'] ?? 0,
      'date_added': item['date_added'],
    };

    try {
      await DatabaseHelper.instance.updateShoppingItem(
        item['id'].toString(),
        updatedItem,
      );
      await loadShoppingItems();
      if (!mounted) return;
      showMessage('Shopping item updated.');
    } catch (e) {
      if (!mounted) return;
      showMessage('Unable to update item. Please try again.');
    }
  }

  Future<void> togglePurchased(Map<String, dynamic> item) async {
    final currentStatus = item['is_purchased'] as int? ?? 0;
    final newStatus = currentStatus == 1 ? 0 : 1;

    final updatedItem = {
      'name': item['name'],
      'category': item['category'],
      'quantity': item['quantity'],
      'unit': item['unit'],
      'is_purchased': newStatus,
      'date_added': item['date_added'],
    };

    try {
      await DatabaseHelper.instance.updateShoppingItem(
        item['id'].toString(),
        updatedItem,
      );
      await loadShoppingItems();
      if (!mounted) return;
      showMessage(
        newStatus == 1
            ? '${item['name']} marked as bought.'
            : '${item['name']} moved back to your list.',
      );
    } catch (e) {
      if (!mounted) return;
      showMessage('Unable to update item.');
    }
  }

  Future<void> deleteItem(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: kc.surface,
        title: Text(
          'Delete item?',
          style: TextStyle(color: kc.text, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Are you sure you want to remove "${item['name']}" from your shopping list?',
          style: TextStyle(color: kc.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel', style: TextStyle(color: kc.muted)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: kc.urgent,
              foregroundColor: kc.onPrimary,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await DatabaseHelper.instance.deleteShoppingItem(item['id'].toString());
      await loadShoppingItems();
      if (!mounted) return;
      showMessage('Item removed from shopping list.');
    } catch (e) {
      if (!mounted) return;
      showMessage('Unable to delete item.');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  String formatQuantity(dynamic value) {
    final quantity = (value as num).toDouble();
    return quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toString();
  }

  IconData categoryIcon(String category) {
    switch (category) {
      case 'Fruits':
        return Icons.apple_outlined;
      case 'Vegetables':
        return Icons.eco_outlined;
      case 'Meat':
        return Icons.set_meal_outlined;
      case 'Seafood':
        return Icons.phishing_outlined;
      case 'Dairy':
        return Icons.water_drop_outlined;
      case 'Grains':
        return Icons.grass_outlined;
      case 'Pantry':
        return Icons.inventory_2_outlined;
      case 'Household':
        return Icons.cleaning_services_outlined;
      default:
        return Icons.shopping_basket_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayedItems = showPurchased ? purchasedItems : pendingItems;

    // Group the visible items by category
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final item in displayedItems) {
      final category = categoryOrder.contains(item['category'])
          ? item['category'].toString()
          : 'Other';
      groups.putIfAbsent(category, () => []).add(item);
    }
    final orderedCategories = categoryOrder
        .where((category) => groups.containsKey(category))
        .toList();

    return Scaffold(
      backgroundColor: kc.background,
      body: SafeArea(
        child: isLoading
            ? Center(child: CircularProgressIndicator(color: kc.primary))
            : RefreshIndicator(
                color: kc.primary,
                onRefresh: loadShoppingItems,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                  children: [
                    // HEADER
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Shopping list',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: kc.text,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${pendingItems.length} to buy · ${purchasedItems.length} bought',
                                style: TextStyle(fontSize: 13, color: kc.muted),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: loadShoppingItems,
                          tooltip: 'Refresh list',
                          icon: Icon(Icons.refresh_rounded, color: kc.muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _buildTripCard(),
                    const SizedBox(height: 16),
                    _buildQuickAdd(),
                    const SizedBox(height: 14),
                    _buildTabs(),
                    const SizedBox(height: 18),
                    if (displayedItems.isEmpty)
                      _buildEmptyState()
                    else
                      ...orderedCategories.map(
                        (category) =>
                            _buildCategoryGroup(category, groups[category]!),
                      ),
                    if (!showPurchased && suggestions.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      _buildSuggestions(),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  // GROCERY TRIP CARD
  Widget _buildTripCard() {
    final total = shoppingItems.length;
    final bought = purchasedItems.length;
    final progress = total == 0 ? 0.0 : bought / total;

    final cardColor = isDark
        ? Color.alphaBlend(kc.primary.withValues(alpha: 0.16), kc.surface)
        : kc.primary;
    final textColor = isDark ? kc.text : kc.onPrimary;
    final mutedColor = textColor.withValues(alpha: 0.75);
    final pillColor = textColor.withValues(alpha: isDark ? 0.07 : 0.13);

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(26),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -50,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: pillColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GROCERY TRIP',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: mutedColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        total == 0
                            ? 'Your list is empty'
                            : '$bought of $total ${total == 1 ? 'item' : 'items'} bought',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: textColor.withValues(
                            alpha: isDark ? 0.12 : 0.18,
                          ),
                          color: isDark ? kc.primary : kc.accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: pillColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: textColor,
                    size: 26,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // QUICK ADD FIELD
  Widget _buildQuickAdd() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: quickAddController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => quickAdd(),
            style: TextStyle(fontSize: 14, color: kc.text),
            decoration: InputDecoration(
              hintText: 'Add an item, like Eggs',
              hintStyle: TextStyle(color: kc.muted, fontSize: 14),
              prefixIcon: Icon(Icons.add_rounded, color: kc.muted),
              filled: true,
              fillColor: kc.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(color: kc.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(color: kc.primary, width: 1.4),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 50,
          height: 50,
          child: Tooltip(
            message: 'Add with details',
            child: FilledButton(
              onPressed: openAddItem,
              style: FilledButton.styleFrom(
                backgroundColor: kc.primary,
                foregroundColor: kc.onPrimary,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Icon(Icons.arrow_forward_rounded, size: 22),
            ),
          ),
        ),
      ],
    );
  }

  // TO BUY / BOUGHT TABS
  Widget _buildTabs() {
    Widget tab(String label, bool selected, VoidCallback onTap) {
      return Expanded(
        child: Material(
          color: selected ? kc.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                  color: selected ? kc.onPrimary : kc.muted,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: kc.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: kc.border),
      ),
      child: Row(
        children: [
          tab(
            'To buy ${pendingItems.length}',
            !showPurchased,
            () => setState(() => showPurchased = false),
          ),
          const SizedBox(width: 4),
          tab(
            'Bought ${purchasedItems.length}',
            showPurchased,
            () => setState(() => showPurchased = true),
          ),
        ],
      ),
    );
  }

  // ONE CATEGORY GROUP
  Widget _buildCategoryGroup(
    String category,
    List<Map<String, dynamic>> items,
  ) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) {
        rows.add(
          Divider(height: 1, thickness: 1, indent: 52, color: kc.border),
        );
      }
      rows.add(_buildShoppingRow(items[i]));
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 8),
            child: Row(
              children: [
                Icon(categoryIcon(category), size: 17, color: kc.primary),
                const SizedBox(width: 8),
                Text(
                  category,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: kc.text,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${items.length}',
                  style: TextStyle(fontSize: 12, color: kc.muted),
                ),
              ],
            ),
          ),
          Material(
            color: kc.surface,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: Column(children: rows),
          ),
        ],
      ),
    );
  }

  // ONE ITEM ROW
  Widget _buildShoppingRow(Map<String, dynamic> item) {
    final isPurchased = (item['is_purchased'] as int? ?? 0) == 1;

    return InkWell(
      onTap: () => togglePurchased(item),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: isPurchased ? kc.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: isPurchased ? kc.primary : kc.border,
                  width: 2,
                ),
              ),
              child: isPurchased
                  ? Icon(Icons.check_rounded, size: 17, color: kc.onPrimary)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name'].toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isPurchased ? kc.muted : kc.text,
                      decoration: isPurchased
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: kc.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatQuantity(item['quantity'])} ${item['unit']}',
                    style: TextStyle(fontSize: 12, color: kc.muted),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'More options',
              icon: Icon(Icons.more_vert_rounded, color: kc.muted),
              color: kc.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              onSelected: (value) {
                if (value == 'edit') openEditItem(item);
                if (value == 'delete') deleteItem(item);
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 19, color: kc.text),
                      const SizedBox(width: 12),
                      Text('Edit', style: TextStyle(color: kc.text)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, size: 19, color: kc.urgent),
                      const SizedBox(width: 12),
                      Text('Delete', style: TextStyle(color: kc.urgent)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // SUGGESTED FROM YOUR KITCHEN
  Widget _buildSuggestions() {
    final rows = <Widget>[];
    for (var i = 0; i < suggestions.length; i++) {
      final s = suggestions[i];
      if (i > 0) rows.add(Divider(height: 1, color: kc.border));
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s['name']!,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kc.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s['reason']!,
                      style: TextStyle(fontSize: 12, color: kc.muted),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () => addSuggestion(s),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Add'),
                style: TextButton.styleFrom(
                  foregroundColor: kc.primary,
                  backgroundColor: kc.primary.withValues(alpha: 0.12),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: kc.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_outlined, size: 18, color: kc.accent),
              const SizedBox(width: 8),
              Text(
                'Suggested from your kitchen',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: kc.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ...rows,
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 36),
      decoration: BoxDecoration(
        color: kc.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(color: kc.tile, shape: BoxShape.circle),
            child: Icon(
              showPurchased
                  ? Icons.check_circle_outline_rounded
                  : Icons.shopping_cart_outlined,
              size: 28,
              color: kc.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            showPurchased ? 'Nothing bought yet' : 'Your list is empty',
            style: TextStyle(
              color: kc.text,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            showPurchased
                ? 'Items you check off will show up here.'
                : 'Type an item above to add it to your list.',
            textAlign: TextAlign.center,
            style: TextStyle(color: kc.muted, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class ShoppingItemDialog extends StatefulWidget {
  final Map<String, dynamic>? item;
  final String? initialName;

  const ShoppingItemDialog({super.key, this.item, this.initialName});

  @override
  State<ShoppingItemDialog> createState() => _ShoppingItemDialogState();
}

class _ShoppingItemDialogState extends State<ShoppingItemDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController quantityController;

  final List<String> categories = [
    'Fruits',
    'Vegetables',
    'Meat',
    'Seafood',
    'Dairy',
    'Grains',
    'Pantry',
    'Household',
    'Other',
  ];

  final List<String> units = [
    'pieces',
    'grams',
    'kilograms',
    'milliliters',
    'liters',
    'packs',
    'bottles',
    'cans',
    'boxes',
  ];

  late String selectedCategory;
  late String selectedUnit;

  bool get isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.item?['name']?.toString() ?? widget.initialName ?? '',
    );

    quantityController = TextEditingController(
      text: widget.item?['quantity']?.toString() ?? '1',
    );

    selectedCategory = categories.contains(widget.item?['category'])
        ? widget.item!['category'].toString()
        : 'Other';

    selectedUnit = units.contains(widget.item?['unit'])
        ? widget.item!['unit'].toString()
        : 'pieces';
  }

  @override
  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    super.dispose();
  }

  void saveItem() {
    if (!_formKey.currentState!.validate()) return;

    final quantity = double.tryParse(quantityController.text.trim());
    if (quantity == null || quantity <= 0) return;

    Navigator.pop(context, {
      'name': nameController.text.trim(),
      'category': selectedCategory,
      'quantity': quantity,
      'unit': selectedUnit,
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      backgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        isEditing ? 'Edit Shopping Item' : 'Add Shopping Item',
        style: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
          fontSize: 19,
        ),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: _inputDecoration(
                  'Item name',
                  Icons.shopping_bag_outlined,
                  scheme,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter an item name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: quantityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _inputDecoration(
                  'Quantity',
                  Icons.numbers_rounded,
                  scheme,
                ),
                validator: (value) {
                  final quantity = double.tryParse(value?.trim() ?? '');

                  if (quantity == null || quantity <= 0) {
                    return 'Enter a quantity greater than zero.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: selectedUnit,
                decoration: _inputDecoration(
                  'Unit',
                  Icons.straighten_rounded,
                  scheme,
                ),
                items: units
                    .map(
                      (unit) =>
                          DropdownMenuItem(value: unit, child: Text(unit)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => selectedUnit = value);
                  }
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: _inputDecoration(
                  'Category',
                  Icons.category_outlined,
                  scheme,
                ),
                items: categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => selectedCategory = value);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
        ElevatedButton(
          onPressed: saveItem,
          style: ElevatedButton.styleFrom(
            backgroundColor: scheme.primary,
            foregroundColor: scheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(isEditing ? 'Save Changes' : 'Add Item'),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon,
    ColorScheme scheme,
  ) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: scheme.onSurfaceVariant),
      prefixIcon: Icon(icon, color: scheme.primary, size: 20),
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.primary, width: 1.3),
      ),
    );
  }
}
