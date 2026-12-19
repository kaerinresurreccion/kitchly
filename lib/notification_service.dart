import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

// ONE ENTRY IN THE IN-APP NOTIFICATION HISTORY
class KitchlyNotification {
  final String key; // unique reminder key, used to avoid duplicates
  final String itemId;
  final String itemName;
  final String kind; // 'soon' or 'today'
  final String title;
  final String body;
  final DateTime expirationDate;
  final DateTime createdAt;
  final bool isRead;

  const KitchlyNotification({
    required this.key,
    required this.itemId,
    required this.itemName,
    required this.kind,
    required this.title,
    required this.body,
    required this.expirationDate,
    required this.createdAt,
    required this.isRead,
  });

  KitchlyNotification copyWith({bool? isRead}) {
    return KitchlyNotification(
      key: key,
      itemId: itemId,
      itemName: itemName,
      kind: kind,
      title: title,
      body: body,
      expirationDate: expirationDate,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'item_id': itemId,
      'item_name': itemName,
      'kind': kind,
      'title': title,
      'body': body,
      'expiration_date': expirationDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'is_read': isRead,
    };
  }

  factory KitchlyNotification.fromJson(Map<String, dynamic> json) {
    return KitchlyNotification(
      key: json['key'] as String,
      itemId: json['item_id'] as String,
      itemName: json['item_name'] as String,
      kind: json['kind'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      expirationDate: DateTime.parse(json['expiration_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      isRead: json['is_read'] as bool? ?? false,
    );
  }
}

// THE ONLY INFO THE REMINDER LOGIC NEEDS FROM AN INVENTORY ITEM
class ReminderItem {
  final String id;
  final String name;
  final DateTime expirationDate;

  const ReminderItem({
    required this.id,
    required this.name,
    required this.expirationDate,
  });
}

// ONE PLANNED REMINDER (NOT YET SENT)
class _Reminder {
  final int notificationId;
  final String key;
  final String kind;
  final ReminderItem item;
  final DateTime expiry; // date only
  final DateTime dueTime; // local date + reminder hour

  const _Reminder({
    required this.notificationId,
    required this.key,
    required this.kind,
    required this.item,
    required this.expiry,
    required this.dueTime,
  });
}

// KITCHLY NOTIFICATION SERVICE
// Handles both the Android phone notifications and the in-app history,
// using the same reminder logic for both.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const String _channelId = 'kitchly_expiration_reminders';
  static const String _channelName = 'Expiration reminders';
  static const String _channelDescription =
      'Reminders when your food is about to expire.';

  static const String _historyKey = 'kitchly_notification_history';
  static const String _deliveredKey = 'kitchly_notification_delivered';
  static const String _scheduledKey = 'kitchly_notification_scheduled';

  // Reminders are sent at 9:00 AM local time.
  static const int reminderHour = 9;
  static const int _maxHistory = 200;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // In-app history (newest first). Widgets listen to this for the badge/list.
  final ValueNotifier<List<KitchlyNotification>> history =
      ValueNotifier<List<KitchlyNotification>>([]);

  // Set to an inventory item ID when a notification is tapped.
  final ValueNotifier<String?> openItemRequest = ValueNotifier<String?>(null);

  // Lets the app show snackbars from outside a Scaffold.
  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  bool _initialized = false;
  Future<void> _queue = Future<void>.value();

  int get unreadCount => history.value.where((n) => !n.isRead).length;

  // INITIALIZE (call once in main before runApp)
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    tzdata.initializeTimeZones();

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    try {
      await _plugin.initialize(
        settings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.high,
        ),
      );

      // App was opened by tapping a notification while it was closed.
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp == true) {
        final payload = launchDetails!.notificationResponse?.payload;
        if (payload != null && payload.isNotEmpty) {
          openItemRequest.value = payload;
        }
      }
    } catch (error) {
      debugPrint('Kitchly: notification setup failed: $error');
    }

