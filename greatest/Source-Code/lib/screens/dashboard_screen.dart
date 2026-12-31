import 'package:material_ui/material_ui.dart';

import '../models/announcement_models.dart';
import '../models/exit_models.dart';
import '../models/fire_alert_models.dart';
import '../models/incident_report_models.dart';
import '../theme/app_theme.dart';
import '../widgets/emergency_announcement_panel.dart';
import '../widgets/emergency_contacts_section.dart';
import '../widgets/emergency_reporting_panel.dart';
import '../widgets/employee_evacuation_status_card.dart';
import '../widgets/evacuation_progress_tracker_card.dart';
import '../widgets/fire_alerts_panel.dart';
import '../widgets/office_exit_widgets.dart';
import '../widgets/safety_management_hub_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
    this.onNavigateToChecklist,
    this.onNavigateToMap,
    this.onNavigateToGuide,
    this.fireAlerts = const [],
    this.onToggleAlertAcknowledge,
    this.onBroadcastAlert,
    this.incidentReports = const [],
    this.onSubmitReport,
    this.announcements = const [],
    this.onPostAnnouncement,
    this.onToggleAnnouncementPin,
    this.onToggleAnnouncementRead,
  });

  final VoidCallback onToggleTheme;
  final bool isDarkMode;
  final VoidCallback? onNavigateToChecklist;
  final VoidCallback? onNavigateToMap;
  final VoidCallback? onNavigateToGuide;
  final List<FireAlert> fireAlerts;
  final ValueChanged<String>? onToggleAlertAcknowledge;
  final ValueChanged<FireAlert>? onBroadcastAlert;
  final List<EmergencyIncidentReport> incidentReports;
  final SubmitReportCallback? onSubmitReport;
  final List<EmergencyAnnouncement> announcements;
  final ValueChanged<EmergencyAnnouncement>? onPostAnnouncement;
  final ValueChanged<String>? onToggleAnnouncementPin;
  final ValueChanged<String>? onToggleAnnouncementRead;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late List<ExitRecord> _records;
  final TextEditingController _searchController = TextEditingController();
  ExitStatus? _selectedStatus;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _records = buildSeedExitRecords();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExitRecord> get _filteredRecords {
    final query = _searchQuery.trim().toLowerCase();
    return _records.where((record) {
      final matchesStatus = _selectedStatus == null || record.status == _selectedStatus;
      final matchesQuery = query.isEmpty ||
          record.employeeName.toLowerCase().contains(query) ||
          record.role.toLowerCase().contains(query) ||
          record.department.toLowerCase().contains(query) ||
          record.id.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  double get _overallClearanceRate {
    var total = 0;
    var done = 0;
    for (final r in _records) {
      total += r.totalTasks;
      done += r.completedTasks;
    }
    return total == 0 ? 1.0 : done / total;
  }

  int get _activeCount => _records.where((r) => r.status != ExitStatus.cleared).length;

  int get _clearedCount => _records.where((r) => r.status == ExitStatus.cleared).length;

  int get _atRiskCount => _records.where((r) => r.status == ExitStatus.atRisk).length;

  int get _totalAssetsDue => _records.fold(0, (sum, r) => sum + r.assetsPending);

  void _toggleChecklistItem(String recordId, String itemId) {
    setState(() {
      _records = _records.map((record) {
        if (record.id != recordId) return record;
        final updatedChecklist = record.checklist.map((item) {
          if (item.id != itemId) return item;
          return item.copyWith(completed: !item.completed);
        }).toList();
        return record.copyWith(checklist: updatedChecklist);
      }).toList();
    });
  }

  void _showExitDetailSheet(ExitRecord initialRecord) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final record = _records.firstWhere((r) => r.id == initialRecord.id);
            final status = record.status;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: status.color.withValues(alpha: 0.14),
                          child: Text(
                            record.initials,
                            style: TextStyle(
                              color: status.color,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                record.employeeName,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                '${record.role} • ${record.department} • ${record.id}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        StatusPill(status: status),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: record.progress,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(999),
                      valueColor: AlwaysStoppedAnimation<Color>(status.color),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${record.completedTasks} of ${record.totalTasks} clearance steps completed • LWD ${record.lastWorkingDay}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 16),
                    for (final item in record.checklist)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: item.completed,
                        activeColor: AppTheme.accentTeal,
                        title: Text(
                          item.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            decoration: item.completed ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        subtitle: Text('Owner: ${item.owner}'),
                        onChanged: (_) {
                          _toggleChecklistItem(record.id, item.id);
                          setSheetState(() {});
                        },
                      ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: const Text('Done'),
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

  void _showNewExitDialog() {
    final nameController = TextEditingController();
    final roleController = TextEditingController();
    final deptController = TextEditingController(text: 'Engineering');
    final lwdController = TextEditingController(text: 'Jan 20');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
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
                'Initiate Office Exit',
                style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Add a new offboarding record with standard clearance tasks.',
                style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                      color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Employee name', hintText: 'e.g. Priya Verma'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: roleController,
                decoration: const InputDecoration(labelText: 'Role', hintText: 'e.g. Frontend Developer'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: deptController,
                      decoration: const InputDecoration(labelText: 'Department'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: lwdController,
                      decoration: const InputDecoration(labelText: 'Last working day'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final role = roleController.text.trim();
                    if (name.isEmpty) {
                      return;
                    }
                    final nextId = 'EX-${1042 + _records.length}';
                    setState(() {
                      _records = [
                        ExitRecord(
                          id: nextId,
                          employeeName: name,
                          role: role.isEmpty ? 'Team Member' : role,
                          department: deptController.text.trim().isEmpty ? 'General' : deptController.text.trim(),
                          lastWorkingDay: lwdController.text.trim().isEmpty ? 'TBD' : lwdController.text.trim(),
                          exitType: 'Resignation',
                          assetsPending: 1,
                          flaggedRisk: false,
                          checklist: const [
                            ExitChecklistItem(id: '1', title: 'Handover documentation', owner: 'Manager'),
                            ExitChecklistItem(id: '2', title: 'Revoke SSO & email access', owner: 'IT Ops'),
                            ExitChecklistItem(id: '3', title: 'Return laptop & badge', owner: 'Facilities'),
                            ExitChecklistItem(id: '4', title: 'Exit interview & settlement', owner: 'People Ops'),
                          ],
                        ),
                        ..._records,
                      ];
                    });
                    Navigator.of(sheetContext).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Created exit request $nextId for $name')),
                    );
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Create Exit Request'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showQuickActionFeedback(String message) {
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
    final filtered = _filteredRecords;
    final activeUrgentAlert = widget.fireAlerts.cast<FireAlert?>().firstWhere(
          (alert) => alert != null && alert.isActiveUrgent,
          orElse: () => null,
        );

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
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.exit_to_app_rounded, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'OfficeExit',
                                style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                'Offboarding & Clearance Dashboard',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: widget.isDarkMode ? 'Switch to light mode' : 'Switch to dark mode',
                          onPressed: widget.onToggleTheme,
                          icon: Icon(widget.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (activeUrgentAlert != null) ...[
                      ActiveFireAlertBanner(
                        alert: activeUrgentAlert,
                        onAcknowledge: () {
                          widget.onToggleAlertAcknowledge?.call(activeUrgentAlert.id);
                          _showQuickActionFeedback('Alert ${activeUrgentAlert.id} acknowledged.');
                        },
                        onViewGuide: widget.onNavigateToGuide,
                      ),
                      const SizedBox(height: 16),
                    ],
                    HeroClearanceBanner(
                      clearanceRate: _overallClearanceRate,
                      activeCount: _activeCount,
                      atRiskCount: _atRiskCount,
                      onNewExit: _showNewExitDialog,
                    ),
                    const SizedBox(height: 20),
                    SafetyManagementHubCard(
                      fireAlerts: widget.fireAlerts,
                      incidentReports: widget.incidentReports,
                      announcements: widget.announcements,
                      onOpenChecklists: widget.onNavigateToChecklist,
                      onOpenExitMap: widget.onNavigateToMap,
                      onOpenGuide: widget.onNavigateToGuide,
                    ),
                    const SizedBox(height: 20),
                    GridView.count(
                      crossAxisCount: isWide ? 4 : 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: isWide ? 1.45 : 1.32,
                      children: [
                        MetricKpiCard(
                          label: 'Active Exits',
                          value: '$_activeCount',
                          subtitle: 'Open',
                          icon: Icons.groups_rounded,
                          accentColor: AppTheme.seed,
                        ),
                        MetricKpiCard(
                          label: 'Cleared',
                          value: '$_clearedCount',
                          subtitle: '${(_overallClearanceRate * 100).round()}% avg',
                          icon: Icons.verified_rounded,
                          accentColor: AppTheme.accentTeal,
                        ),
                        MetricKpiCard(
                          label: 'Assets Due',
                          value: '$_totalAssetsDue',
                          subtitle: 'Hardware',
                          icon: Icons.laptop_mac_rounded,
                          accentColor: AppTheme.accentAmber,
                        ),
                        MetricKpiCard(
                          label: 'At Risk',
                          value: '$_atRiskCount',
                          subtitle: 'Priority',
                          icon: Icons.warning_amber_rounded,
                          accentColor: AppTheme.accentRose,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          QuickActionChipButton(
                            icon: Icons.add_circle_outline_rounded,
                            label: 'Add Exit',
                            color: AppTheme.seed,
                            onTap: _showNewExitDialog,
                          ),
                          const SizedBox(width: 10),
                          QuickActionChipButton(
                            icon: Icons.fact_check_outlined,
                            label: 'Checklists',
                            color: AppTheme.accentTeal,
                            onTap: widget.onNavigateToChecklist ??
                                () => _showQuickActionFeedback('Open any exit row below to update checklist tasks.'),
                          ),
                          const SizedBox(width: 10),
                          QuickActionChipButton(
                            icon: Icons.inventory_2_outlined,
                            label: 'Asset Audit',
                            color: AppTheme.accentAmber,
                            onTap: () => _showQuickActionFeedback('$_totalAssetsDue hardware item(s) pending return.'),
                          ),
                          const SizedBox(width: 10),
                          QuickActionChipButton(
                            icon: Icons.download_rounded,
                            label: 'Export Summary',
                            color: AppTheme.accentIndigo,
                            onTap: () => _showQuickActionFeedback('Summary prepared for ${_records.length} exit records.'),
                          ),
                          const SizedBox(width: 10),
                          QuickActionChipButton(
                            icon: Icons.emergency_rounded,
                            label: 'Evac Guide',
                            color: AppTheme.accentRose,
                            onTap: widget.onNavigateToGuide ??
                                () => _showQuickActionFeedback('Open the Guide tab for emergency evacuation steps.'),
                          ),
                          const SizedBox(width: 10),
                          QuickActionChipButton(
                            icon: Icons.notifications_active_rounded,
                            label: 'Fire Alert',
                            color: AppTheme.accentAmber,
                            onTap: () {
                              final callback = widget.onBroadcastAlert;
                              if (callback == null) {
                                _showQuickActionFeedback('Open Guide tab to view fire alerts.');
                                return;
                              }
                              showBroadcastFireAlertSheet(
                                context: context,
                                onBroadcast: (alert) {
                                  callback(alert);
                                  _showQuickActionFeedback('Broadcasted: ${alert.title}');
                                },
                              );
                            },
                          ),
                          const SizedBox(width: 10),
                          QuickActionChipButton(
                            icon: Icons.add_alert_rounded,
                            label: 'Report Issue',
                            color: AppTheme.accentRose,
                            onTap: () {
                              final callback = widget.onSubmitReport;
                              if (callback == null) {
                                _showQuickActionFeedback('Open Guide tab to submit an incident report.');
                                return;
                              }
                              showSubmitIncidentReportSheet(
                                context: context,
                                onSubmit: (report, {required broadcastAlert}) {
                                  callback(report, broadcastAlert: broadcastAlert);
                                  _showQuickActionFeedback(
                                    broadcastAlert
                                        ? 'Submitted ${report.id} & broadcasted alert.'
                                        : 'Submitted incident report ${report.id}.',
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    if (widget.announcements.isNotEmpty) ...[
                      EmergencyAnnouncementPanel(
                        compact: true,
                        announcements: widget.announcements,
                        onPost: (item) {
                          widget.onPostAnnouncement?.call(item);
                          _showQuickActionFeedback('Published: ${item.title}');
                        },
                        onTogglePin: (id) => widget.onToggleAnnouncementPin?.call(id),
                        onToggleRead: (id) => widget.onToggleAnnouncementRead?.call(id),
                      ),
                      const SizedBox(height: 20),
                    ],
                    const EmployeeEvacuationStatusCard(),
                    const SizedBox(height: 20),
                    const EvacuationProgressTrackerCard(),
                    const SizedBox(height: 20),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: _buildExitsSection(context, filtered)),
                          const SizedBox(width: 18),
                          Expanded(
                            flex: 2,
                            child: Column(
                              children: [
                                DepartmentBreakdownCard(records: _records),
                                const SizedBox(height: 18),
                                EmergencyContactsSection(
                                  compact: true,
                                  onViewAll: widget.onNavigateToGuide,
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    else ...[
                      DepartmentBreakdownCard(records: _records),
                      const SizedBox(height: 20),
                      EmergencyContactsSection(
                        compact: true,
                        onViewAll: widget.onNavigateToGuide,
                      ),
                      const SizedBox(height: 22),
                      _buildExitsSection(context, filtered),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildExitsSection(BuildContext context, List<ExitRecord> filtered) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Recent Exit Requests',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            Text(
              '${filtered.length} shown',
              style: textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _searchQuery = value),
          decoration: InputDecoration(
            hintText: 'Search employee, role, department, or ID...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchQuery.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const Text('All'),
                selected: _selectedStatus == null,
                onSelected: (_) => setState(() => _selectedStatus = null),
              ),
              const SizedBox(width: 8),
              for (final status in ExitStatus.values) ...[
                FilterChip(
                  label: Text(status.label),
                  selected: _selectedStatus == status,
                  onSelected: (selected) {
                    setState(() => _selectedStatus = selected ? status : null);
                  },
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded, size: 36, color: colors.onSurfaceVariant),
                    const SizedBox(height: 10),
                    Text(
                      'No matching exit records',
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Try clearing your search or status filter.',
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          for (var i = 0; i < filtered.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            ExitRecordTile(
              record: filtered[i],
              onTap: () => _showExitDetailSheet(filtered[i]),
            ),
          ],
      ],
    );
  }
}
