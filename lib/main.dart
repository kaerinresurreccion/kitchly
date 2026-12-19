import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'database_helper.dart';
import 'recipe_screen.dart';
import 'waste_screen.dart';
import 'shopping_screen.dart' as shopping;
import 'settings_screen.dart';
import 'notification_service.dart';
import 'notification_center_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const KitchlyApp());
}

// LEGACY CONSTANT COLORS
// Kept so other files that still use AppColors keep compiling.
// These are the light-mode values of the default "Kitchly Herb" palette.
// New code should use `context.kitchly` instead (it follows the theme + dark mode).
class AppColors {
  static const Color gardenGreen = Color(0xFF2F5D50);
  static const Color cream = Color(0xFFF7F4EE);
  static const Color terracotta = Color(0xFFD9875B);
  static const Color darkText = Color(0xFF1F2A25);
  static const Color mutedText = Color(0xFF6B7570);
}

// THEME-AWARE COLORS
// Usage inside any widget: final kc = context.kitchly;  then kc.text, kc.surface ...
class KitchlyColors extends ThemeExtension<KitchlyColors> {
  final Color background; // screen background
  final Color surface; // cards, tiles, dialogs
  final Color field; // search bars, dropdowns, inputs, unselected chips
  final Color tile; // small icon boxes / image placeholders
  final Color primary; // brand color (buttons, links, selected states)
  final Color onPrimary; // text/icons on top of primary
  final Color accent; // secondary brand color
  final Color text; // main text
  final Color muted; // subtitles, hints
  final Color border; // dividers, outlines
  final Color fresh; // status: fresh / ready
  final Color warning; // status: expiring soon / use soon
  final Color urgent; // status: eat today, delete, required
  final Color expired; // status: expired

  const KitchlyColors({
    required this.background,
    required this.surface,
    required this.field,
    required this.tile,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.text,
    required this.muted,
    required this.border,
    required this.fresh,
    required this.warning,
    required this.urgent,
    required this.expired,
  });

  static const KitchlyColors fallback = KitchlyColors(
    background: Color(0xFFF7F4EE),
    surface: Color(0xFFFFFFFF),
    field: Color(0xFFFFFFFF),
    tile: Color(0xFFE7EFE9),
    primary: Color(0xFF2F5D50),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFD9875B),
    text: Color(0xFF1F2A25),
    muted: Color(0xFF6B7570),
    border: Color(0xFFE6E0D6),
    fresh: Color(0xFF4E8A62),
    warning: Color(0xFFC98A2E),
    urgent: Color(0xFFC0543F),
    expired: Color(0xFF9A5A4E),
  );

  @override
  KitchlyColors copyWith({
    Color? background,
    Color? surface,
    Color? field,
    Color? tile,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? text,
    Color? muted,
    Color? border,
    Color? fresh,
    Color? warning,
    Color? urgent,
    Color? expired,
  }) {
    return KitchlyColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      field: field ?? this.field,
      tile: tile ?? this.tile,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      border: border ?? this.border,
      fresh: fresh ?? this.fresh,
      warning: warning ?? this.warning,
      urgent: urgent ?? this.urgent,
      expired: expired ?? this.expired,
    );
  }

  @override
  KitchlyColors lerp(ThemeExtension<KitchlyColors>? other, double t) {
    if (other is! KitchlyColors) return this;
    return KitchlyColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      field: Color.lerp(field, other.field, t)!,
      tile: Color.lerp(tile, other.tile, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      border: Color.lerp(border, other.border, t)!,
      fresh: Color.lerp(fresh, other.fresh, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      urgent: Color.lerp(urgent, other.urgent, t)!,
      expired: Color.lerp(expired, other.expired, t)!,
    );
  }
}

extension KitchlyColorsContext on BuildContext {
  KitchlyColors get kitchly =>
      Theme.of(this).extension<KitchlyColors>() ?? KitchlyColors.fallback;
}

class KitchlyTheme {
  static ThemeData build({required ThemeMode mode, required String palette}) {
    final isDark = mode == ThemeMode.dark;

    late Color background;
    late Color surface;
    late Color field;
    late Color primary;
    late Color accent;
    late Color text;
    late Color muted;
    late Color border;
    late Color placeholder;

    if (palette == 'espresso') {
      background = isDark ? const Color(0xFF1A1410) : const Color(0xFFFAF6F0);
      surface = isDark ? const Color(0xFF251D17) : const Color(0xFFFFFFFF);
      field = isDark ? const Color(0xFF30261F) : const Color(0xFFFFFFFF);
      primary = isDark ? const Color(0xFFD2A88A) : const Color(0xFF5A3B2A);
      accent = isDark ? const Color(0xFFF0B54E) : const Color(0xFFD9962A);
      text = isDark ? const Color(0xFFF2E9DF) : const Color(0xFF2A1E17);
      muted = isDark ? const Color(0xFFA8978A) : const Color(0xFF7C6A5D);
      border = isDark ? const Color(0xFF382C23) : const Color(0xFFEDE3D6);
      placeholder = isDark ? const Color(0xFF3D2E22) : const Color(0xFFEFDCC2);
    } else if (palette == 'charcoal') {
      // Ocean and Coral (keeps the old 'charcoal' ID so saved settings still work)
      background = isDark ? const Color(0xFF11161C) : const Color(0xFFF2F6FA);
      surface = isDark ? const Color(0xFF1A222B) : const Color(0xFFFFFFFF);
      field = isDark ? const Color(0xFF232D38) : const Color(0xFFFFFFFF);
      primary = isDark ? const Color(0xFF8DB8E0) : const Color(0xFF1F4E79);
      accent = isDark ? const Color(0xFFF2957C) : const Color(0xFFE0735A);
      text = isDark ? const Color(0xFFE8EEF4) : const Color(0xFF16222E);
      muted = isDark ? const Color(0xFF97A6B5) : const Color(0xFF627283);
      border = isDark ? const Color(0xFF2C3846) : const Color(0xFFDDE5EE);
      placeholder = isDark ? const Color(0xFF243243) : const Color(0xFFE3ECF5);
    } else {
      // Kitchly Herb (default palette, keeps the existing 'garden' ID)
      // Herb green + terracotta, taken from the Kitchly logo.
      background = isDark ? const Color(0xFF161A18) : const Color(0xFFF7F4EE);
      surface = isDark ? const Color(0xFF212724) : const Color(0xFFFFFFFF);
      field = isDark ? const Color(0xFF2A312D) : const Color(0xFFFFFFFF);
      primary = isDark ? const Color(0xFF8FC1AE) : const Color(0xFF2F5D50);
      accent = isDark ? const Color(0xFFE8A07A) : const Color(0xFFD9875B);
      text = isDark ? const Color(0xFFECEFEA) : const Color(0xFF1F2A25);
      muted = isDark ? const Color(0xFF9AA59F) : const Color(0xFF6B7570);
      border = isDark ? const Color(0xFF333C37) : const Color(0xFFE6E0D6);
      placeholder = isDark ? const Color(0xFF2B3631) : const Color(0xFFE7EFE9);
    }

    final onPrimary = isDark ? const Color(0xFF1B1B18) : Colors.white;

    // Status colors (same for every palette, adjusted for light/dark)
    final fresh = isDark ? const Color(0xFF7CC495) : const Color(0xFF4E8A62);
    final warning = isDark ? const Color(0xFFE5BC5C) : const Color(0xFFC98A2E);
    final urgent = isDark ? const Color(0xFFEF8A72) : const Color(0xFFC0543F);
    final expired = isDark ? const Color(0xFFD69C8F) : const Color(0xFF9A5A4E);

    final kitchlyColors = KitchlyColors(
      background: background,
      surface: surface,
      field: field,
      tile: placeholder,
      primary: primary,
      onPrimary: onPrimary,
      accent: accent,
      text: text,
      muted: muted,
      border: border,
      fresh: fresh,
      warning: warning,
      urgent: urgent,
      expired: expired,
    );

    final scheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: primary,
      onPrimary: onPrimary,
      secondary: accent,
      onSecondary: isDark ? const Color(0xFF21190F) : Colors.white,
      error: urgent,
      onError: Colors.white,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: muted,
      surfaceContainerLowest: surface,
      surfaceContainerLow: surface,
      surfaceContainer: surface,
      surfaceContainerHigh: surface,
      surfaceContainerHighest: field,
      outline: muted.withValues(alpha: 0.5),
      outlineVariant: border,
      inverseSurface: text,
      onInverseSurface: background,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      extensions: [kitchlyColors],
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardColor: surface,
      dividerColor: border,
      fontFamily: 'Roboto',
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: placeholder.withValues(alpha: isDark ? 0.45 : 0.55),
        hintStyle: TextStyle(color: muted),
        labelStyle: TextStyle(color: muted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primary : muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? accent.withValues(alpha: 0.45)
              : border,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: text,
        contentTextStyle: TextStyle(color: background),
        actionTextColor: accent,
      ),
      textTheme: ThemeData(
        brightness: isDark ? Brightness.dark : Brightness.light,
      ).textTheme.apply(bodyColor: text, displayColor: text),
    );
  }
}

