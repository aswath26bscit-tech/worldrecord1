import 'package:material_ui/material_ui.dart';

import '../models/announcement_models.dart';
import '../theme/app_theme.dart';

Future<void> showPostAnnouncementSheet({
  required BuildContext context,
  required ValueChanged<EmergencyAnnouncement> onPost,
}) async {
  final titleController = TextEditingController();
  final bodyController = TextEditingController();
  final authorController = TextEditingController(text: 'Safety Control Desk');
  AnnouncementCategory category = AnnouncementCategory.urgent;
  bool pinned = true;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              MediaQuery.of(sheetContext).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Post Emergency Announcement',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Publish a safety bulletin visible across OfficeExit.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final cat in AnnouncementCategory.values)
                        ChoiceChip(
                          avatar: Icon(cat.icon, size: 16, color: cat.color),
                          label: Text(cat.label),
                          selected: category == cat,
                          onSelected: (_) => setSheetState(() => category = cat),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Headline',
                      hintText: 'e.g. Assembly Zone B gate open for drill',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: bodyController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Announcement details',
                      hintText: 'Write clear instructions for staff and visitors',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: authorController,
                    decoration: const InputDecoration(labelText: 'Published by'),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: category.color,
                    title: const Text(
                      'Pin to top of announcements',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                    value: pinned,
                    onChanged: (value) => setSheetState(() => pinned = value),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: category.color,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        final title = titleController.text.trim();
                        if (title.isEmpty) return;
                        onPost(
                          EmergencyAnnouncement(
                            id: 'AN-${DateTime.now().millisecondsSinceEpoch % 10000}',
                            title: title,
                            body: bodyController.text.trim().isEmpty
                                ? 'Follow Floor Warden guidance and posted safety signs.'
                                : bodyController.text.trim(),
                            author: authorController.text.trim().isEmpty
                                ? 'Safety Control Desk'
                                : authorController.text.trim(),
                            timestamp: 'Just now',
                            category: category,
                            pinned: pinned,
                            read: false,
                          ),
                        );
                        Navigator.of(sheetContext).pop();
                      },
                      icon: const Icon(Icons.campaign_rounded, size: 18),
                      label: const Text('Publish Announcement'),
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

class EmergencyAnnouncementPanel extends StatefulWidget {
  const EmergencyAnnouncementPanel({
    super.key,
    required this.announcements,
    required this.onPost,
    required this.onTogglePin,
    required this.onToggleRead,
    this.compact = false,
  });

  final List<EmergencyAnnouncement> announcements;
  final ValueChanged<EmergencyAnnouncement> onPost;
  final ValueChanged<String> onTogglePin;
  final ValueChanged<String> onToggleRead;
  final bool compact;

  @override
  State<EmergencyAnnouncementPanel> createState() =>
      _EmergencyAnnouncementPanelState();
}

class _EmergencyAnnouncementPanelState
    extends State<EmergencyAnnouncementPanel> {
  AnnouncementCategory? _filter;

  List<EmergencyAnnouncement> get _visible {
    final base = _filter == null
        ? List<EmergencyAnnouncement>.from(widget.announcements)
        : widget.announcements.where((a) => a.category == _filter).toList();
    base.sort((a, b) {
      if (a.pinned == b.pinned) return 0;
      return a.pinned ? -1 : 1;
    });
    if (widget.compact) {
      return base.take(2).toList();
    }
    return base;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final unreadCount = widget.announcements.where((a) => !a.read).length;
    final items = _visible;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.accentIndigo.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.campaign_rounded,
                    color: AppTheme.accentIndigo,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Emergency Announcements',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          if (unreadCount > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.accentRose,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$unreadCount new',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        'Pinned bulletins, drill notices & all-clear updates',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => showPostAnnouncementSheet(
                    context: context,
                    onPost: widget.onPost,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: const Text('Post'),
                ),
              ],
            ),
            if (!widget.compact) ...[
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: _filter == null,
                      onSelected: (_) => setState(() => _filter = null),
                    ),
                    const SizedBox(width: 8),
                    for (final cat in AnnouncementCategory.values) ...[
                      FilterChip(
                        label: Text(cat.label),
                        selected: _filter == cat,
                        onSelected: (selected) {
                          setState(() => _filter = selected ? cat : null);
                        },
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'No announcements in this category.',
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              )
            else
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _AnnouncementTile(
                  announcement: items[i],
                  onTogglePin: () => widget.onTogglePin(items[i].id),
                  onToggleRead: () => widget.onToggleRead(items[i].id),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _AnnouncementTile extends StatelessWidget {
  const _AnnouncementTile({
    required this.announcement,
    required this.onTogglePin,
    required this.onToggleRead,
  });

  final EmergencyAnnouncement announcement;
  final VoidCallback onTogglePin;
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final color = announcement.category.color;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: announcement.pinned
            ? color.withValues(alpha: 0.08)
            : (isDark ? const Color(0xFF0E1520) : const Color(0xFFF8FAFC)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: announcement.pinned
              ? color.withValues(alpha: 0.42)
              : (isDark ? const Color(0xFF243041) : const Color(0xFFE2E8F0)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(announcement.category.icon, color: color, size: 17),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  announcement.title,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: announcement.read ? FontWeight.w700 : FontWeight.w800,
                  ),
                ),
              ),
              if (announcement.pinned)
                Icon(Icons.push_pin_rounded, size: 16, color: color),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            announcement.body,
            style: textTheme.bodySmall?.copyWith(height: 1.34),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${announcement.author} • ${announcement.timestamp}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: announcement.pinned ? 'Unpin' : 'Pin',
                onPressed: onTogglePin,
                icon: Icon(
                  announcement.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                  size: 16,
                  color: announcement.pinned ? color : colors.onSurfaceVariant,
                ),
              ),
              TextButton(
                onPressed: onToggleRead,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: announcement.read ? AppTheme.accentTeal : color,
                ),
                child: Text(announcement.read ? 'Read' : 'Mark read'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