    await _loadHistory();
  }

  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;

    // Reset first so tapping the same item twice still triggers listeners.
    openItemRequest.value = null;
    openItemRequest.value = payload;
  }

  // PERMISSIONS
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (android == null) return true;

    try {
      final granted = await android.requestNotificationsPermission();
      return granted ?? true;
    } catch (error) {
      debugPrint('Kitchly: permission request failed: $error');
      return false;
    }
  }

  // Number of reminders currently waiting on the phone (for testing/info).
  Future<int> pendingCount() async {
    try {
      final pending = await _plugin.pendingNotificationRequests();
      return pending.length;
    } catch (_) {
      return 0;
    }
  }

  // MAIN REMINDER LOGIC
  // Call whenever the inventory or reminder settings change.
  // It schedules future reminders, cancels old ones, and moves reminders
  // that are now due into the in-app history (without duplicates).
  Future<void> sync({
    required List<ReminderItem> items,
    required bool enabled,
    required int reminderDays,
    bool forceReschedule = true,
  }) {
    _queue = _queue
        .then((_) => _sync(items, enabled, reminderDays, forceReschedule))
        .catchError((Object error) {
          debugPrint('Kitchly: reminder sync failed: $error');
        });
    return _queue;
  }

  Future<void> _sync(
    List<ReminderItem> items,
    bool enabled,
    int reminderDays,
    bool forceReschedule,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final oldScheduled = _readMap(prefs.getString(_scheduledKey));
    final delivered = (prefs.getStringList(_deliveredKey) ?? []).toSet();
    final newScheduled = <String, String>{};
    final handledIds = <String>{};
    final newEntries = <KitchlyNotification>[];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (final item in items) {
      for (final reminder in _remindersFor(item, reminderDays)) {
        final idText = '${reminder.notificationId}';
        final oldKey = oldScheduled[idText];
        handledIds.add(idText);

        // FUTURE REMINDER
        if (reminder.dueTime.isAfter(now)) {
          if (enabled) {
            newScheduled[idText] = reminder.key;
            if (forceReschedule || oldKey != reminder.key) {
              await _schedule(reminder);
            }
          } else if (oldKey != null) {
            await _cancel(reminder.notificationId);
          }
          continue;
        }

        // DUE REMINDER
        // An older reminder with the same ID but a different date is still
        // waiting on the phone (e.g. expiration date was edited) - cancel it.
        if (oldKey != null && oldKey != reminder.key) {
          await _cancel(reminder.notificationId);
        }

        if (delivered.contains(reminder.key)) continue;

        final wasScheduled = oldKey == reminder.key;
        final stillRelevant = reminder.kind == 'today'
            ? reminder.expiry == today
            : reminder.expiry.isAfter(today);

        if (wasScheduled) {
          // Android already showed this one; just record it in history.
          newEntries.add(
            _toHistory(reminder, createdAt: reminder.dueTime, today: today),
          );
          delivered.add(reminder.key);
        } else if (stillRelevant) {
          // Item was added/edited after the reminder time - send it now.
          final entry = _toHistory(reminder, createdAt: now, today: today);
          newEntries.add(entry);
          delivered.add(reminder.key);
          if (enabled) {
            await _showNow(reminder, entry);
          }
        }
      }
    }

    // Cancel reminders for items that were deleted.
    for (final idText in oldScheduled.keys) {
      if (!handledIds.contains(idText)) {
        final id = int.tryParse(idText);
        if (id != null) await _cancel(id);
      }
    }

    // Keep the delivered list small: forget keys for long-gone dates.
    final cutoff = today.subtract(const Duration(days: 30));
    delivered.removeWhere((key) {
      final date = _dateFromKey(key);
      return date != null && date.isBefore(cutoff);
    });

    await prefs.setString(_scheduledKey, jsonEncode(newScheduled));
    await prefs.setStringList(_deliveredKey, delivered.toList());

    if (newEntries.isNotEmpty) {
      final updated = [...newEntries, ...history.value]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      history.value = updated.take(_maxHistory).toList();
      await _saveHistory();
    }
  }

  List<_Reminder> _remindersFor(ReminderItem item, int reminderDays) {
    final e = item.expirationDate;
    final expiry = DateTime(e.year, e.month, e.day);
    final dateText = _dateKey(expiry);
    final baseId = _stableId(item.id);
    final reminders = <_Reminder>[];

    // "Expiring soon" reminder, X days before. Skipped on the expiration
    // day itself, where the "expires today" reminder takes over.
    if (reminderDays > 0) {
      reminders.add(
        _Reminder(
          notificationId: baseId * 2,
          key: '${item.id}|soon|$dateText|$reminderDays',
          kind: 'soon',
          item: item,
          expiry: expiry,
          dueTime: DateTime(
            expiry.year,
            expiry.month,
            expiry.day - reminderDays,
            reminderHour,
          ),
        ),
      );
    }

    // "Expires today" reminder.
    reminders.add(
      _Reminder(
        notificationId: baseId * 2 + 1,
        key: '${item.id}|today|$dateText',
        kind: 'today',
        item: item,
        expiry: expiry,
        dueTime: DateTime(expiry.year, expiry.month, expiry.day, reminderHour),
      ),
    );

    return reminders;
  }

  // MESSAGE TEXT (same text for the phone and the in-app history)
  String _title(_Reminder reminder) {
    final name = reminder.item.name;
    return reminder.kind == 'today'
        ? '$name expires today!'
        : '$name is expiring soon!';
  }

  String _body(_Reminder reminder, int daysLeft) {
    if (reminder.kind == 'today') {
      return "Consider using it now so it doesn't go to waste.";
    }

    final date = formatDate(reminder.expiry);
    if (daysLeft <= 1) {
      return 'Use it by tomorrow. It expires on $date.';
    }
    return 'Use it within $daysLeft days. It expires on $date.';
  }

  KitchlyNotification _toHistory(
    _Reminder reminder, {
    required DateTime createdAt,
    required DateTime today,
  }) {
    final dueDate = DateTime(
      reminder.dueTime.year,
      reminder.dueTime.month,
      reminder.dueTime.day,
    );
    final reference = createdAt == reminder.dueTime ? dueDate : today;
    final daysLeft = _daysBetween(reference, reminder.expiry);

    return KitchlyNotification(
      key: reminder.key,
      itemId: reminder.item.id,
      itemName: reminder.item.name,
      kind: reminder.kind,
      title: _title(reminder),
      body: _body(reminder, daysLeft),
      expirationDate: reminder.expiry,
      createdAt: createdAt,
      isRead: false,
    );
  }

  NotificationDetails _details(String body) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(body),
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  Future<void> _schedule(_Reminder reminder) async {
    final title = _title(reminder);
    final dueDate = DateTime(
      reminder.dueTime.year,
      reminder.dueTime.month,
      reminder.dueTime.day,
    );
    final body = _body(reminder, _daysBetween(dueDate, reminder.expiry));

    try {
      await _plugin.zonedSchedule(
        reminder.notificationId,
        title,
        body,
        // Converts the local 9:00 AM time to an exact moment in time,
        // so the phone's own time zone is respected.
        tz.TZDateTime.from(reminder.dueTime, tz.UTC),
        _details(body),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: reminder.item.id,
      );
    } catch (error) {
      debugPrint('Kitchly: could not schedule reminder: $error');
    }
  }

  Future<void> _showNow(_Reminder reminder, KitchlyNotification entry) async {
    try {
      await _plugin.show(
        reminder.notificationId,
        entry.title,
        entry.body,
        _details(entry.body),
        payload: reminder.item.id,
      );
    } catch (error) {
      debugPrint('Kitchly: could not show notification: $error');
    }
  }

  Future<void> _cancel(int id) async {
    try {
      await _plugin.cancel(id);
    } catch (error) {
      debugPrint('Kitchly: could not cancel reminder: $error');
    }
  }

  // HISTORY ACTIONS
  Future<void> markAsRead(String key) async {
    history.value = history.value
        .map((n) => n.key == key ? n.copyWith(isRead: true) : n)
        .toList();
    await _saveHistory();
  }

  Future<void> markAllAsRead() async {
    history.value = history.value
        .map((n) => n.isRead ? n : n.copyWith(isRead: true))
        .toList();
    await _saveHistory();
  }

  // Clears the in-app list only. Already-sent reminders stay "delivered",
  // so they won't come back after clearing.
  Future<void> clearHistory() async {
    history.value = [];
    await _saveHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_historyKey);
      if (raw == null || raw.isEmpty) return;

      final decoded = jsonDecode(raw) as List<dynamic>;
      final entries =
          decoded
              .map(
                (e) => KitchlyNotification.fromJson(e as Map<String, dynamic>),
              )
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      history.value = entries;
    } catch (error) {
      debugPrint('Kitchly: could not load notification history: $error');
    }
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _historyKey,
      jsonEncode(history.value.map((n) => n.toJson()).toList()),
    );
  }

  // HELPERS
  Map<String, String> _readMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      return {};
    }
  }

  // Same item ID always gives the same number (unlike String.hashCode,
  // which can change between app runs).
  int _stableId(String text) {
    var hash = 0x811C9DC5;
    for (final unit in text.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash & 0x3FFFFFFF;
  }

  int _daysBetween(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  String _dateKey(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  DateTime? _dateFromKey(String key) {
    final parts = key.split('|');
    for (final part in parts) {
      final parsed = DateTime.tryParse(part);
      if (parsed != null && part.length == 10) return parsed;
    }
    return null;
  }

  static String formatDate(DateTime date) {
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

  static String formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}
