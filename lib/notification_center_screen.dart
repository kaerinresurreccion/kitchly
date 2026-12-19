import 'package:flutter/material.dart';

import 'main.dart' show KitchlyColors, KitchlyColorsContext;
import 'notification_service.dart';

// IN-APP NOTIFICATION CENTER
// Returns the tapped item's ID (via Navigator.pop) so the app can open it.
class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  State<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  final service = NotificationService.instance;
  late Future<int> pendingFuture;

  KitchlyColors get kc => context.kitchly;

  @override
  void initState() {
    super.initState();
    pendingFuture = service.pendingCount();
  }

  Future<void> confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: kc.surface,
          title: Text(
            'Clear notifications?',
            style: TextStyle(color: kc.text, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'This removes all notifications from this list. '
            'Upcoming expiration reminders are not affected.',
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
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await service.clearHistory();
    }
  }

  Color kindColor(String kind) => kind == 'today' ? kc.urgent : kc.warning;

  IconData kindIcon(String kind) =>
      kind == 'today' ? Icons.priority_high_rounded : Icons.access_time_rounded;

  String generatedLabel(DateTime time) {
    final now = DateTime.now();
    final isToday =
        time.year == now.year && time.month == now.month && time.day == now.day;
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final isYesterday =
        time.year == yesterday.year &&
        time.month == yesterday.month &&
        time.day == yesterday.day;

    final clock = NotificationService.formatTime(time);
    if (isToday) return 'Today · $clock';
    if (isYesterday) return 'Yesterday · $clock';
    return '${NotificationService.formatDate(time)} · $clock';
  }

  Widget notificationCard(KitchlyNotification n) {
    final color = kindColor(n.kind);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: kc.surface,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () async {
            await service.markAsRead(n.key);
            if (!mounted) return;
            Navigator.pop(context, n.itemId);
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: n.isRead
                    ? Colors.transparent
                    : kc.primary.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(kindIcon(n.kind), color: color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: n.isRead
                              ? FontWeight.w500
                              : FontWeight.bold,
                          color: kc.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        n.body,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: kc.muted,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Icon(Icons.event_outlined, size: 13, color: color),
                          const SizedBox(width: 4),
                          Text(
                            'Expires ${NotificationService.formatDate(n.expirationDate)}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        generatedLabel(n.createdAt),
                        style: TextStyle(fontSize: 10, color: kc.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                if (!n.isRead)
                  Column(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        margin: const EdgeInsets.only(top: 4, bottom: 6),
                        decoration: BoxDecoration(
                          color: kc.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      IconButton(
                        onPressed: () => service.markAsRead(n.key),
                        tooltip: 'Mark as read',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.done_rounded,
                          size: 19,
                          color: kc.muted,
                        ),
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

  Widget emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      decoration: BoxDecoration(
        color: kc.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: kc.tile, shape: BoxShape.circle),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 32,
              color: kc.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            "You're all caught up",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: kc.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Expiration reminders will show up here when your food is about to expire.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, height: 1.5, color: kc.muted),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<KitchlyNotification>>(
      valueListenable: service.history,
      builder: (context, notifications, _) {
        final unread = notifications.where((n) => !n.isRead).length;

        return Scaffold(
          backgroundColor: kc.background,
          appBar: AppBar(
            backgroundColor: kc.background,
            elevation: 0,
            title: Text(
              'Notifications',
              style: TextStyle(color: kc.text, fontWeight: FontWeight.bold),
            ),
            iconTheme: IconThemeData(color: kc.text),
            actions: [
              IconButton(
                onPressed: unread == 0 ? null : service.markAllAsRead,
                tooltip: 'Mark all as read',
                icon: Icon(
                  Icons.done_all_rounded,
                  color: unread == 0
                      ? kc.muted.withValues(alpha: 0.4)
                      : kc.primary,
                ),
              ),
              IconButton(
                onPressed: notifications.isEmpty ? null : confirmClear,
                tooltip: 'Clear notifications',
                icon: Icon(
                  Icons.delete_sweep_outlined,
                  color: notifications.isEmpty
                      ? kc.muted.withValues(alpha: 0.4)
                      : kc.urgent,
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Text(
                  notifications.isEmpty
                      ? 'Reminders about your food will appear here.'
                      : unread == 0
                      ? 'No unread notifications.'
                      : '$unread unread ${unread == 1 ? 'notification' : 'notifications'}',
                  style: TextStyle(fontSize: 13, color: kc.muted),
                ),
                const SizedBox(height: 14),
                if (notifications.isEmpty)
                  emptyState()
                else
                  ...notifications.map(notificationCard),
                const SizedBox(height: 14),
                FutureBuilder<int>(
                  future: pendingFuture,
                  builder: (context, snapshot) {
                    final count = snapshot.data ?? 0;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.schedule_rounded, size: 14, color: kc.muted),
                        const SizedBox(width: 5),
                        Text(
                          count == 0
                              ? 'No upcoming reminders scheduled on this phone'
                              : '$count upcoming ${count == 1 ? 'reminder' : 'reminders'} scheduled on this phone',
                          style: TextStyle(fontSize: 11, color: kc.muted),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