class KitchlyApp extends StatefulWidget {
  const KitchlyApp({super.key});

  @override
  State<KitchlyApp> createState() => _KitchlyAppState();
}

class _KitchlyAppState extends State<KitchlyApp> {
  ThemeMode _themeMode = ThemeMode.light;
  String _selectedTheme = 'garden';
  String _displayName = 'Karin';
  bool _notificationsEnabled = true;
  int _reminderDays = 3;
  bool _prefsLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      _themeMode = prefs.getString('kitchly_theme_mode') == 'dark'
          ? ThemeMode.dark
          : ThemeMode.light;
      final savedTheme = prefs.getString('kitchly_color_theme') ?? 'garden';
      _selectedTheme = ['garden', 'espresso', 'charcoal'].contains(savedTheme)
          ? savedTheme
          : 'garden';
      _displayName = prefs.getString('kitchly_display_name') ?? 'Karin';
      _notificationsEnabled =
          prefs.getBool('kitchly_notifications_enabled') ?? true;
      _reminderDays = prefs.getInt('kitchly_reminder_days') ?? 3;
      _prefsLoaded = true;
    });

    // Ask for notification permission once, on first launch.
    final alreadyAsked =
        prefs.getBool('kitchly_notification_permission_asked') ?? false;
    if (_notificationsEnabled && !alreadyAsked) {
      await prefs.setBool('kitchly_notification_permission_asked', true);
      await NotificationService.instance.requestPermission();
    }
  }

  Future<void> _saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<void> _saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _saveInt(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, value);
  }

  void _changeThemeMode(ThemeMode value) {
    setState(() => _themeMode = value);
    _saveString(
      'kitchly_theme_mode',
      value == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  void _changeTheme(String value) {
    setState(() => _selectedTheme = value);
    _saveString('kitchly_color_theme', value);
  }

  void _changeDisplayName(String value) {
    setState(
      () => _displayName = value.trim().isEmpty ? 'Karin' : value.trim(),
    );
    _saveString('kitchly_display_name', _displayName);
  }

  Future<void> _changeNotifications(bool value) async {
    setState(() => _notificationsEnabled = value);
    _saveBool('kitchly_notifications_enabled', value);

    if (!value) return;

    final granted = await NotificationService.instance.requestPermission();
    if (!granted) {
      NotificationService.instance.messengerKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text(
            'Notifications are blocked for Kitchly. Turn them on in your '
            "phone's Settings > Apps > Kitchly > Notifications.",
          ),
        ),
      );
    }
  }

  void _changeReminderDays(int value) {
    setState(() => _reminderDays = value);
    _saveInt('kitchly_reminder_days', value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kitchly',
      scaffoldMessengerKey: NotificationService.instance.messengerKey,
      theme: KitchlyTheme.build(mode: ThemeMode.light, palette: _selectedTheme),
      darkTheme: KitchlyTheme.build(
        mode: ThemeMode.dark,
        palette: _selectedTheme,
      ),
      themeMode: _themeMode,
      // Wait for saved settings so reminders use the right preferences.
      home: !_prefsLoaded
          ? const Scaffold(body: SizedBox.shrink())
          : MainNavigation(
              themeMode: _themeMode,
              selectedTheme: _selectedTheme,
              displayName: _displayName,
              notificationsEnabled: _notificationsEnabled,
              reminderDays: _reminderDays,
              onThemeModeChanged: _changeThemeMode,
              onThemeChanged: _changeTheme,
              onDisplayNameChanged: _changeDisplayName,
              onNotificationsChanged: _changeNotifications,
              onReminderDaysChanged: _changeReminderDays,
            ),
    );
  }
}

// FOOD INVENTORY ITEM MODEL
class FoodInventoryItem {
  final String id;
  final String name;
  final String category;
  final String storage;
  final double quantity;
  final String unit;
  final DateTime expirationDate;

  FoodInventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.storage,
    required this.quantity,
    required this.unit,
    required this.expirationDate,
  });

  FoodInventoryItem copyWith({double? quantity}) {
    return FoodInventoryItem(
      id: id,
      name: name,
      category: category,
      storage: storage,
      quantity: quantity ?? this.quantity,
      unit: unit,
      expirationDate: expirationDate,
    );
  }

  String get status {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final expiryDate = DateTime(
      expirationDate.year,
      expirationDate.month,
      expirationDate.day,
    );

    if (expiryDate.isBefore(todayDate)) return 'Expired';

    final difference = expiryDate.difference(todayDate).inDays;
    if (difference <= 3) return 'Expiring Soon';

    return 'Fresh';
  }

  String get formattedDate {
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

    return '${months[expirationDate.month - 1]} ${expirationDate.day}, ${expirationDate.year}';
  }

  String get formattedQuantity {
    final quantityText = quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toString();

    return '$quantityText $unit';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'storage': storage,
      'quantity': quantity,
      'unit': unit,
      'date_added': DateTime.now().toIso8601String(),
      'expiration_date': expirationDate.toIso8601String(),
    };
  }

  factory FoodInventoryItem.fromMap(Map<String, dynamic> map) {
    return FoodInventoryItem(
      id: map['id'].toString(),
      name: map['name'] as String,
      category: map['category'] as String,
      storage: map['storage'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String,
      expirationDate: DateTime.parse(map['expiration_date'] as String),
    );
  }
}

// MAIN NAVIGATION
class MainNavigation extends StatefulWidget {
  final ThemeMode themeMode;
  final String selectedTheme;
  final String displayName;
  final bool notificationsEnabled;
  final int reminderDays;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<String> onThemeChanged;
  final ValueChanged<String> onDisplayNameChanged;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<int> onReminderDaysChanged;

  const MainNavigation({
    super.key,
    required this.themeMode,
    required this.selectedTheme,
    required this.displayName,
    required this.notificationsEnabled,
    required this.reminderDays,
    required this.onThemeModeChanged,
    required this.onThemeChanged,
    required this.onDisplayNameChanged,
    required this.onNotificationsChanged,
    required this.onReminderDaysChanged,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with WidgetsBindingObserver {
  int selectedIndex = 0;
  Timer? reminderTimer;
  bool hasLoadedOnce = false;
  List<FoodInventoryItem> foodItems = [];
  bool isLoading = true;

  String inventoryStatusFilter = 'All';
  String inventoryStorageFilter = 'All';
  int inventoryNavigationRequest = 0;
  int wasteRefreshRequest = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    NotificationService.instance.openItemRequest.addListener(
      handleNotificationTap,
    );
    loadFoodItems();

    // While the app is open, check every minute for reminders that just
    // became due so the bell badge updates without restarting.
    reminderTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      syncReminders(forceReschedule: false);
    });
  }

