import 'package:flutter/material.dart';

import 'database_helper.dart';
import 'main.dart' show KitchlyColors, KitchlyColorsContext;

class WasteScreen extends StatefulWidget {
  final VoidCallback? onWasteChanged;
  final int refreshRequest;

  const WasteScreen({super.key, this.onWasteChanged, this.refreshRequest = 0});

  @override
  State<WasteScreen> createState() => _WasteScreenState();
}

class _WasteScreenState extends State<WasteScreen> {
  KitchlyColors get kc => context.kitchly;

  List<Map<String, dynamic>> wasteRecords = [];
  bool isLoading = true;
  String reasonFilter = 'All';

  @override
  void initState() {
    super.initState();
    loadWasteRecords();
  }

  // Reload when waste is recorded from another screen (e.g. Inventory menu)
  @override
  void didUpdateWidget(covariant WasteScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshRequest != widget.refreshRequest) {
      loadWasteRecords();
    }
  }

  Future<void> loadWasteRecords() async {
    try {
      final records = await DatabaseHelper.instance.getWasteRecords();

      if (!mounted) return;

      setState(() {
        wasteRecords = records;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to load waste records: $error')),
      );
    }
  }

  Future<void> openAddWaste() async {
    try {
      final inventoryItems = await DatabaseHelper.instance.getFoodItems();

      if (!mounted) return;

      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) {
          return AddWasteDialog(inventoryItems: inventoryItems);
        },
      );

      if (result == null || !mounted) return;

      await DatabaseHelper.instance.recordWaste(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        inventoryItemId: result['inventory_item_id'] as String?,
        foodName: result['food_name'] as String,
        category: result['category'] as String?,
        quantity: result['quantity'] as double,
        unit: result['unit'] as String,
        reason: result['reason'] as String,
        dateWasted: result['date_wasted'] as String,
        note: result['note'] as String?,
      );

      await loadWasteRecords();
      widget.onWasteChanged?.call();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${result['food_name']} was recorded in your Waste Journal.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to record food waste: $error')),
      );
    }
  }

  String formatDate(String value) {
    final date = DateTime.parse(value).toLocal();

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String formatQuantity(dynamic value) {
    final quantity = (value as num).toDouble();

    return quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toString();
  }

  // REASON FILTER (History)
  static const List<String> reasonOptions = [
    'Spoiled',
    'Expired',
    'Overripe',
    'Leftovers',
    'Other',
  ];

  static const List<String> monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  Color reasonColor(String reason) {
    switch (reason) {
      case 'Spoiled':
        return kc.urgent;
      case 'Expired':
        return kc.expired;
      case 'Overripe':
        return kc.warning;
      case 'Leftovers':
        return isDark ? const Color(0xFFA3B3CF) : const Color(0xFF5A6B8A);
      default:
        return kc.muted;
    }
  }

  IconData categoryIcon(String? category) {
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
      default:
        return Icons.no_food_outlined;
    }
  }

  DateTime recordDate(Map<String, dynamic> record) {
    return DateTime.tryParse(record['date_wasted'] as String? ?? '')
            ?.toLocal() ??
        DateTime.now();
  }

  String tipForReason(String reason) {
    switch (reason) {
      case 'Spoiled':
        return 'Try storing it colder or using it sooner.';
      case 'Expired':
        return 'Check Use First more often.';
      case 'Overripe':
        return 'Buy fewer at a time or freeze the extras.';
      case 'Leftovers':
        return 'Cook smaller portions or freeze leftovers.';
      default:
        return 'Try buying a little less of it.';
    }
  }

  // THIS MONTH CARD
  Widget monthCard() {
    final now = DateTime.now();
    final lastMonthDate = DateTime(now.year, now.month - 1, 1);

    final thisMonth = wasteRecords.where((r) {
      final d = recordDate(r);
      return d.year == now.year && d.month == now.month;
    }).toList();

    final lastMonthCount = wasteRecords.where((r) {
      final d = recordDate(r);
      return d.year == lastMonthDate.year && d.month == lastMonthDate.month;
    }).length;

    final lastMonthName = monthNames[lastMonthDate.month - 1];
    final diff = lastMonthCount - thisMonth.length;
    final comparison = thisMonth.isEmpty && lastMonthCount == 0
        ? 'Nothing wasted yet'
        : diff > 0
        ? '$diff fewer than $lastMonthName'
        : diff < 0
        ? '${-diff} more than $lastMonthName'
        : 'Same as $lastMonthName';

    final reasonCounts = <String, int>{};
    for (final r in thisMonth) {
      final reason = r['reason'] as String? ?? 'Other';
      reasonCounts[reason] = (reasonCounts[reason] ?? 0) + 1;
    }

    // Most wasted food overall (needs at least 2 records)
    final byName = <String, List<Map<String, dynamic>>>{};
    for (final r in wasteRecords) {
      final name = (r['food_name'] as String? ?? '').trim();
      if (name.isEmpty) continue;
      byName.putIfAbsent(name.toLowerCase(), () => []).add(r);
    }
    MapEntry<String, List<Map<String, dynamic>>>? top;
    for (final entry in byName.entries) {
      if (entry.value.length < 2) continue;
      if (top == null || entry.value.length > top.value.length) top = entry;
    }

    String? tipText;
    if (top != null) {
      final displayName = top.value.first['food_name'] as String;
      final reasons = <String, int>{};
      for (final r in top.value) {
        final reason = r['reason'] as String? ?? 'Other';
        reasons[reason] = (reasons[reason] ?? 0) + 1;
      }
      final mainReason = reasons.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;
      tipText =
          'Most wasted: $displayName, ${top.value.length} times. ${tipForReason(mainReason)}';
    }

    final cardColor = isDark
        ? Color.alphaBlend(kc.primary.withValues(alpha: 0.16), kc.surface)
        : kc.primary;
    final textColor = isDark ? kc.text : kc.onPrimary;
    final mutedColor = textColor.withValues(alpha: 0.75);
    final pillColor = textColor.withValues(alpha: isDark ? 0.07 : 0.13);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(26),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -40,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: pillColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'THIS MONTH',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                              color: mutedColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text.rich(
                            TextSpan(
                              text: '${thisMonth.length}',
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                height: 1,
                              ),
                              children: [
                                TextSpan(
                                  text: thisMonth.length == 1
                                      ? '  item wasted'
                                      : '  items wasted',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            style: TextStyle(color: textColor),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: pillColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        comparison,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                  ],
                ),
                if (reasonCounts.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      height: 10,
                      child: Row(
                        children: [
                          for (final reason in reasonOptions)
                            if ((reasonCounts[reason] ?? 0) > 0)
                              Expanded(
                                flex: reasonCounts[reason]!,
                                child: Container(
                                  margin: const EdgeInsets.only(right: 3),
                                  color: reasonColor(reason),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 14,
                    runSpacing: 8,
                    children: [
                      for (final reason in reasonOptions)
                        if ((reasonCounts[reason] ?? 0) > 0)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: reasonColor(reason),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                reason,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: mutedColor,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${reasonCounts[reason]}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),
                    ],
                  ),
                ],
                if (tipText != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: pillColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.trending_up_rounded,
                          size: 18,
                          color: textColor,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            tipText,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: textColor,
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
        ],
      ),
    );
  }

  Widget reasonChip(String label) {
    final selected = reasonFilter == label;

    return Material(
      color: selected ? kc.primary : kc.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: selected ? kc.primary : kc.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => reasonFilter = label),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.bold : FontWeight.w600,
              color: selected ? kc.onPrimary : kc.text,
            ),
          ),
        ),
      ),
    );
  }

  Widget wasteCard(Map<String, dynamic> record) {
    final reason = record['reason'] as String? ?? 'Other';
    final note = (record['note'] as String?) ?? '';
    final color = reasonColor(reason);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kc.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  categoryIcon(record['category'] as String?),
                  color: color,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record['food_name'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: kc.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatQuantity(record['quantity'])} ${record['unit']} · '
                      '${record['inventory_item_id'] == null ? 'Manual entry' : 'From inventory'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: kc.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  reason,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          if (note.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                color: kc.tile,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.sticky_note_2_outlined, size: 15, color: kc.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      note,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: kc.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 13, color: kc.muted),
              const SizedBox(width: 6),
              Text(
                formatDate(record['date_wasted'] as String),
                style: TextStyle(fontSize: 11, color: kc.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget emptyHistory() {
    final filtered = reasonFilter != 'All';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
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
              filtered ? Icons.filter_alt_off_outlined : Icons.eco_outlined,
              size: 28,
              color: kc.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            filtered ? 'No $reasonFilter records' : 'No waste recorded yet',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: kc.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            filtered
                ? 'Try another reason or show all records.'
                : 'When food goes to waste, record it here to spot patterns.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, height: 1.5, color: kc.muted),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sorted = [...wasteRecords]
      ..sort((a, b) => recordDate(b).compareTo(recordDate(a)));
    final visible = reasonFilter == 'All'
        ? sorted
        : sorted.where((r) => r['reason'] == reasonFilter).toList();

    // Group history by month
    final historyChildren = <Widget>[];
    String? currentMonth;
    for (final record in visible) {
      final d = recordDate(record);
      final label = '${monthNames[d.month - 1].toUpperCase()} ${d.year}';
      if (label != currentMonth) {
        currentMonth = label;
        historyChildren.add(
          Padding(
            padding: EdgeInsets.only(
              top: historyChildren.isEmpty ? 0 : 8,
              bottom: 10,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: kc.muted,
              ),
            ),
          ),
        );
      }
      historyChildren.add(wasteCard(record));
    }

    return SafeArea(
      child: RefreshIndicator(
        color: kc.primary,
        onRefresh: loadWasteRecords,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                          'Waste journal',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: kc.text,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'See what gets thrown away and why',
                          style: TextStyle(fontSize: 13, color: kc.muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: loadWasteRecords,
                    tooltip: 'Refresh',
                    icon: Icon(Icons.refresh_rounded, color: kc.muted),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              monthCard(),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: openAddWaste,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Record food waste'),
                  style: FilledButton.styleFrom(
                    backgroundColor: kc.primary,
                    foregroundColor: kc.onPrimary,
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // HISTORY
              Text(
                'History',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: kc.text,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [reasonChip('All'), ...reasonOptions.map(reasonChip)],
              ),
              const SizedBox(height: 16),

              if (isLoading)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: CircularProgressIndicator(color: kc.primary),
                  ),
                )
              else if (visible.isEmpty)
                emptyHistory()
              else
                ...historyChildren,
            ],
          ),
        ),
      ),
    );
  }
}

