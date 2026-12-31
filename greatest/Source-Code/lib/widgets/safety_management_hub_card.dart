import 'package:material_ui/material_ui.dart';

import '../models/announcement_models.dart';
import '../models/fire_alert_models.dart';
import '../models/incident_report_models.dart';
import '../theme/app_theme.dart';

class SafetyManagementHubCard extends StatelessWidget {
  const SafetyManagementHubCard({
    super.key,
    required this.fireAlerts,
    required this.incidentReports,
    required this.announcements,
    required this.onOpenChecklists,
    required this.onOpenExitMap,
    required this.onOpenGuide,
  });

  final List<FireAlert> fireAlerts;
  final List<EmergencyIncidentReport> incidentReports;
  final List<EmergencyAnnouncement> announcements;
  final VoidCallback? onOpenChecklists;
  final VoidCallback? onOpenExitMap;
  final VoidCallback? onOpenGuide;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final urgentAlerts = fireAlerts.where((a) => a.isActiveUrgent).length;
    final openReports =
        incidentReports.where((r) => r.status != ReportStatus.resolved).length;
    final unreadNotices = announcements.where((a) => !a.read).length;

    final tiles = [
      (
        label: 'Alerts',
        value: urgentAlerts > 0 ? '$urgentAlerts Active' : 'All Clear',
        icon: Icons.notifications_active_rounded,
        color: urgentAlerts > 0 ? AppTheme.accentRose : AppTheme.accentTeal,
        onTap: onOpenGuide,
      ),
      (
        label: 'Checklists',
        value: 'Safety & Evac',
        icon: Icons.fact_check_rounded,
        color: AppTheme.accentTeal,
        onTap: onOpenChecklists,
      ),
      (
        label: 'Exit Map',
        value: 'Floors 1–3',
        icon: Icons.map_rounded,
        color: AppTheme.seed,
        onTap: onOpenExitMap,
      ),
      (
        label: 'Incidents',
        value: openReports > 0 ? '$openReports Open' : 'Clear',
        icon: Icons.report_problem_rounded,
        color: openReports > 0 ? AppTheme.accentAmber : AppTheme.accentTeal,
        onTap: onOpenGuide,
      ),
      (
        label: 'Bulletins',
        value: unreadNotices > 0 ? '$unreadNotices New' : 'Caught up',
        icon: Icons.campaign_rounded,
        color: AppTheme.accentIndigo,
        onTap: onOpenGuide,
      ),
      (
        label: 'Guide & Quiz',
        value: 'Training • FAQ',
        icon: Icons.school_rounded,
        color: const Color(0xFF0284C7),
        onTap: onOpenGuide,
      ),
    ];

    return Card(
      margin: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 680 ? 3 : 2;
          return Padding(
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
                        color: colors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.shield_rounded,
                        color: colors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Office Safety Management Hub',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Unified live command center across every safety module',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                GridView.builder(
                  itemCount: tiles.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    mainAxisExtent: 82,
                  ),
                  itemBuilder: (context, index) {
                    final tile = tiles[index];
                    return Material(
                      color: tile.color.withValues(alpha: 0.08),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: tile.color.withValues(alpha: 0.24)),
                      ),
                      child: InkWell(
                        onTap: tile.onTap,
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: tile.color.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(tile.icon, color: tile.color, size: 18),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tile.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelLarge?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      tile.value,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: tile.color,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