  @override
  void didUpdateWidget(covariant MainNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.notificationsEnabled != widget.notificationsEnabled ||
        oldWidget.reminderDays != widget.reminderDays) {
      syncReminders();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      syncReminders();
    }
  }

  @override
  void dispose() {
    reminderTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    NotificationService.instance.openItemRequest.removeListener(
      handleNotificationTap,
    );
    super.dispose();
  }

  // NOTIFICATIONS: keep phone reminders + history in sync with inventory
  Future<void> syncReminders({bool forceReschedule = true}) async {
    if (!hasLoadedOnce) return;

    await NotificationService.instance.sync(
      items: foodItems
          .map(
            (item) => ReminderItem(
              id: item.id,
              name: item.name,
              expirationDate: item.expirationDate,
            ),
          )
          .toList(),
      enabled: widget.notificationsEnabled,
      reminderDays: widget.reminderDays,
      forceReschedule: forceReschedule,
    );
  }

  // NOTIFICATIONS: open the item from a tapped phone notification
  void handleNotificationTap() {
    final itemId = NotificationService.instance.openItemRequest.value;
    if (itemId == null || !hasLoadedOnce) return;

    NotificationService.instance.openItemRequest.value = null;
    openItemFromNotification(itemId);
  }

  void openItemFromNotification(String itemId) {
    // Close any screen on top (e.g. settings) and go back to the main tabs.
    Navigator.of(context).popUntil((route) => route.isFirst);

    FoodInventoryItem? match;
    for (final item in foodItems) {
      if (item.id == itemId) {
        match = item;
        break;
      }
    }

    if (match == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This item is no longer in your inventory.'),
        ),
      );
      return;
    }

    openInventoryWithStatus(match.status);
  }

  // NOTIFICATIONS: open the in-app notification center
  Future<void> openNotifications() async {
    await syncReminders(forceReschedule: false);
    if (!mounted) return;

    final itemId = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const NotificationCenterScreen()),
    );

    if (itemId == null || !mounted) return;
    openItemFromNotification(itemId);
  }

  Future<void> loadFoodItems() async {
    try {
      final records = await DatabaseHelper.instance.getFoodItems();
      final loadedItems = records
          .map((record) => FoodInventoryItem.fromMap(record))
          .toList();

      if (!mounted) return;

      setState(() {
        foodItems = loadedItems;
        isLoading = false;
      });

      final isFirstLoad = !hasLoadedOnce;
      hasLoadedOnce = true;
      await syncReminders();

      // App was opened by tapping a phone notification.
      if (isFirstLoad && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) handleNotificationTap();
        });
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to load inventory: $error')),
      );
    }
  }

  void selectScreen(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  // OPEN INVENTORY WITH A SELECTED STATUS FILTER
  void openInventoryWithStatus(String status) {
    setState(() {
      selectedIndex = 1;
      inventoryStatusFilter = status;
      inventoryStorageFilter = 'All';
      inventoryNavigationRequest++;
    });
  }

  // OPEN INVENTORY WITH A SELECTED STORAGE FILTER (Pantry / Fridge / Freezer)
  void openInventoryWithStorage(String storage) {
    setState(() {
      selectedIndex = 1;
      inventoryStatusFilter = 'All';
      inventoryStorageFilter = storage;
      inventoryNavigationRequest++;
    });
  }

  // ADD FOOD ITEM
  Future<void> openAddFood() async {
    final newItem = await Navigator.push<FoodInventoryItem>(
      context,
      MaterialPageRoute(builder: (context) => const AddFoodScreen()),
    );

    if (newItem == null) return;

    try {
      await DatabaseHelper.instance.insertFood(newItem.toMap());
      await loadFoodItems();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${newItem.name} was added to your inventory.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save food item: $error')),
      );
    }
  }

  // EDIT FOOD ITEM
  Future<void> openEditFood(FoodInventoryItem item) async {
    final updatedItem = await Navigator.push<FoodInventoryItem>(
      context,
      MaterialPageRoute(
        builder: (context) => AddFoodScreen(existingItem: item),
      ),
    );

    if (updatedItem == null) return;

    try {
      await DatabaseHelper.instance.updateFood(
        updatedItem.id,
        updatedItem.toMap(),
      );

      await loadFoodItems();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${updatedItem.name} was updated.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update food item: $error')),
      );
    }
  }

  // DELETE FOOD ITEM
  Future<void> deleteFood(FoodInventoryItem item) async {
    try {
      await DatabaseHelper.instance.deleteFood(item.id);
      await loadFoodItems();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${item.name} was removed from inventory.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete food item: $error')),
      );
    }
  }

  // RECORD FOOD CONSUMPTION
  Future<void> recordConsumption(
    FoodInventoryItem item,
    double amountUsed,
  ) async {
    final remainingQuantity = item.quantity - amountUsed;

    if (remainingQuantity <= 0.000001) {
      await DatabaseHelper.instance.deleteFood(item.id);
    } else {
      final updatedItem = item.copyWith(quantity: remainingQuantity);
      await DatabaseHelper.instance.updateFood(item.id, updatedItem.toMap());
    }
  }

  // MARK AS USED (from the Inventory menu)
  Future<void> markFoodAsUsed(FoodInventoryItem item) async {
    final amountUsed = await showDialog<double>(
      context: context,
      builder: (dialogContext) => ConsumptionDialog(item: item),
    );

    if (amountUsed == null || !mounted) return;

    try {
      await recordConsumption(item, amountUsed);
      await loadFoodItems();

      if (!mounted) return;

      final remaining = item.quantity - amountUsed;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            remaining <= 0.000001
                ? '${item.name} was fully used and removed from inventory.'
                : '${item.name} was updated.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to record consumption: $error')),
      );
    }
  }

  // RECORD AS WASTE (from the Inventory menu)
  Future<void> recordFoodAsWaste(FoodInventoryItem item) async {
    try {
      final inventoryItems = await DatabaseHelper.instance.getFoodItems();
      if (!mounted) return;

      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (dialogContext) => AddWasteDialog(
          inventoryItems: inventoryItems,
          initialItemId: item.id,
        ),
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

      await loadFoodItems();
      if (!mounted) return;

      setState(() => wasteRefreshRequest++);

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

  // OPEN USE FIRST SCREEN
  Future<void> openUseFirst() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            UseFirstScreen(items: foodItems, onConsume: recordConsumption),
      ),
    );

    if (!mounted) return;
    await loadFoodItems();
  }

  // OPEN RECIPE SUGGESTIONS
  void openRecipes() {
    final availableIngredients = foodItems
        .where((item) => item.quantity > 0)
        .map((item) => item.name)
        .toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            RecipeSuggestionsScreen(availableIngredients: availableIngredients),
      ),
    );
  }

  // OPEN INDIVIDUAL RECIPE DETAILS
  void openRecipeDetails(Recipe recipe) {
    final availableIngredients = foodItems
        .where((item) => item.quantity > 0)
        .map((item) => item.name)
        .toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailsScreen(
          recipe: recipe,
          availableIngredients: availableIngredients,
        ),
      ),
    );
  }

  Future<void> openSettings() async {
    final wasteRecords = await DatabaseHelper.instance.getWasteRecords();
    final shoppingItems = await DatabaseHelper.instance.getShoppingItems();

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(
          themeMode: widget.themeMode,
          selectedTheme: widget.selectedTheme,
          displayName: widget.displayName,
          notificationsEnabled: widget.notificationsEnabled,
          reminderDays: widget.reminderDays,
          inventoryCount: foodItems.length,
          wasteCount: wasteRecords.length,
          shoppingCount: shoppingItems.length,
          onThemeModeChanged: widget.onThemeModeChanged,
          onThemeChanged: widget.onThemeChanged,
          onDisplayNameChanged: widget.onDisplayNameChanged,
          onNotificationsChanged: widget.onNotificationsChanged,
          onReminderDaysChanged: widget.onReminderDaysChanged,
          onClearData: clearAllData,
        ),
      ),
    );

    if (!mounted) return;
    await loadFoodItems();
  }

  Future<void> clearAllData() async {
    final db = DatabaseHelper.instance;

    final foods = await db.getFoodItems();
    for (final item in foods) {
      await db.deleteFood(item['id'].toString());
    }

    final wasteRecords = await db.getWasteRecords();
    for (final record in wasteRecords) {
      await db.deleteWasteRecord(record['id'].toString());
    }

    final shoppingItems = await db.getShoppingItems();
    for (final item in shoppingItems) {
      await db.deleteShoppingItem(item['id'].toString());
    }

    await NotificationService.instance.clearHistory();
    await loadFoodItems();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    }

    final screens = [
      HomeDashboard(
        items: foodItems,
        onAddFood: openAddFood,
        onViewUseFirst: openUseFirst,
        onViewRecipes: openRecipes,
        onViewRecipe: openRecipeDetails,
        onViewInventoryStatus: openInventoryWithStatus,
        onViewInventoryStorage: openInventoryWithStorage,
        displayName: widget.displayName,
        onOpenSettings: openSettings,
        onOpenNotifications: openNotifications,
      ),
      InventoryScreen(
        items: foodItems,
        onAddFood: openAddFood,
        onEditFood: openEditFood,
        onDeleteFood: deleteFood,
        onMarkUsed: markFoodAsUsed,
        onRecordWaste: recordFoodAsWaste,
        onViewUseFirst: openUseFirst,
        initialStatus: inventoryStatusFilter,
        initialStorage: inventoryStorageFilter,
        navigationRequest: inventoryNavigationRequest,
      ),
      WasteScreen(
        onWasteChanged: loadFoodItems,
        refreshRequest: wasteRefreshRequest,
      ),
      const shopping.ShoppingScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: screens),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: openAddFood,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        elevation: 3,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 30),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Theme.of(context).colorScheme.surface,
        elevation: 8,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: 'Home',
                index: 0,
              ),
              _navItem(
                icon: Icons.kitchen_outlined,
                selectedIcon: Icons.kitchen,
                label: 'Inventory',
                index: 1,
              ),
              const SizedBox(width: 45),
              _navItem(
                icon: Icons.delete_outline,
                selectedIcon: Icons.delete,
                label: 'Waste',
                index: 2,
              ),
              _navItem(
                icon: Icons.shopping_cart_outlined,
                selectedIcon: Icons.shopping_cart,
                label: 'Shopping',
                index: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
  }) {
    final isSelected = selectedIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => selectScreen(index),
        child: SizedBox(
          height: 65,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? selectedIcon : icon,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurface
                          .withValues(alpha: 0.6),
                size: 23,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// HOME DASHBOARD
class HomeDashboard extends StatelessWidget {
  final List<FoodInventoryItem> items;
  final VoidCallback onAddFood;
  final VoidCallback onViewUseFirst;
  final VoidCallback onViewRecipes;
  final ValueChanged<Recipe> onViewRecipe;
  final ValueChanged<String> onViewInventoryStatus;
  final ValueChanged<String> onViewInventoryStorage;
  final String displayName;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenNotifications;

  const HomeDashboard({
    super.key,
    required this.items,
    required this.onAddFood,
    required this.onViewUseFirst,
    required this.onViewRecipes,
    required this.onViewRecipe,
    required this.onViewInventoryStatus,
    required this.onViewInventoryStorage,
    required this.displayName,
    required this.onOpenSettings,
    required this.onOpenNotifications,
  });

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning, $displayName';
    if (hour < 18) return 'Good afternoon, $displayName';
    return 'Good evening, $displayName';
  }

  String getTodayLabel() {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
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
    final now = DateTime.now();
    return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  int daysUntilExpiration(FoodInventoryItem item) {
    final today = DateTime.now();
    final todayDate = DateTime.utc(today.year, today.month, today.day);
    final expiry = DateTime.utc(
      item.expirationDate.year,
      item.expirationDate.month,
      item.expirationDate.day,
    );

    return expiry.difference(todayDate).inDays;
  }

  bool ingredientIsAvailable(String ingredient) {
    return items.any(
      (item) =>
          item.quantity > 0 &&
          item.name.trim().toLowerCase() == ingredient.trim().toLowerCase(),
    );
  }

  int countAvailableIngredients(Recipe recipe) {
    return recipe.ingredients.where(ingredientIsAvailable).length;
  }

  List<Recipe> getRecommendedRecipes() {
    final availableItems = items.where((item) => item.quantity > 0).toList();

    if (availableItems.isEmpty) return [];

    final recipesWithMatches = sampleRecipes.where((recipe) {
      return countAvailableIngredients(recipe) > 0;
    }).toList();

    recipesWithMatches.sort((a, b) {
      final aCount = countAvailableIngredients(a);
      final bCount = countAvailableIngredients(b);

      final aRatio = aCount / a.ingredients.length;
      final bRatio = bCount / b.ingredients.length;

      final ratioComparison = bRatio.compareTo(aRatio);

      if (ratioComparison != 0) return ratioComparison;

      return bCount.compareTo(aCount);
    });

    return recipesWithMatches.take(2).toList();
  }

  String getRecipeStatus(Recipe recipe) {
    final availableCount = countAvailableIngredients(recipe);
    final missingCount = recipe.ingredients.length - availableCount;

    if (missingCount == 0) return 'Ready to cook';
    if (missingCount <= 2) return 'Almost ready';

    return 'Need more';
  }

  Color getRecipeStatusColor(BuildContext context, Recipe recipe) {
    final kc = context.kitchly;
    final status = getRecipeStatus(recipe);

    if (status == 'Ready to cook') return kc.fresh;
    if (status == 'Almost ready') return kc.warning;

    return kc.muted;
  }

  Widget sectionHeader(
    BuildContext context,
    String title, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final kc = context.kitchly;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kc.text,
              ),
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: kc.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(actionLabel),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expiredCount = items.where((item) => item.status == 'Expired').length;
    final expiringCount = items
        .where((item) => item.status == 'Expiring Soon')
        .length;
    final freshCount = items.where((item) => item.status == 'Fresh').length;

    final attentionItems = items.where((item) {
      final days = daysUntilExpiration(item);
      return days >= 0 && days <= 3;
    }).toList()..sort((a, b) => a.expirationDate.compareTo(b.expirationDate));

    final recommendedRecipes = getRecommendedRecipes();
    final kc = context.kitchly;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    int storageCount(String storage) =>
        items.where((item) => item.storage == storage).length;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER: logo, bell, settings
            Row(
              children: [
                // In dark mode, uses assets/images/kitchly_logo_dark.png if you add one.
                // If that file doesn't exist, the normal logo is tinted light so it stays visible.
                isDark
                    ? Image.asset(
                        'assets/images/kitchly_logo_dark.png',
                        height: 48,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return ColorFiltered(
                            colorFilter: ColorFilter.mode(
                              kc.primary,
                              BlendMode.srcIn,
                            ),
                            child: Image.asset(
                              'assets/images/kitchly_logo.png',
                              height: 48,
                              fit: BoxFit.contain,
                            ),
                          );
                        },
                      )
                    : Image.asset(
                        'assets/images/kitchly_logo.png',
                        height: 48,
                        fit: BoxFit.contain,
                      ),
                const Spacer(),
                ValueListenableBuilder<List<KitchlyNotification>>(
                  valueListenable: NotificationService.instance.history,
                  builder: (context, notifications, _) {
                    final unread = notifications.where((n) => !n.isRead).length;

                    return IconButton(
                      onPressed: onOpenNotifications,
                      tooltip: 'Notifications',
                      icon: Badge(
                        isLabelVisible: unread > 0,
                        backgroundColor: kc.urgent,
                        textColor: kc.onPrimary,
                        label: Text(unread > 99 ? '99+' : '$unread'),
                        child: Icon(
                          unread > 0
                              ? Icons.notifications_active_outlined
                              : Icons.notifications_none,
                          color: kc.text,
                        ),
                      ),
                    );
                  },
                ),
                IconButton(
                  onPressed: onOpenSettings,
                  tooltip: 'Settings',
                  icon: Icon(Icons.settings_outlined, color: kc.text),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // GREETING
            Text(
              getTodayLabel(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.3,
                color: kc.muted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              getGreeting(),
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                height: 1.15,
                color: kc.text,
              ),
            ),
            const SizedBox(height: 22),

            // KITCHEN HEALTH CARD
            _KitchenHealthCard(
              total: items.length,
              fresh: freshCount,
              expiring: expiringCount,
              expired: expiredCount,
              onAddFood: onAddFood,
              onViewStatus: onViewInventoryStatus,
            ),
            const SizedBox(height: 26),

            // STORAGE
            sectionHeader(
              context,
              'Your storage',
              actionLabel: 'Inventory',
              onAction: () => onViewInventoryStatus('All'),
            ),
            Row(
              children: [
                _storageTile(
                  icon: Icons.inventory_2_outlined,
                  label: 'Pantry',
                  count: storageCount('Pantry'),
                  onTap: () => onViewInventoryStorage('Pantry'),
                ),
                const SizedBox(width: 10),
                _storageTile(
                  icon: Icons.kitchen_outlined,
                  label: 'Fridge',
                  count: storageCount('Refrigerator'),
                  onTap: () => onViewInventoryStorage('Refrigerator'),
                ),
                const SizedBox(width: 10),
                _storageTile(
                  icon: Icons.ac_unit_rounded,
                  label: 'Freezer',
                  count: storageCount('Freezer'),
                  onTap: () => onViewInventoryStorage('Freezer'),
                ),
              ],
            ),
            const SizedBox(height: 26),

            // USE FIRST
            sectionHeader(
              context,
              'Use first',
              actionLabel: 'View all',
              onAction: onViewUseFirst,
            ),
            if (attentionItems.isEmpty)
              _useFirstEmptyCard(hasItems: items.isNotEmpty)
            else
              ...attentionItems.take(3).map((item) {
                return _useFirstRow(
                  item: item,
                  daysLeft: daysUntilExpiration(item),
                  onTap: onViewUseFirst,
                );
              }),
            const SizedBox(height: 26),

            // RECIPES
            sectionHeader(
              context,
              'Recipes for you',
              actionLabel: 'See all',
              onAction: onViewRecipes,
            ),
            if (items.where((item) => item.quantity > 0).isEmpty)
              _recipeEmptyState(
                icon: Icons.kitchen_outlined,
                title: 'Your kitchen is waiting.',
                message: 'Add food to your inventory and Kitchly will suggest recipes you can make.',
                buttonText: 'Add Food',
                onPressed: onAddFood,
              )
            else if (recommendedRecipes.isEmpty)
              _recipeEmptyState(
                icon: Icons.restaurant_menu_outlined,
                title: 'No recipe matches yet.',
                message: 'Add more ingredients to your inventory to discover recipes you can prepare.',
                buttonText: 'Browse Recipes',
                onPressed: onViewRecipes,
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < 2; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(
                      child: i < recommendedRecipes.length
                          ? _recipeGridCard(
                              recipe: recommendedRecipes[i],
                              availableCount: countAvailableIngredients(
                                recommendedRecipes[i],
                              ),
                              status: getRecipeStatus(recommendedRecipes[i]),
                              statusColor: getRecipeStatusColor(
                                context,
                                recommendedRecipes[i],
                              ),
                              onTap: () => onViewRecipe(recommendedRecipes[i]),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// KITCHEN HEALTH CARD (top of Home)
class _KitchenHealthCard extends StatelessWidget {
  final int total;
  final int fresh;
  final int expiring;
  final int expired;
  final VoidCallback onAddFood;
  final ValueChanged<String> onViewStatus;

  const _KitchenHealthCard({
    required this.total,
    required this.fresh,
    required this.expiring,
    required this.expired,
    required this.onAddFood,
    required this.onViewStatus,
  });

  @override
  Widget build(BuildContext context) {
    final kc = context.kitchly;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Light mode: solid brand color. Dark mode: a deep tint of it.
    final cardColor = isDark
        ? Color.alphaBlend(kc.primary.withValues(alpha: 0.16), kc.surface)
        : kc.primary;
    final textColor = isDark ? kc.text : kc.onPrimary;
    final mutedColor = textColor.withValues(alpha: 0.75);
    final pillColor = textColor.withValues(alpha: isDark ? 0.07 : 0.13);
    final ringColor = isDark ? kc.primary : kc.accent;
    final expiringColor = isDark ? kc.warning : const Color(0xFFF2C46B);
    final expiredColor = isDark ? kc.urgent : const Color(0xFFF4A38F);

    final progress = total == 0 ? 0.0 : fresh / total;
    final percent = (progress * 100).round();

    Widget statPill(
      String value,
      String label,
      Color valueColor,
      String status,
    ) {
      return Expanded(
        child: Material(
          color: pillColor,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onViewStatus(status),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: valueColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: mutedColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(26),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Soft decorative circle in the corner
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
                  children: [
                    SizedBox(
                      width: 84,
                      height: 84,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 84,
                            height: 84,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 9,
                              strokeCap: StrokeCap.round,
                              backgroundColor: textColor.withValues(
                                alpha: isDark ? 0.12 : 0.18,
                              ),
                              color: ringColor,
                            ),
                          ),
                          Text(
                            total == 0 ? '–' : '$percent%',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'KITCHEN HEALTH',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                              color: mutedColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            total == 0
                                ? 'Your kitchen is empty'
                                : '$fresh of $total ${total == 1 ? 'item is' : 'items are'} fresh',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              height: 1.25,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    statPill('$total', 'Total items', textColor, 'All'),
                    const SizedBox(width: 8),
                    statPill(
                      '$expiring',
                      'Expiring soon',
                      expiringColor,
                      'Expiring Soon',
                    ),
                    const SizedBox(width: 8),
                    statPill('$expired', 'Expired', expiredColor, 'Expired'),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: onAddFood,
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text('Add food'),
                    style: FilledButton.styleFrom(
                      backgroundColor: isDark ? kc.primary : kc.background,
                      foregroundColor: isDark ? kc.onPrimary : kc.primary,
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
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
}

// CATEGORY ICON (Home)
IconData _homeCategoryIcon(String category) {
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
      return Icons.fastfood_outlined;
  }
}

// STORAGE TILE (Pantry / Fridge / Freezer)
Widget _storageTile({
  required IconData icon,
  required String label,
  required int count,
  required VoidCallback onTap,
}) {
  return Expanded(
    child: Builder(
      builder: (context) {
        final kc = context.kitchly;

        return Material(
          color: kc.surface,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: kc.tile,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: kc.primary, size: 20),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: kc.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(label, style: TextStyle(fontSize: 12, color: kc.muted)),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

// USE FIRST ROW CARD
Widget _useFirstRow({
  required FoodInventoryItem item,
  required int daysLeft,
  required VoidCallback onTap,
}) {
  return Builder(
    builder: (context) {
      final kc = context.kitchly;
      final color = daysLeft == 0 ? kc.urgent : kc.warning;
      final badge = daysLeft == 0
          ? 'Today'
          : daysLeft == 1
          ? 'Tomorrow'
          : '$daysLeft days';
      // Fuller bar = closer to expiring
      final fill = (1 - daysLeft / 5).clamp(0.1, 1.0);

      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: kc.surface,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: kc.tile,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          _homeCategoryIcon(item.category),
                          color: kc.primary,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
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
                              '${item.formattedQuantity} · ${item.storage}',
                              style: TextStyle(fontSize: 12, color: kc.muted),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: fill,
                      minHeight: 5,
                      backgroundColor: kc.tile,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

// USE FIRST EMPTY CARD
Widget _useFirstEmptyCard({required bool hasItems}) {
  return Builder(
    builder: (context) {
      final kc = context.kitchly;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        decoration: BoxDecoration(
          color: kc.surface,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: (hasItems ? kc.fresh : kc.primary).withValues(
                  alpha: 0.14,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasItems ? Icons.check_rounded : Icons.kitchen_outlined,
                color: hasItems ? kc.fresh : kc.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasItems ? 'All fresh for now' : 'Nothing to track yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: kc.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hasItems
                        ? "Nothing is close to expiring. We'll let you know when something needs to be used first."
                        : 'Add food and Kitchly will show you what to use first.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: kc.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

String getRecipeImagePath(Recipe recipe) {
  const imagePaths = {
    'Tortang Talong': 'assets/images/tortang_talong.jpg',
    'Kimchi Fried Rice': 'assets/images/kimchi_fried_rice.jpg',
    'Thai Vegetable Omelette': 'assets/images/thai_vegetable_omelette.jpg',
    'Filipino Garlic Fried Rice':
        'assets/images/filipino_garlic_fried_rice.jpg',
    'Chicken Adobo': 'assets/images/chicken_adobo.jpg',
    'Bibimbap': 'assets/images/bibimbap.jpg',
    'Pad Thai': 'assets/images/pad_thai.jpg',
    'Korean Beef Bulgogi Bowl': 'assets/images/korean_beef_bulgogi_bowl.jpg',
    'Turon': 'assets/images/turon.jpg',
    'Korean Vegetable Pancakes': 'assets/images/korean_vegetable_pancakes.jpg',
    'Thai Banana Fritters': 'assets/images/thai_banana_fritters.jpg',
    'Kwek-Kwek': 'assets/images/kwek_kwek.jpg',
    'Sinigang na Baboy': 'assets/images/sinigang_na_baboy.jpg',
    'Dakgalbi': 'assets/images/dakgalbi.jpg',
    'Thai Basil Chicken': 'assets/images/thai_basil_chicken.jpg',
    'Korean Soy Garlic Chicken': 'assets/images/korean_soy_garlic_chicken.jpg',
  };

  return imagePaths[recipe.name] ?? '';
}

// HOME RECIPE CARD (2-column grid)
Widget _recipeGridCard({
  required Recipe recipe,
  required int availableCount,
  required String status,
  required Color statusColor,
  required VoidCallback onTap,
}) {
  return Builder(
    builder: (context) {
      final kc = context.kitchly;
      final total = recipe.ingredients.length;

      return Material(
        color: kc.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 100,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      getRecipeImagePath(recipe),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: kc.tile,
                          child: Icon(
                            Icons.rice_bowl_outlined,
                            color: kc.primary,
                            size: 36,
                          ),
                        );
                      },
                    ),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: kc.surface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 36,
                      child: Text(
                        recipe.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.25,
                          fontWeight: FontWeight.bold,
                          color: kc.text,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${recipe.cookingTime} · ${recipe.cuisine}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: kc.muted),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: LinearProgressIndicator(
                              value: total == 0 ? 0 : availableCount / total,
                              minHeight: 5,
                              backgroundColor: kc.tile,
                              color: statusColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$availableCount/$total',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: kc.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// RECIPE EMPTY STATE
Widget _recipeEmptyState({
  required IconData icon,
  required String title,
  required String message,
  required String buttonText,
  required VoidCallback onPressed,
}) {
  return Builder(
    builder: (context) {
      final kc = context.kitchly;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        decoration: BoxDecoration(
          color: kc.surface,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, size: 38, color: kc.primary),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: kc.text,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, height: 1.5, color: kc.muted),
            ),
            const SizedBox(height: 13),
            OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: kc.primary,
                side: BorderSide(color: kc.primary),
              ),
              child: Text(buttonText),
            ),
          ],
        ),
      );
    },
  );
}

// INVENTORY SCREEN
class InventoryScreen extends StatefulWidget {
  final List<FoodInventoryItem> items;
  final VoidCallback onAddFood;
  final ValueChanged<FoodInventoryItem> onEditFood;
  final ValueChanged<FoodInventoryItem> onDeleteFood;
  final ValueChanged<FoodInventoryItem> onMarkUsed;
  final ValueChanged<FoodInventoryItem> onRecordWaste;
  final VoidCallback onViewUseFirst;
  final String initialStatus;
  final String initialStorage;
  final int navigationRequest;

  const InventoryScreen({
    super.key,
    required this.items,
    required this.onAddFood,
    required this.onEditFood,
    required this.onDeleteFood,
    required this.onMarkUsed,
    required this.onRecordWaste,
    required this.onViewUseFirst,
    required this.initialStatus,
    this.initialStorage = 'All',
    required this.navigationRequest,
  });

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  KitchlyColors get kc => context.kitchly;

  final TextEditingController searchController = TextEditingController();

  String selectedStorage = 'All';
  Set<String> selectedCategories = {};
  String selectedStatus = 'All';
  String sortBy = 'Expiration date';

  static const List<String> storageOptions = [
    'All',
    'Pantry',
    'Refrigerator',
    'Freezer',
  ];

  static const List<String> categoryOptions = [
    'Fruits',
    'Vegetables',
    'Meat',
    'Seafood',
    'Dairy',
    'Grains',
    'Other',
  ];

  static const List<String> statusOptions = [
    'All',
    'Fresh',
    'Expiring Soon',
    'Expired',
  ];

  static const List<String> sortOptions = [
    'Expiration date',
    'Name',
    'Recently added',
  ];

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.initialStatus;
    selectedStorage = widget.initialStorage;
  }

  @override
  void didUpdateWidget(covariant InventoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.navigationRequest != widget.navigationRequest) {
      searchController.clear();
      selectedStorage = widget.initialStorage;
      selectedCategories = {};
      selectedStatus = widget.initialStatus;
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // FILTERING + SORTING
  List<FoodInventoryItem> applyFilters({
    required String storage,
    required Set<String> categories,
    required String status,
    required String sort,
  }) {
    final searchText = searchController.text.trim().toLowerCase();

    final results = widget.items.where((item) {
      final matchesSearch = item.name.toLowerCase().contains(searchText);
      final matchesStorage = storage == 'All' || item.storage == storage;
      final matchesCategory =
          categories.isEmpty || categories.contains(item.category);
      final matchesStatus = status == 'All' || item.status == status;

      return matchesSearch &&
          matchesStorage &&
          matchesCategory &&
          matchesStatus;
    }).toList();

    switch (sort) {
      case 'Name':
        results.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case 'Recently added':
        // Item IDs are created from the time they were added.
        results.sort((a, b) {
          final aId = int.tryParse(a.id) ?? 0;
          final bId = int.tryParse(b.id) ?? 0;
          return bId.compareTo(aId);
        });
        break;
      default:
        results.sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
    }

    return results;
  }

  List<FoodInventoryItem> get filteredItems => applyFilters(
    storage: selectedStorage,
    categories: selectedCategories,
    status: selectedStatus,
    sort: sortBy,
  );

  bool get hasPanelFilters =>
      selectedCategories.isNotEmpty ||
      selectedStatus != 'All' ||
      sortBy != 'Expiration date';

  void clearFilters() {
    setState(() {
      searchController.clear();
      selectedStorage = 'All';
      selectedCategories = {};
      selectedStatus = 'All';
      sortBy = 'Expiration date';
    });
  }

  int daysUntilExpiration(FoodInventoryItem item) {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final expiry = DateTime.utc(
      item.expirationDate.year,
      item.expirationDate.month,
      item.expirationDate.day,
    );
    return expiry.difference(today).inDays;
  }

  String storageLabel(String storage) {
    if (storage == 'Refrigerator') return 'Fridge';
    return storage;
  }

  String statusLabel(String status) {
    if (status == 'Expiring Soon') return 'Expiring soon';
    return status;
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Expired':
        return kc.expired;
      case 'Expiring Soon':
        return kc.warning;
      default:
        return kc.fresh;
    }
  }

  String timeLeftLabel(int days) {
    if (days < 0) {
      final ago = -days;
      return 'Expired $ago ${ago == 1 ? 'day' : 'days'} ago';
    }
    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    if (days < 31) return '$days days left';
    if (days < 365) {
      final months = days ~/ 30;
      return '$months ${months == 1 ? 'month' : 'months'} left';
    }
    final years = days ~/ 365;
    return '$years ${years == 1 ? 'year' : 'years'} left';
  }

  // DELETE CONFIRMATION
  Future<void> confirmDelete(FoodInventoryItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: kc.surface,
          title: Text(
            'Delete Food Item?',
            style: TextStyle(color: kc.text, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to delete ${item.name} from your inventory?',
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
        );
      },
    );

    if (confirmed == true) {
      widget.onDeleteFood(item);
    }
  }

  // FILTER PANEL (bottom sheet)
  Future<void> openFilterSheet() async {
    var tempCategories = Set<String>.from(selectedCategories);
    var tempStatus = selectedStatus;
    var tempSort = sortBy;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kc.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final matchCount = applyFilters(
              storage: selectedStorage,
              categories: tempCategories,
              status: tempStatus,
              sort: tempSort,
            ).length;

            Widget pill({
              required String label,
              required bool selected,
              required VoidCallback onTap,
            }) {
              return Material(
                color: selected ? kc.primary : kc.tile,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: selected ? kc.onPrimary : kc.text,
                      ),
                    ),
                  ),
                ),
              );
            }

            Widget sectionLabel(String text) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: kc.muted,
                  ),
                ),
              );
            }

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: kc.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Filters',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: kc.text,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              tempCategories = {};
                              tempStatus = 'All';
                              tempSort = 'Expiration date';
                            });
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: kc.primary,
                          ),
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    sectionLabel('CATEGORY'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        pill(
                          label: 'All',
                          selected: tempCategories.isEmpty,
                          onTap: () => setSheetState(() => tempCategories = {}),
                        ),
                        ...categoryOptions.map((category) {
                          final selected = tempCategories.contains(category);
                          return pill(
                            label: category,
                            selected: selected,
                            onTap: () {
                              setSheetState(() {
                                if (selected) {
                                  tempCategories.remove(category);
                                } else {
                                  tempCategories.add(category);
                                }
                              });
                            },
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 18),
                    sectionLabel('STATUS'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: statusOptions.map((status) {
                        return pill(
                          label: statusLabel(status),
                          selected: tempStatus == status,
                          onTap: () => setSheetState(() => tempStatus = status),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    sectionLabel('SORT BY'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: sortOptions.map((option) {
                        return pill(
                          label: option,
                          selected: tempSort == option,
                          onTap: () => setSheetState(() => tempSort = option),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: () {
                          setState(() {
                            selectedCategories = tempCategories;
                            selectedStatus = tempStatus;
                            sortBy = tempSort;
                          });
                          Navigator.pop(sheetContext);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: kc.primary,
                          foregroundColor: kc.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        child: Text(
                          'Show $matchCount ${matchCount == 1 ? 'item' : 'items'}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // STORAGE TABS
  Widget storageTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: kc.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: kc.border),
      ),
      child: Row(
        children: storageOptions.map((storage) {
          final selected = selectedStorage == storage;
          final count = storage == 'All'
              ? widget.items.length
              : widget.items.where((item) => item.storage == storage).length;

          return Expanded(
            child: Material(
              color: selected ? kc.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => setState(() => selectedStorage = storage),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text.rich(
                    TextSpan(
                      text: storageLabel(storage),
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.w600,
                      ),
                      children: [
                        TextSpan(
                          text: ' $count',
                          style: const TextStyle(fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: selected ? kc.onPrimary : kc.muted,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // STATUS CHIPS (tap again to clear)
  Widget statusChip(String status, String label) {
    final color = statusColor(status);
    final selected = selectedStatus == status;
    final count = widget.items.where((item) => item.status == status).length;

    return Material(
      color: selected ? color.withValues(alpha: 0.14) : kc.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: selected ? color : kc.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          setState(() => selectedStatus = selected ? 'All' : status);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: kc.text,
                ),
              ),
              const SizedBox(width: 5),
              Text('$count', style: TextStyle(fontSize: 12, color: kc.muted)),
            ],
          ),
        ),
      ),
    );
  }

  // ACTIVE FILTER CHIPS (category / sort), each removable
  Widget activeFilters() {
    final chips = <Widget>[];

    Widget removable(String label, VoidCallback onRemove) {
      return Material(
        color: kc.tile,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onRemove,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 7, 8, 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: kc.text,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.close_rounded, size: 15, color: kc.muted),
              ],
            ),
          ),
        ),
      );
    }

    for (final category in selectedCategories) {
      chips.add(
        removable(category, () {
          setState(() {
            selectedCategories = {...selectedCategories}..remove(category);
          });
        }),
      );
    }

    if (sortBy != 'Expiration date') {
      chips.add(
        removable('Sort: $sortBy', () {
          setState(() => sortBy = 'Expiration date');
        }),
      );
    }

    if (chips.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(spacing: 8, runSpacing: 8, children: chips),
    );
  }

  // "X ITEMS TO USE SOON" BANNER
  Widget useSoonBanner(int count) {
    return Material(
      color: kc.warning.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onViewUseFirst,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: kc.warning.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.access_time_rounded,
                  size: 19,
                  color: kc.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count ${count == 1 ? 'item' : 'items'} to use soon',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: kc.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Open Use First to plan your meals',
                      style: TextStyle(fontSize: 12, color: kc.muted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: kc.warning, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget groupHeader(String label, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: kc.text,
            ),
          ),
          const SizedBox(width: 6),
          Text('$count', style: TextStyle(fontSize: 12, color: kc.muted)),
        ],
      ),
    );
  }

  // ITEM CARD
  Widget foodCard(FoodInventoryItem item) {
    final days = daysUntilExpiration(item);
    final color = item.status == 'Expired'
        ? kc.expired
        : item.status == 'Expiring Soon'
        ? (days == 0 ? kc.urgent : kc.warning)
        : kc.fresh;
    final fill = days < 0 ? 1.0 : (1 - days / 14).clamp(0.05, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: kc.surface,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => widget.onEditFood(item),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: kc.tile,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _homeCategoryIcon(item.category),
                    color: kc.primary,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: kc.text,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${item.category} · ${storageLabel(item.storage)} · ${item.formattedQuantity}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: kc.muted),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: fill,
                                minHeight: 4,
                                backgroundColor: kc.tile,
                                color: color,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            timeLeftLabel(days),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                        ],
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
                    switch (value) {
                      case 'edit':
                        widget.onEditFood(item);
                        break;
                      case 'used':
                        widget.onMarkUsed(item);
                        break;
                      case 'waste':
                        widget.onRecordWaste(item);
                        break;
                      case 'delete':
                        confirmDelete(item);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    menuItem('edit', Icons.edit_outlined, 'Edit', kc.text),
                    menuItem(
                      'used',
                      Icons.check_circle_outline,
                      'Mark as used',
                      kc.text,
                    ),
                    menuItem(
                      'waste',
                      Icons.delete_sweep_outlined,
                      'Record as waste',
                      kc.text,
                    ),
                    menuItem(
                      'delete',
                      Icons.delete_outline,
                      'Delete',
                      kc.urgent,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> menuItem(
    String value,
    IconData icon,
    String label,
    Color color,
  ) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: color, fontSize: 14)),
        ],
      ),
    );
  }

  Widget emptyState({required bool noItemsAtAll}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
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
              noItemsAtAll ? Icons.kitchen_outlined : Icons.search_off_rounded,
              size: 28,
              color: kc.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            noItemsAtAll ? 'Your kitchen is empty' : 'No food items found',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: kc.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            noItemsAtAll
                ? 'Add your groceries to start tracking their expiration dates.'
                : 'Try a different search or clear your filters.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, height: 1.5, color: kc.muted),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: noItemsAtAll ? widget.onAddFood : clearFilters,
            style: OutlinedButton.styleFrom(
              foregroundColor: kc.primary,
              side: BorderSide(color: kc.primary),
            ),
            child: Text(noItemsAtAll ? 'Add food' : 'Clear filters'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = filteredItems;
    final useSoonCount = widget.items.where((item) {
      final days = daysUntilExpiration(item);
      return days >= 0 && days <= 3;
    }).length;

    // Group by status when sorted by expiration date
    final groupByStatus = sortBy == 'Expiration date';
    final listChildren = <Widget>[];

    if (items.isEmpty) {
      listChildren.add(emptyState(noItemsAtAll: widget.items.isEmpty));
    } else if (groupByStatus) {
      for (final status in ['Expired', 'Expiring Soon', 'Fresh']) {
        final group = items.where((item) => item.status == status).toList();
        if (group.isEmpty) continue;
        listChildren.add(
          groupHeader(statusLabel(status), group.length, statusColor(status)),
        );
        listChildren.addAll(group.map(foodCard));
      }
    } else {
      listChildren.addAll(items.map(foodCard));
    }

    return SafeArea(
      child: SingleChildScrollView(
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
                        'Inventory',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: kc.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${items.length} ${items.length == 1 ? 'item' : 'items'} · sorted by ${sortBy.toLowerCase()}',
                        style: TextStyle(fontSize: 13, color: kc.muted),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 48,
                  height: 48,
                  child: FilledButton(
                    onPressed: widget.onAddFood,
                    style: FilledButton.styleFrom(
                      backgroundColor: kc.primary,
                      foregroundColor: kc.onPrimary,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Icon(Icons.add_rounded, size: 24),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // SEARCH + FILTER BUTTON
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onChanged: (_) => setState(() {}),
                    style: TextStyle(fontSize: 14, color: kc.text),
                    decoration: InputDecoration(
                      hintText: 'Search your kitchen',
                      hintStyle: TextStyle(color: kc.muted, fontSize: 14),
                      prefixIcon: Icon(Icons.search_rounded, color: kc.muted),
                      suffixIcon: searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                searchController.clear();
                                setState(() {});
                              },
                              icon: Icon(Icons.close_rounded, color: kc.muted),
                            )
                          : null,
                      filled: true,
                      fillColor: kc.surface,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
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
                  child: Material(
                    color: kc.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(color: kc.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: openFilterSheet,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(Icons.tune_rounded, color: kc.text, size: 21),
                          if (hasPanelFilters)
                            Positioned(
                              top: 11,
                              right: 11,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: kc.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            activeFilters(),
            const SizedBox(height: 14),

            // STORAGE TABS
            storageTabs(),
            const SizedBox(height: 12),

            // STATUS CHIPS
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                statusChip('Fresh', 'Fresh'),
                statusChip('Expiring Soon', 'Expiring'),
                statusChip('Expired', 'Expired'),
              ],
            ),

            if (useSoonCount > 0) ...[
              const SizedBox(height: 14),
              useSoonBanner(useSoonCount),
            ],
            const SizedBox(height: 10),

            // LIST
            ...listChildren,
          ],
        ),
      ),
    );
  }
}

// ADD / EDIT FOOD SCREEN
class AddFoodScreen extends StatefulWidget {
  final FoodInventoryItem? existingItem;

  const AddFoodScreen({super.key, this.existingItem});

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  KitchlyColors get kc => context.kitchly;

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController quantityController;

  String? selectedCategory;
  String selectedStorage = 'Pantry';
  String? selectedUnit;
  DateTime? expirationDate;

  final List<String> categories = [
    'Fruits',
    'Vegetables',
    'Meat',
    'Seafood',
    'Dairy',
    'Grains',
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

  bool get isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();

    final item = widget.existingItem;
    nameController = TextEditingController(text: item?.name ?? '');

    quantityController = TextEditingController(
      text: item == null
          ? ''
          : item.quantity == item.quantity.roundToDouble()
          ? item.quantity.toInt().toString()
          : item.quantity.toString(),
    );

    selectedCategory = item?.category;
    selectedStorage = item?.storage ?? 'Pantry';
    selectedUnit = item?.unit;
    expirationDate = item?.expirationDate;
  }

  @override
  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    super.dispose();
  }

  Future<void> chooseExpirationDate() async {
    final today = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: expirationDate ?? today,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context)
              .copyWith(colorScheme: Theme.of(context).colorScheme),
          child: child!,
        );
      },
    );

    if (pickedDate != null && mounted) {
      setState(() {
        expirationDate = pickedDate;
      });
    }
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

  void saveFoodItem() {
    if (!_formKey.currentState!.validate()) return;

    if (expirationDate == null) {
      _showMessage(context, 'Please select an expiration date.');
      return;
    }

    final quantity = double.tryParse(quantityController.text.trim());
    if (quantity == null || quantity <= 0) return;

    final originalItem = widget.existingItem;

    final newItem = FoodInventoryItem(
      id: originalItem?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: nameController.text.trim(),
      category: selectedCategory!,
      storage: selectedStorage,
      quantity: quantity,
      unit: selectedUnit!,
      expirationDate: expirationDate!,
    );

    Navigator.pop(context, newItem);
  }

  Widget requiredLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          text: label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: kc.text,
          ),
          children: [
            TextSpan(
              text: ' *',
              style: TextStyle(color: kc.urgent),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13, color: kc.muted),
      filled: true,
      fillColor: kc.field,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: kc.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: kc.primary, width: 1.3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: kc.urgent),
      ),
    );
  }

  Widget dropdownField({
    required String label,
    required String hint,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        requiredLabel(label),
        DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          dropdownColor: kc.surface,
          decoration: fieldDecoration(hint),
          hint: Text(hint, style: TextStyle(fontSize: 13, color: kc.muted)),
          items: options.map((option) {
            return DropdownMenuItem<String>(
              value: option,
              child: Text(
                option,
                style: TextStyle(fontSize: 13, color: kc.text),
              ),
            );
          }).toList(),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'This field is required.';
            }
            return null;
          },
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget storageSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        requiredLabel('Storage Location'),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(
              value: 'Pantry',
              label: Text('Pantry'),
              icon: Icon(Icons.inventory_2_outlined, size: 16),
            ),
            ButtonSegment(
              value: 'Refrigerator',
              label: Text('Fridge'),
              icon: Icon(Icons.kitchen_outlined, size: 16),
            ),
            ButtonSegment(
              value: 'Freezer',
              label: Text('Freezer'),
              icon: Icon(Icons.ac_unit, size: 16),
            ),
          ],
          selected: {selectedStorage},
          onSelectionChanged: (selection) {
            setState(() {
              selectedStorage = selection.first;
            });
          },
          showSelectedIcon: false,
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return kc.primary.withValues(alpha: 0.13);
              }
              return kc.field;
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return kc.primary;
              }
              return kc.text;
            }),
            textStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11)),
          ),
        ),
      ],
    );
  }

  Widget expirationDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        requiredLabel('Expiration Date'),
        InkWell(
          onTap: chooseExpirationDate,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              color: kc.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kc.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 19,
                  color: kc.primary,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    expirationDate == null
                        ? 'Select expiration date'
                        : formatDate(expirationDate!),
                    style: TextStyle(
                      fontSize: 13,
                      color: expirationDate == null ? kc.muted : kc.text,
                    ),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down, color: kc.muted),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kc.background,
      appBar: AppBar(
        backgroundColor: kc.background,
        elevation: 0,
        title: Text(
          isEditing ? 'Edit Food Item' : 'Add Food Item',
          style: TextStyle(color: kc.text, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: kc.text),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing
                      ? 'Update the details of your food item.'
                      : 'Add a food item to your kitchen inventory.',
                  style: TextStyle(fontSize: 13, color: kc.muted),
                ),
                const SizedBox(height: 24),
                requiredLabel('Food Name'),
                TextFormField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: fieldDecoration('Enter food name'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'This field is required.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                dropdownField(
                  label: 'Category',
                  hint: 'Select category',
                  value: selectedCategory,
                  options: categories,
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value;
                    });
                  },
                ),
                const SizedBox(height: 20),
                storageSelector(),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          requiredLabel('Quantity'),
                          TextFormField(
                            controller: quantityController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: fieldDecoration('Enter quantity'),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'This field is required.';
                              }

                              final number = double.tryParse(value.trim());

                              if (number == null || number <= 0) {
                                return 'Enter a valid quantity.';
                              }

                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: dropdownField(
                        label: 'Unit',
                        hint: 'Select unit',
                        value: selectedUnit,
                        options: units,
                        onChanged: (value) {
                          setState(() {
                            selectedUnit = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                expirationDateField(),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: saveFoodItem,
                    style: FilledButton.styleFrom(
                      backgroundColor: kc.primary,
                      foregroundColor: kc.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: Text(
                      isEditing ? 'Save Changes' : 'Save Food Item',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kc.text,
                      side: BorderSide(color: kc.muted.withValues(alpha: 0.3)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// USE FIRST SCREEN
class UseFirstScreen extends StatefulWidget {
  final List<FoodInventoryItem> items;
  final Future<void> Function(FoodInventoryItem item, double amountUsed)
  onConsume;

  const UseFirstScreen({
    super.key,
    required this.items,
    required this.onConsume,
  });

  @override
  State<UseFirstScreen> createState() => _UseFirstScreenState();
}

class _UseFirstScreenState extends State<UseFirstScreen> {
  KitchlyColors get kc => context.kitchly;

  late List<FoodInventoryItem> localItems;

  @override
  void initState() {
    super.initState();
    localItems = List<FoodInventoryItem>.from(widget.items);
  }

  int daysUntilExpiration(FoodInventoryItem item) {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final expiry = DateTime(
      item.expirationDate.year,
      item.expirationDate.month,
      item.expirationDate.day,
    );

    return expiry.difference(todayDate).inDays;
  }

  Future<void> showConsumptionDialog(
    BuildContext context,
    FoodInventoryItem item,
  ) async {
    final amountUsed = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return ConsumptionDialog(item: item);
      },
    );

    if (!mounted || amountUsed == null) return;

    final remainingQuantity = item.quantity - amountUsed;

    try {
      await widget.onConsume(item, amountUsed);

      if (!mounted) return;

      setState(() {
        if (remainingQuantity <= 0.000001) {
          localItems.removeWhere((food) => food.id == item.id);
        } else {
          localItems = localItems.map((food) {
            if (food.id == item.id) {
              return food.copyWith(quantity: remainingQuantity);
            }
            return food;
          }).toList();
        }
      });

      ScaffoldMessenger.of(this.context).showSnackBar(
        SnackBar(
          content: Text(
            remainingQuantity <= 0.000001
                ? '${item.name} was fully consumed and removed from active inventory.'
                : '${item.name} was updated. Remaining: '
                      '${remainingQuantity == remainingQuantity.roundToDouble() ? remainingQuantity.toInt() : remainingQuantity} ${item.unit}.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(this.context).showSnackBar(
        SnackBar(content: Text('Unable to record consumption: $error')),
      );
    }
  }

  Widget sectionTitle({
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
    required List<FoodInventoryItem> sectionItems,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: kc.text,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${sectionItems.length}',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(fontSize: 12, color: kc.muted)),
        const SizedBox(height: 12),
        if (sectionItems.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kc.surface,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              'No items in this category.',
              style: TextStyle(fontSize: 12, color: kc.muted),
            ),
          )
        else
          ...sectionItems.map((item) => foodCard(item, color)),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget foodCard(FoodInventoryItem item, Color color) {
    final days = daysUntilExpiration(item);

    String expiryText;
    if (days < 0) {
      expiryText = 'Expired ${days.abs()} days ago';
    } else if (days == 0) {
      expiryText = 'Expires today';
    } else {
      expiryText = 'Expires in $days ${days == 1 ? 'day' : 'days'}';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kc.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.fastfood_outlined, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: kc.text,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.formattedQuantity} · ${item.storage}',
                      style: TextStyle(fontSize: 11, color: kc.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      expiryText,
                      style: TextStyle(
                        fontSize: 11,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => showConsumptionDialog(context, item),
              icon: const Icon(Icons.check_circle_outline, size: 16),
              label: const Text('Mark as Used'),
              style: OutlinedButton.styleFrom(
                foregroundColor: kc.primary,
                side: BorderSide(color: kc.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eatToday = localItems
        .where((item) => daysUntilExpiration(item) == 0)
        .toList();

    final useSoon = localItems.where((item) {
      final days = daysUntilExpiration(item);
      return days >= 1 && days <= 3;
    }).toList();

    final planAhead = localItems
        .where((item) => daysUntilExpiration(item) > 3)
        .toList();

    final expired = localItems
        .where((item) => daysUntilExpiration(item) < 0)
        .toList();

    eatToday.sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
    useSoon.sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
    planAhead.sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
    expired.sort((a, b) => a.expirationDate.compareTo(b.expirationDate));

    return Scaffold(
      backgroundColor: kc.background,
      appBar: AppBar(
        backgroundColor: kc.background,
        elevation: 0,
        title: Text(
          'Use First',
          style: TextStyle(color: kc.text, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: kc.text),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Make the most of your food.',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: kc.text,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Prioritize food based on its expiration date '
                'and keep your remaining quantities updated.',
                style: TextStyle(fontSize: 13, height: 1.5, color: kc.muted),
              ),
              const SizedBox(height: 25),
              sectionTitle(
                title: 'Eat Today',
                subtitle: 'Food items expiring today.',
                color: kc.urgent,
                icon: Icons.priority_high_rounded,
                sectionItems: eatToday,
              ),
              sectionTitle(
                title: 'Use Soon',
                subtitle: 'Food items expiring within 1–3 days.',
                color: kc.warning,
                icon: Icons.access_time_rounded,
                sectionItems: useSoon,
              ),
              sectionTitle(
                title: 'Plan Ahead',
                subtitle: 'Food items that are still fresh.',
                color: kc.fresh,
                icon: Icons.event_available_outlined,
                sectionItems: planAhead,
              ),
              sectionTitle(
                title: 'Expired',
                subtitle: 'Food items past their expiration date.',
                color: kc.expired,
                icon: Icons.warning_amber_rounded,
                sectionItems: expired,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SEPARATE STATEFUL CONSUMPTION DIALOG
class ConsumptionDialog extends StatefulWidget {
  final FoodInventoryItem item;

  const ConsumptionDialog({super.key, required this.item});

  @override
  State<ConsumptionDialog> createState() => _ConsumptionDialogState();
}

class _ConsumptionDialogState extends State<ConsumptionDialog> {
  KitchlyColors get kc => context.kitchly;

  late final TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void saveConsumption() {
    final item = widget.item;
    final value = double.tryParse(controller.text.trim());

    if (value == null || value <= 0 || value > item.quantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Enter an amount greater than 0 and no more than ${item.formattedQuantity}.',
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return AlertDialog(
      backgroundColor: kc.surface,
      title: Text(
        'Mark ${item.name} as Used',
        style: TextStyle(color: kc.text, fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current quantity: ${item.formattedQuantity}',
            style: TextStyle(color: kc.muted),
          ),
          const SizedBox(height: 15),
          Text(
            'How much did you use?',
            style: TextStyle(color: kc.text, fontSize: 13),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: 'Enter amount used',
              suffixText: item.unit,
              filled: true,
              fillColor: kc.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter the amount consumed. Kitchly will calculate what remains.',
            style: TextStyle(fontSize: 11, color: kc.muted),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text('Cancel', style: TextStyle(color: kc.muted)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: kc.primary,
            foregroundColor: kc.onPrimary,
          ),
          onPressed: saveConsumption,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

// OLD SHOPPING SCREEN PLACEHOLDER
// Kept here but no longer used. The actual screen is in shopping_screen.dart.
class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Shopping List',
      subtitle: 'Your grocery shopping list will appear here.',
      icon: Icons.shopping_cart_outlined,
    );
  }
}

// REUSABLE PLACEHOLDER SCREEN
class PlaceholderScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final kc = context.kitchly;

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 65, color: kc.primary),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: kc.text,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: kc.muted),
              ),
              const SizedBox(height: 18),
              Text(
                'This section will be developed in a later stage.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: kc.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SIMPLE MESSAGE
void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
