import 'package:material_ui/material_ui.dart';

import '../models/fire_alert_models.dart';
import '../theme/app_theme.dart';

Future<void> showBroadcastFireAlertSheet({
  required BuildContext context,
  required ValueChanged<FireAlert> onBroadcast,
}) async {
  final titleController = TextEditingController(text: 'Fire Alarm Activated');
  final locationController = TextEditingController(text: 'Floor 2 • West Wing');
  final messageController = TextEditingController(
    text: 'Evacuate immediately via nearest fire stairwell. Do not use elevators.',
  );
  AlertSeverity severity = AlertSeverity.critical;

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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Broadcast Fire Alert',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Send a live fire alert or scheduled drill notice across OfficeExit.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final level in AlertSeverity.values)
                      ChoiceChip(
                        avatar: Icon(level.icon, size: 16, color: level.color),
                        label: Text(level.label),
                        selected: severity == level,
                        onSelected: (_) {
                          setSheetState(() {
                            severity = level;
                            if (level == AlertSeverity.allClear) {
                              titleController.text = 'All Clear — Safe to Re-Enter';
                              messageController.text =
                                  'Building inspection complete. Normal office operations may resume.';
                            } else if (level == AlertSeverity.drill) {
                              titleController.text = 'Fire Evacuation Drill Starting';
                              messageController.text =
                                  'Please follow Floor Wardens to your assigned outdoor assembly zone.';
                            } else if (level == AlertSeverity.warning) {
                              titleController.text = 'Smoke Sensor Advisory';
                              messageController.text =
                                  'Floor Warden verifying sensor alert. Keep stairwells unobstructed.';
                            } else {
                              titleController.text = 'Fire Alarm Activated';
                              messageController.text =
                                  'Evacuate immediately via nearest fire stairwell. Do not use elevators.';
                            }
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Alert headline'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(labelText: 'Location / floor'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: messageController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Instructions'),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: severity.color,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      final title = titleController.text.trim();
                      if (title.isEmpty) return;
                      onBroadcast(
                        FireAlert(
                          id: 'FA-${DateTime.now().millisecondsSinceEpoch % 10000}',
                          title: title,
                          location: locationController.text.trim().isEmpty
                              ? 'All Floors'
                              : locationController.text.trim(),
                          message: messageController.text.trim().isEmpty
                              ? 'Follow posted evacuation routes and instructions.'
                              : messageController.text.trim(),
                          severity: severity,
                          timestamp: 'Just now',
                          acknowledged: severity == AlertSeverity.allClear,
                        ),
                      );
                      Navigator.of(sheetContext).pop();
                    },
                    icon: Icon(severity.icon, size: 18),
                    label: Text('Broadcast ${severity.label}'),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class ActiveFireAlertBanner extends StatelessWidget {
  const ActiveFireAlertBanner({
    super.key,
    required this.alert,
    required this.onAcknowledge,
    this.onViewGuide,
  });

  final FireAlert alert;
  final VoidCallback onAcknowledge;
  final VoidCallback? onViewGuide;

  @override
  Widget build(BuildContext context) {
    final isCritical = alert.severity == AlertSeverity.critical;
    final startColor = isCritical ? const Color(0xFF9F1239) : const Color(0xFFB45309);
    final endColor = isCritical ? const Color(0xFFE11D48) : const Color(0xFFD97706);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [startColor, endColor],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: endColor.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(alert.severity.icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'ACTIVE ${alert.severity.label.toUpperCase()}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            alert.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      alert.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            alert.message,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 12.5,
              height: 1.32,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: onAcknowledge,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: startColor,
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.check_rounded, size: 16),
                label: const Text('Acknowledge', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              if (onViewGuide != null)
                OutlinedButton.icon(
                  onPressed: onViewGuide,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.7)),
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.alt_route_rounded, size: 16),
                  label: const Text('Exit Routes', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class FireAlertsCard extends StatelessWidget {
  const FireAlertsCard({
    super.key,
    required this.alerts,
    required this.onToggleAcknowledge,
    required this.onBroadcast,
  });

  final List<FireAlert> alerts;
  final ValueChanged<String> onToggleAcknowledge;
  final ValueChanged<FireAlert> onBroadcast;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final urgentCount = alerts.where((a) => a.isActiveUrgent).length;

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
                    color: (urgentCount > 0 ? AppTheme.accentRose : AppTheme.accentTeal)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.notifications_active_rounded,
                    color: urgentCount > 0 ? AppTheme.accentRose : AppTheme.accentTeal,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fire Emergency Alerts',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        urgentCount > 0
                            ? '$urgentCount active alert${urgentCount == 1 ? '' : 's'} requiring attention'
                            : 'All active fire alerts acknowledged',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => showBroadcastFireAlertSheet(
                    context: context,
                    onBroadcast: onBroadcast,
                  ),
                  icon: const Icon(Icons.campaign_rounded, size: 17),
                  label: const Text('Alert'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < alerts.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _FireAlertRow(
                alert: alerts[i],
                onToggleAcknowledge: () => onToggleAcknowledge(alerts[i].id),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FireAlertRow extends StatelessWidget {
  const _FireAlertRow({
    required this.alert,
    required this.onToggleAcknowledge,
  });

  final FireAlert alert;
  final VoidCallback onToggleAcknowledge;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final color = alert.severity.color;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: alert.acknowledged ? 0.04 : 0.09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: alert.acknowledged ? 0.16 : 0.34),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(alert.severity.icon, color: color, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  alert.title,
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  alert.severity.label,
                  style: TextStyle(
                    color: color,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            alert.message,
            style: textTheme.bodySmall?.copyWith(height: 1.32),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 13, color: colors.onSurfaceVariant),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${alert.location} • ${alert.timestamp}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
              TextButton.icon(
                onPressed: onToggleAcknowledge,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: alert.acknowledged ? AppTheme.accentTeal : color,
                ),
                icon: Icon(
                  alert.acknowledged ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  size: 16,
                ),
                label: Text(alert.acknowledged ? 'Acknowledged' : 'Acknowledge'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