// ADD WASTE DIALOG

class AddWasteDialog extends StatefulWidget {
  final List<Map<String, dynamic>> inventoryItems;
  final String? initialItemId;

  const AddWasteDialog({
    super.key,
    required this.inventoryItems,
    this.initialItemId,
  });

  @override
  State<AddWasteDialog> createState() => _AddWasteDialogState();
}

class _AddWasteDialogState extends State<AddWasteDialog> {
  KitchlyColors get kc => context.kitchly;

  final formKey = GlobalKey<FormState>();

  final foodNameController = TextEditingController();
  final quantityController = TextEditingController();
  final noteController = TextEditingController();

  String entryType = 'Inventory';
  String? selectedInventoryId;
  String? selectedReason;
  String? selectedUnit = 'pieces';
  DateTime dateWasted = DateTime.now();

  final List<String> reasons = [
    'Spoiled',
    'Expired',
    'Overripe',
    'Leftovers',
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
  ];

  @override
  void initState() {
    super.initState();

    // Pre-select an item when opened from the Inventory menu
    final initialId = widget.initialItemId;
    if (initialId != null &&
        widget.inventoryItems.any(
          (food) => food['id'].toString() == initialId,
        )) {
      selectedInventoryId = initialId;
    }
  }

  Map<String, dynamic>? get selectedItem {
    if (selectedInventoryId == null) return null;

    for (final item in widget.inventoryItems) {
      if (item['id'].toString() == selectedInventoryId) {
        return item;
      }
    }

    return null;
  }

