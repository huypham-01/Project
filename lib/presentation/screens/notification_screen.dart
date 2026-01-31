import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/entities/notification_entity.dart';
import '../../generated/app_localizations.dart';
import '../providers/notification_provider.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => context.read<NotificationProvider>().loadNotifications(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final notifications = provider.notifications;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.notification_title,
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.grey[50],
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () {
                Navigator.of(
                  context,
                  rootNavigator: true,
                ).pushNamed('/profile');
              },
            ),
          ),
        ],
      ),

      // ======================== BODY ========================
      body: provider.isLoading && notifications.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              backgroundColor: Colors.white,
              color: Colors.black26,
              onRefresh: () async {
                await context.read<NotificationProvider>().loadNotifications();
              },
              child: notifications.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.7,
                          child: _buildEmptyState(),
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(12),
                      itemCount: notifications.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final entity = notifications[index];
                        return _NotificationCard(entity: entity);
                      },
                    ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.notification_empty_title,
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
        ],
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                               CARD + LOGIC                                 */
/* -------------------------------------------------------------------------- */

class _NotificationCard extends StatelessWidget {
  final NotificationEntity entity;

  const _NotificationCard({required this.entity});

  @override
  Widget build(BuildContext context) {
    final type = _resolveType(entity.content);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: _buildIcon(type),
        title: Text(
          _resolveTitle(type, context),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(entity.content),
            const SizedBox(height: 4),
            Text(
              _formatTime(entity.receivedAt, context),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        onTap: () {
          // TODO:
          // Navigator.pushNamed(
          //   context,
          //   '/task-detail',
          //   arguments: entity.taskId,
          // );
        },
      ),
    );
  }

  Widget _buildIcon(NotificationType type) {
    IconData icon;
    Color color;

    switch (type) {
      case NotificationType.taskAssigned:
        icon = Icons.person_add;
        color = Colors.blue;
        break;
      case NotificationType.taskCompleted:
        icon = Icons.check_circle;
        color = Colors.green;
        break;
      case NotificationType.commentAdded:
        icon = Icons.comment;
        color = Colors.orange;
        break;
      case NotificationType.system:
        icon = Icons.settings;
        color = Colors.grey;
        break;
    }

    return CircleAvatar(
      backgroundColor: color.withOpacity(0.1),
      child: Icon(icon, color: color),
    );
  }

  NotificationType _resolveType(String content) {
    final text = content.toLowerCase();

    if (text.contains('assign')) {
      return NotificationType.taskAssigned;
    }
    if (text.contains('done') || text.contains('complete')) {
      return NotificationType.taskCompleted;
    }
    if (text.contains('comment')) {
      return NotificationType.commentAdded;
    }
    return NotificationType.system;
  }

  String _resolveTitle(NotificationType type, BuildContext context) {
    final t = AppLocalizations.of(context)!;
    switch (type) {
      case NotificationType.taskAssigned:
        return t.notification_task_assigned;
      case NotificationType.taskCompleted:
        return t.notification_task_completed;
      case NotificationType.commentAdded:
        return t.notification_comment_added;
      case NotificationType.system:
        return t.notification_system;
    }
  }

  String _formatTime(DateTime time, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final diff = DateTime.now().difference(time);

    if (diff.inMinutes < 60) {
      return l10n.time_minutes_ago(diff.inMinutes);
    } else if (diff.inHours < 24) {
      return l10n.time_hours_ago(diff.inHours);
    } else {
      return l10n.time_days_ago(diff.inDays);
    }
  }
}

/* -------------------------------------------------------------------------- */
/*                                   ENUM                                     */
/* -------------------------------------------------------------------------- */

enum NotificationType { taskAssigned, taskCompleted, commentAdded, system }
