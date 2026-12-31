import 'package:material_ui/material_ui.dart';

import '../models/announcement_models.dart';
import '../models/evacuation_models.dart';
import '../models/fire_alert_models.dart';
import '../models/incident_report_models.dart';
import '../theme/app_theme.dart';
import '../widgets/accessibility_support_card.dart';
import '../widgets/assembly_points_section.dart';
import '../widgets/emergency_announcement_panel.dart';
import '../widgets/emergency_contacts_section.dart';
import '../widgets/emergency_history_card.dart';
import '../widgets/emergency_reporting_panel.dart';
import '../widgets/employee_safety_guidelines_card.dart';
import '../widgets/evacuation_prep_card.dart';
import '../widgets/evacuation_procedures_card.dart';
import '../widgets/exit_route_map.dart';
import '../widgets/fire_alerts_panel.dart';
import '../widgets/fire_safety_card.dart';
import '../widgets/first_aid_card.dart';
import '../widgets/safety_awareness_quiz_card.dart';
import '../widgets/safety_training_section.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({
    super.key,
    this.fireAlerts,
    this.onToggleAlertAcknowledge,
    this.onBroadcastAlert,
    this.incidentReports,
    this.onSubmitReport,
    this.onUpdateReportStatus,
    this.onNavigateToMap,
    this.announcements,
    this.onPostAnnouncement,
    this.onToggleAnnouncementPin,
    this.onToggleAnnouncementRead,
  });

  final List<FireAlert>? fireAlerts;
  final ValueChanged<String>? onToggleAlertAcknowledge;
  final ValueChanged<FireAlert>? onBroadcastAlert;
  final List<EmergencyIncidentReport>? incidentReports;
  final SubmitReportCallback? onSubmitReport;
  final void Function(String id, ReportStatus status)? onUpdateReportStatus;
  final VoidCallback? onNavigateToMap;
  final List<EmergencyAnnouncement>? announcements;
  final ValueChanged<EmergencyAnnouncement>? onPostAnnouncement;
  final ValueChanged<String>? onToggleAnnouncementPin;
  final ValueChanged<String>? onToggleAnnouncementRead;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  EmergencyType _selectedType = EmergencyType.fire;
  late List<EvacuationChecklistItem> _checklist;
  late List<FireAlert> _localAlerts;
  late List<EmergencyIncidentReport> _localReports;
  late List<EmergencyAnnouncement> _localAnnouncements;

  @override
  void initState() {
    super.initState();
    _checklist = buildSeedEvacuationChecklist();
    _localAlerts = buildSeedFireAlerts();
    _localReports = buildSeedIncidentReports();
    _localAnnouncements = buildSeedAnnouncements();
  }

  List<EmergencyAnnouncement> get _announcements =>
      widget.announcements ?? _localAnnouncements;

  void _handlePostAnnouncement(EmergencyAnnouncement item) {
    if (widget.onPostAnnouncement != null) {
      widget.onPostAnnouncement!(item);
      _showFeedback('Published: ${item.title}');
      return;
    }
    setState(() => _localAnnouncements = [item, ..._localAnnouncements]);
    _showFeedback('Published: ${item.title}');
  }

  void _handleTogglePin(String id) {
    if (widget.onToggleAnnouncementPin != null) {
      widget.onToggleAnnouncementPin!(id);
      return;
    }
    setState(() {
      _localAnnouncements = _localAnnouncements.map((a) {
        if (a.id != id) return a;
        return a.copyWith(pinned: !a.pinned);
      }).toList();
    });
  }

  void _handleToggleRead(String id) {
    if (widget.onToggleAnnouncementRead != null) {
      widget.onToggleAnnouncementRead!(id);
      return;
    }
    setState(() {
      _localAnnouncements = _localAnnouncements.map((a) {
        if (a.id != id) return a;
        return a.copyWith(read: !a.read);
      }).toList();
    });
  }

  List<FireAlert> get _alerts => widget.fireAlerts ?? _localAlerts;

  List<EmergencyIncidentReport> get _reports =>
      widget.incidentReports ?? _localReports;

  void _handleSubmitReport(
    EmergencyIncidentReport report, {
    required bool broadcastAlert,
  }) {
    if (widget.onSubmitReport != null) {
      widget.onSubmitReport!(report, broadcastAlert: broadcastAlert);
      _showFeedback(
        broadcastAlert
            ? 'Submitted ${report.id} & broadcasted alert.'
            : 'Submitted incident report ${report.id}.',
      );
      return;
    }
    setState(() {
      _localReports = [report, ..._localReports];
    });
    _showFeedback('Submitted incident report ${report.id}.');
  }

  void _handleUpdateReportStatus(String id, ReportStatus status) {
    if (widget.onUpdateReportStatus != null) {
      widget.onUpdateReportStatus!(id, status);
      return;
    }
    setState(() {
      _localReports = _localReports.map((report) {
        if (report.id != id) return report;
        return report.copyWith(status: status);
      }).toList();
    });
  }

  void _handleToggleAlert(String id) {
    if (widget.onToggleAlertAcknowledge != null) {
      widget.onToggleAlertAcknowledge!(id);
      return;
    }
    setState(() {
      _localAlerts = _localAlerts.map((alert) {
        if (alert.id != id) return alert;
        return alert.copyWith(acknowledged: !alert.acknowledged);
      }).toList();
    });
  }

  void _handleBroadcastAlert(FireAlert alert) {
    if (widget.onBroadcastAlert != null) {
      widget.onBroadcastAlert!(alert);
      _showFeedback('Broadcasted: ${alert.title}');
      return;
    }
    setState(() {
      _localAlerts = [alert, ..._localAlerts];
    });
    _showFeedback('Broadcasted: ${alert.title}');
  }

  int get _checkedCount => _checklist.where((item) => item.checked).length;

  double get _checklistProgress =>
      _checklist.isEmpty ? 0 : _checkedCount / _checklist.length;

  void _toggleChecklist(String id) {
    setState(() {
      _checklist = _checklist.map((item) {
        if (item.id != id) return item;
        return item.copyWith(checked: !item.checked);
      }).toList();
    });
  }

  void _resetChecklist() {
    setState(() {
      _checklist = buildSeedEvacuationChecklist();
    });
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                sliver: SliverList.list(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.accentRose,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.emergency_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Emergency Evacuation',
                                style: textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Action steps, assembly points & safety contacts',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _EmergencyAlertBanner(
                      onCallSecurity: () => _showFeedback(
                        'Security Desk alerted: Ext. 1001 (Ground Floor Lobby)',
                      ),
                    ),
                    const SizedBox(height: 18),
                    FireAlertsCard(
                      alerts: _alerts,
                      onToggleAcknowledge: _handleToggleAlert,
                      onBroadcast: _handleBroadcastAlert,
                    ),
                    const SizedBox(height: 18),
                    EmergencyAnnouncementPanel(
                      announcements: _announcements,
                      onPost: _handlePostAnnouncement,
                      onTogglePin: _handleTogglePin,
                      onToggleRead: _handleToggleRead,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Select Scenario',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final type in EmergencyType.values) ...[
                            _ScenarioChip(
                              type: type,
                              selected: _selectedType == type,
                              onTap: () => setState(() => _selectedType = type),
                            ),
                            const SizedBox(width: 10),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: _ScenarioProcedureCard(type: _selectedType),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            flex: 2,
                            child: _ReadinessChecklistCard(
                              items: _checklist,
                              checkedCount: _checkedCount,
                              progress: _checklistProgress,
                              onToggle: _toggleChecklist,
                              onReset: _resetChecklist,
                            ),
                          ),
                        ],
                      )
                    else ...[
                      _ScenarioProcedureCard(type: _selectedType),
                      const SizedBox(height: 18),
                      _ReadinessChecklistCard(
                        items: _checklist,
                        checkedCount: _checkedCount,
                        progress: _checklistProgress,
                        onToggle: _toggleChecklist,
                        onReset: _resetChecklist,
                      ),
                    ],
                    const SizedBox(height: 18),
                    const EvacuationPrepStepsCard(),
                    const SizedBox(height: 18),
                    const EvacuationProceduresCard(),
                    const SizedBox(height: 18),
                    const ExitRouteMapCard(),
                    const SizedBox(height: 18),
                    const FireSafetyInstructionsCard(),
                    const SizedBox(height: 18),
                    const EmployeeSafetyGuidelinesCard(),
                    const SizedBox(height: 18),
                    const FirstAidSafetyCard(),
                    const SizedBox(height: 18),
                    const AccessibilitySupportCard(),
                    const SizedBox(height: 18),
                    const SafetyTrainingSection(),
                    const SizedBox(height: 18),
                    const SafetyAwarenessQuizCard(),
                    const SizedBox(height: 18),
                    EmergencyReportingSection(
                      reports: _reports,
                      onSubmitReport: _handleSubmitReport,
                      onUpdateStatus: _handleUpdateReportStatus,
                    ),
                    const SizedBox(height: 18),
                    const EmergencyHistoryCard(),
                    const SizedBox(height: 22),
                    AssemblyPointsSection(onViewMap: widget.onNavigateToMap),
                    const SizedBox(height: 22),
                    const EmergencyContactsSection(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmergencyAlertBanner extends StatelessWidget {
  const _EmergencyAlertBanner({required this.onCallSecurity});

  final VoidCallback onCallSecurity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF9F1239),
            Color(0xFFE11D48),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE11D48).withValues(alpha: 0.24),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.directions_run_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Stay Calm • Never Use Elevators',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Follow illuminated green EXIT signs to the nearest stairwell and check in outdoors.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 12.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: onCallSecurity,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF9F1239),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Call Desk', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _ScenarioChip extends StatelessWidget {
  const _ScenarioChip({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final EmergencyType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBg = isDark ? const Color(0xFF151C26) : Colors.white;
    final defaultBorder = isDark ? const Color(0xFF243041) : const Color(0xFFE2E8F0);

    return Material(
      color: selected ? type.color : defaultBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? type.color : defaultBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                type.icon,
                size: 18,
                color: selected ? Colors.white : type.color,
              ),
              const SizedBox(width: 8),
              Text(
                type.label,
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScenarioProcedureCard extends StatelessWidget {
  const _ScenarioProcedureCard({required this.type});

  final EmergencyType type;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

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
                    color: type.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(type.icon, color: type.color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${type.label} Response Protocol',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        type.summary,
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < type.steps.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: type.color.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        color: type.color,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        type.steps[i],
                        style: textTheme.bodyMedium?.copyWith(height: 1.38),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: type.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: type.color.withValues(alpha: 0.25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.do_not_disturb_on_rounded, color: type.color, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      type.avoidNote,
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadinessChecklistCard extends StatelessWidget {
  const _ReadinessChecklistCard({
    required this.items,
    required this.checkedCount,
    required this.progress,
    required this.onToggle,
    required this.onReset,
  });

  final List<EvacuationChecklistItem> items;
  final int checkedCount;
  final double progress;
  final ValueChanged<String> onToggle;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Quick Evac Checklist',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                if (checkedCount > 0)
                  TextButton(
                    onPressed: onReset,
                    child: const Text('Reset'),
                  )
                else
                  Text(
                    '$checkedCount/${items.length}',
                    style: textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: colors.surfaceContainerHighest,
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentTeal),
              ),
            ),
            const SizedBox(height: 10),
            for (final item in items)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                value: item.checked,
                activeColor: AppTheme.accentTeal,
                title: Text(
                  item.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    decoration: item.checked ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Text(item.detail),
                onChanged: (_) => onToggle(item.id),
              ),
          ],
        ),
      ),
    );
  }
}