  @override
  void dispose() {
    foodNameController.dispose();
    quantityController.dispose();
    noteController.dispose();
    super.dispose();
  }

  String formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: dateWasted,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context)
              .copyWith(colorScheme: Theme.of(context).colorScheme),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        dateWasted = picked;
      });
    }
  }

  InputDecoration decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13, color: kc.muted),
      filled: true,
      fillColor: kc.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide(color: kc.border),
      ),
    );
  }

  Widget fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: kc.text,
        ),
      ),
    );
  }

  void saveWaste() {
    if (!formKey.currentState!.validate()) return;

    if (selectedReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a waste reason.')),
      );
      return;
    }

    final quantity = double.tryParse(quantityController.text.trim());

    if (quantity == null || quantity <= 0) return;

    final item = entryType == 'Inventory' ? selectedItem : null;

    if (entryType == 'Inventory' && item == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an inventory item.')),
      );
      return;
    }

    if (item != null && quantity > (item['quantity'] as num).toDouble()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Wasted quantity cannot exceed the available quantity.',
          ),
        ),
      );
      return;
    }

    final foodName = item != null
        ? item['name'] as String
        : foodNameController.text.trim();

    final unit = item != null ? item['unit'] as String : selectedUnit!;

    Navigator.pop(context, {
      'inventory_item_id': item?['id']?.toString(),
      'food_name': foodName,
      'category': item?['category'] as String?,
      'quantity': quantity,
      'unit': unit,
      'reason': selectedReason!,
      'date_wasted': dateWasted.toIso8601String(),
      'note': noteController.text.trim().isEmpty
          ? null
          : noteController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = selectedItem;

    return AlertDialog(
      backgroundColor: kc.surface,
      title: Text(
        'Record Food Waste',
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
          color: kc.text,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                fieldLabel('Where is the food recorded?'),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'Inventory', label: Text('Inventory')),
                    ButtonSegment(value: 'Manual', label: Text('Manual')),
                  ],
                  selected: {entryType},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) {
                    setState(() {
                      entryType = selection.first;
                      selectedInventoryId = null;
                      quantityController.clear();
                    });
                  },
                  style: ButtonStyle(
                    textStyle: WidgetStateProperty.all(
                      const TextStyle(fontSize: 11),
                    ),
                    foregroundColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return kc.primary;
                      }
                      return kc.text;
                    }),
                  ),
                ),

                const SizedBox(height: 17),

                if (entryType == 'Inventory') ...[
                  fieldLabel('Select Food Item'),
                  DropdownButtonFormField<String>(
                    value: selectedInventoryId,
                    isExpanded: true,
                    decoration: decoration('Choose inventory item'),
                    items: widget.inventoryItems.map((food) {
                      return DropdownMenuItem<String>(
                        value: food['id'].toString(),
                        child: Text(
                          '${food['name']} (${food['quantity']} ${food['unit']})',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedInventoryId = value;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select a food item.';
                      }
                      return null;
                    },
                  ),
                  if (widget.inventoryItems.isEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 7),
                      child: Text(
                        'Your inventory is empty. Choose Manual to record food waste.',
                        style: TextStyle(fontSize: 11, color: kc.warning),
                      ),
                    ),
                ] else ...[
                  fieldLabel('Food Name'),
                  TextFormField(
                    controller: foodNameController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: decoration('Enter food name'),
                    validator: (value) {
                      if (entryType == 'Manual' &&
                          (value == null || value.trim().isEmpty)) {
                        return 'Please enter the food name.';
                      }
                      return null;
                    },
                  ),
                ],

                const SizedBox(height: 16),

                fieldLabel('Quantity Wasted'),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: quantityController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: decoration('Enter quantity'),
                        validator: (value) {
                          final number = double.tryParse(value?.trim() ?? '');

                          if (number == null || number <= 0) {
                            return 'Enter a valid amount.';
                          }

                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 9),
                    if (entryType == 'Inventory')
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 15,
                        ),
                        decoration: BoxDecoration(
                          color: kc.background,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(
                          item?['unit']?.toString() ?? 'Unit',
                          style: TextStyle(fontSize: 12, color: kc.text),
                        ),
                      )
                    else
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedUnit,
                          isExpanded: true,
                          decoration: decoration('Unit'),
                          items: units.map((unit) {
                            return DropdownMenuItem(
                              value: unit,
                              child: Text(
                                unit,
                                style: const TextStyle(fontSize: 11),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedUnit = value;
                            });
                          },
                        ),
                      ),
                  ],
                ),

                if (item != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Available: ${item['quantity']} ${item['unit']}',
                    style: TextStyle(fontSize: 10, color: kc.muted),
                  ),
                ],

                const SizedBox(height: 16),

                fieldLabel('Reason for Waste'),
                DropdownButtonFormField<String>(
                  value: selectedReason,
                  isExpanded: true,
                  decoration: decoration('Select reason'),
                  items: reasons.map((reason) {
                    return DropdownMenuItem(
                      value: reason,
                      child: Text(reason, style: const TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedReason = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select a reason.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                fieldLabel('Date Wasted'),
                InkWell(
                  onTap: chooseDate,
                  borderRadius: BorderRadius.circular(11),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: kc.background,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 17,
                          color: kc.primary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          formatDate(dateWasted),
                          style: TextStyle(fontSize: 12, color: kc.text),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                fieldLabel('Note (Optional)'),
                TextFormField(
                  controller: noteController,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: decoration('Add a short note...'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: kc.muted)),
        ),
        FilledButton(
          onPressed: saveWaste,
          style: FilledButton.styleFrom(
            backgroundColor: kc.primary,
            foregroundColor: kc.onPrimary,
          ),
          child: const Text('Save Record'),
        ),
      ],
    );
  }
}

// LEGACY COLORS (no longer used by this screen; colors now come from the theme)
class AppWasteColors {
  static const Color gardenGreen = Color(0xFF2F5D50);
  static const Color cream = Color(0xFFF7F4EE);
  static const Color terracotta = Color(0xFFD9875B);
  static const Color darkText = Color(0xFF1F2A25);
  static const Color mutedText = Color(0xFF6B7570);
}
