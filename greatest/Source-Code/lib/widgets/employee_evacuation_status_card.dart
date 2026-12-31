import 'package:material_ui/material_ui.dart';

import '../models/evacuation_status_models.dart';
import '../theme/app_theme.dart';

class EmployeeEvacuationStatusCard extends StatefulWidget {
  const EmployeeEvacuationStatusCard({super.key});

  @override
  State<EmployeeEvacuationStatusCard> createState() =>
      _EmployeeEvacuationStatusCardState();
}

class _EmployeeEvacuationStatusCardState
    extends State<EmployeeEvacuationStatusCard> {
  late List<EmployeeEvacuationEntry> _entries;
  EvacuationMemberStatus? _selectedStatus;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _entries = buildSeedEmployeeEvacuationList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EmployeeEvacuationEntry> get _filteredEntries {
    final query = _searchQuery.trim().toLowerCase();
    return _entries.where((entry) {
      final matchesStatus =
          _selectedStatus == null || entry.status == _selectedStatus;
      final matchesQuery = query.isEmpty ||
          entry.name.toLowerCase().contains(query) ||
          entry.department.toLowerCase().contains(query) ||
          entry.floor.toLowerCase().contains(query) ||
          entry.assignedZone.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  int _countOf(EvacuationMemberStatus status) =>
      _entries.where((entry) => entry.status == status).length;

  void _updateStatus(String id, EvacuationMemberStatus nextStatus) {
    setState(() {
      _entries = _entries.map((entry) {
        if (entry.id != id) return entry;
        return entry.copyWith(
          status: nextStatus,
          lastUpdated: 'Just now',
        );
      }).toList();
    });
  }

  void _markAllSafe() {
    setState(() {
      _entries = _entries
          .map((entry) => entry.copyWith(
                status: EvacuationMemberStatus.safe,
                lastUpdated: 'Just now',
              ))
          .toList();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All employees marked safe for this roll call.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final total = _entries.length;
    final safeCount = _countOf(EvacuationMemberStatus.safe);
    final safeRatio = total == 0 ? 1.0 : safeCount / total;
    final filtered = _filteredEntries;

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
                    color: AppTheme.accentTeal.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.groups_rounded,
                    color: AppTheme.accentTeal,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Employee Evacuation Status',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '$safeCount of $total accounted safe (${(safeRatio * 100).round()}%)',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _markAllSafe,
                  icon: const Icon(Icons.done_all_rounded, size: 17),
                  label: const Text('All safe'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: safeRatio,
                minHeight: 8,
                backgroundColor: colors.surfaceContainerHighest,
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentTeal),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final status in EvacuationMemberStatus.values)
                  _StatusSummaryChip(
                    status: status,
                    count: _countOf(status),
                    selected: _selectedStatus == status,
                    onTap: () {
                      setState(() {
                        _selectedStatus = _selectedStatus == status ? null : status;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search employee, floor, department, or zone...',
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
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Center(
                  child: Text(
                    'No matching employees found.',
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              )
            else
              for (var i = 0; i < filtered.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _EmployeeStatusTile(
                  entry: filtered[i],
                  onSelectStatus: (status) => _updateStatus(filtered[i].id, status),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _StatusSummaryChip extends StatelessWidget {
  const _StatusSummaryChip({
    required this.status,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final EvacuationMemberStatus status;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: selected
          ? status.color
          : (isDark ? const Color(0xFF0E1520) : const Color(0xFFF8FAFC)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? status.color : status.color.withValues(alpha: 0.3),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                status.icon,
                size: 15,
                color: selected ? Colors.white : status.color,
              ),
              const SizedBox(width: 6),
              Text(
                '$count ${status.label}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmployeeStatusTile extends StatelessWidget {
  const _EmployeeStatusTile({
    required this.entry,
    required this.onSelectStatus,
  });

  final EmployeeEvacuationEntry entry;
  final ValueChanged<EvacuationMemberStatus> onSelectStatus;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final status = entry.status;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0E1520) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: status == EvacuationMemberStatus.unaccounted ||
                  status == EvacuationMemberStatus.needsAssist
              ? status.color.withValues(alpha: 0.38)
              : (isDark ? const Color(0xFF243041) : const Color(0xFFE2E8F0)),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: status.color.withValues(alpha: 0.14),
            child: Text(
              entry.initials,
              style: TextStyle(
                color: status.color,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.floor} • ${entry.assignedZone} • ${entry.department}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 1),
                Text(
                  entry.lastUpdated,
                  style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<EvacuationMemberStatus>(
            tooltip: 'Update evacuation status',
            onSelected: onSelectStatus,
            itemBuilder: (context) => [
              for (final option in EvacuationMemberStatus.values)
                PopupMenuItem<EvacuationMemberStatus>(
                  value: option,
                  child: Row(
                    children: [
                      Icon(option.icon, color: option.color, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        option.label,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: status.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(status.icon, size: 14, color: status.color),
                  const SizedBox(width: 4),
                  Text(
                    status.label,
                    style: TextStyle(
                      color: status.color,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.arrow_drop_down_rounded, size: 16, color: status.color),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
