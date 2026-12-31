import 'package:material_ui/material_ui.dart';

import '../models/incident_report_models.dart';
import '../theme/app_theme.dart';

typedef SubmitReportCallback = void Function(
  EmergencyIncidentReport report, {
  required bool broadcastAlert,
});

Future<void> showSubmitIncidentReportSheet({
  required BuildContext context,
  required SubmitReportCallback onSubmit,
}) async {
  final titleController = TextEditingController();
  final locationController = TextEditingController(text: 'Floor 2 • East Wing');
  final descriptionController = TextEditingController();
  final reporterController = TextEditingController();
  IncidentType type = IncidentType.blockedExit;
  ReportPriority priority = ReportPriority.high;
  bool broadcastAlert = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final isFire = type == IncidentType.fireSmoke;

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
                    'Report Emergency Incident',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Log a hazard, blocked exit, or emergency for immediate safety follow-up.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Incident Type',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in IncidentType.values)
                        ChoiceChip(
                          avatar: Icon(item.icon, size: 16, color: item.color),
                          label: Text(item.label),
                          selected: type == item,
                          onSelected: (_) {
                            setSheetState(() {
                              type = item;
                              if (item == IncidentType.fireSmoke) {
                                priority = ReportPriority.critical;
                                broadcastAlert = true;
                              }
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Priority',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var i = 0; i < ReportPriority.values.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: Center(child: Text(ReportPriority.values[i].label)),
                            selected: priority == ReportPriority.values[i],
                            onSelected: (_) => setSheetState(() => priority = ReportPriority.values[i]),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Incident summary',
                      hintText: 'e.g. Smoke odor near pantry microwave',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(labelText: 'Floor / location'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descriptionController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Details',
                      hintText: 'Describe what you observed and any immediate risk',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: reporterController,
                    decoration: const InputDecoration(
                      labelText: 'Your name (optional)',
                      hintText: 'Leave blank to submit anonymously',
                    ),
                  ),
                  if (isFire || priority == ReportPriority.critical) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: AppTheme.accentRose,
                      title: const Text(
                        'Also broadcast live Fire Alert banner',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                      ),
                      subtitle: const Text('Alerts everyone on the Dashboard immediately.'),
                      value: broadcastAlert,
                      onChanged: (value) => setSheetState(() => broadcastAlert = value),
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: priority.color,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        final title = titleController.text.trim();
                        if (title.isEmpty) return;
                        final report = EmergencyIncidentReport(
                          id: 'INC-${DateTime.now().millisecondsSinceEpoch % 10000}',
                          title: title,
                          type: type,
                          location: locationController.text.trim().isEmpty
                              ? 'Unspecified floor'
                              : locationController.text.trim(),
                          description: descriptionController.text.trim().isEmpty
                              ? 'Reported via OfficeExit Emergency Reporting.'
                              : descriptionController.text.trim(),
                          priority: priority,
                          reporterName: reporterController.text.trim().isEmpty
                              ? 'Anonymous'
                              : reporterController.text.trim(),
                          timestamp: 'Just now',
                          status: ReportStatus.open,
                        );
                        onSubmit(report, broadcastAlert: broadcastAlert);
                        Navigator.of(sheetContext).pop();
                      },
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text('Submit Emergency Report'),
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

class EmergencyReportingSection extends StatefulWidget {
  const EmergencyReportingSection({
    super.key,
    required this.reports,
    required this.onSubmitReport,
    required this.onUpdateStatus,
  });

  final List<EmergencyIncidentReport> reports;
  final SubmitReportCallback onSubmitReport;
  final void Function(String id, ReportStatus status) onUpdateStatus;

  @override
  State<EmergencyReportingSection> createState() =>
      _EmergencyReportingSectionState();
}

class _EmergencyReportingSectionState extends State<EmergencyReportingSection> {
  ReportStatus? _statusFilter;

  List<EmergencyIncidentReport> get _filtered {
    if (_statusFilter == null) return widget.reports;
    return widget.reports.where((r) => r.status == _statusFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final openCount =
        widget.reports.where((r) => r.status != ReportStatus.resolved).length;
    final filtered = _filtered;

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
                    color: AppTheme.accentAmber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.report_problem_rounded,
                    color: AppTheme.accentAmber,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Emergency Reporting System',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        openCount > 0
                            ? '$openCount active incident report${openCount == 1 ? '' : 's'}'
                            : 'No open safety incidents',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => showSubmitIncidentReportSheet(
                    context: context,
                    onSubmit: widget.onSubmitReport,
                  ),
                  icon: const Icon(Icons.add_alert_rounded, size: 17),
                  label: const Text('Report'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: Text('All (${widget.reports.length})'),
                    selected: _statusFilter == null,
                    onSelected: (_) => setState(() => _statusFilter = null),
                  ),
                  const SizedBox(width: 8),
                  for (final status in ReportStatus.values) ...[
                    FilterChip(
                      label: Text(status.label),
                      selected: _statusFilter == status,
                      onSelected: (selected) {
                        setState(() => _statusFilter = selected ? status : null);
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'No incident reports match this filter.',
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              )
            else
              for (var i = 0; i < filtered.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _IncidentReportCard(
                  report: filtered[i],
                  onUpdateStatus: (status) =>
                      widget.onUpdateStatus(filtered[i].id, status),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _IncidentReportCard extends StatelessWidget {
  const _IncidentReportCard({
    required this.report,
    required this.onUpdateStatus,
  });

  final EmergencyIncidentReport report;
  final ValueChanged<ReportStatus> onUpdateStatus;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0E1520) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: report.status == ReportStatus.resolved
              ? (isDark ? const Color(0xFF243041) : const Color(0xFFE2E8F0))
              : report.priority.color.withValues(alpha: 0.34),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: report.type.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(report.type.icon, color: report.type.color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${report.type.label} • ${report.location}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: report.status.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  report.status.label,
                  style: TextStyle(
                    color: report.status.color,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            report.description,
            style: textTheme.bodySmall?.copyWith(height: 1.32),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: report.priority.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  report.priority.label,
                  style: TextStyle(
                    color: report.priority.color,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${report.reporterName} • ${report.timestamp}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
              if (report.status != ReportStatus.resolved)
                TextButton(
                  onPressed: () => onUpdateStatus(
                    report.status == ReportStatus.open
                        ? ReportStatus.investigating
                        : ReportStatus.resolved,
                  ),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    report.status == ReportStatus.open ? 'Start Review' : 'Resolve',
                  ),
                )
              else
                TextButton(
                  onPressed: () => onUpdateStatus(ReportStatus.open),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('Reopen'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
