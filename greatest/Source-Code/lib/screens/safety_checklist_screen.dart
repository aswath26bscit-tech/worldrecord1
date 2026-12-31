import 'package:material_ui/material_ui.dart';

import '../models/safety_checklist_models.dart';
import '../theme/app_theme.dart';
import '../widgets/evacuation_checklist_panel.dart';

enum _ChecklistTabMode {
  building('Building Safety', Icons.fact_check_rounded),
  evacuation('Evacuation Checklist', Icons.directions_run_rounded);

  const _ChecklistTabMode(this.label, this.icon);

  final String label;
  final IconData icon;
}

class SafetyChecklistScreen extends StatefulWidget {
  const SafetyChecklistScreen({super.key});

  @override
  State<SafetyChecklistScreen> createState() => _SafetyChecklistScreenState();
}

class _SafetyChecklistScreenState extends State<SafetyChecklistScreen> {
  _ChecklistTabMode _mode = _ChecklistTabMode.building;
  late List<BuildingSafetyItem> _items;
  SafetyCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _items = buildSeedBuildingSafetyChecklist();
  }

  List<BuildingSafetyItem> get _filteredItems {
    if (_selectedCategory == null) return _items;
    return _items.where((item) => item.category == _selectedCategory).toList();
  }

  int get _passCount => _items.where((i) => i.status == SafetyCheckStatus.pass).length;
  int get _issueCount => _items.where((i) => i.status == SafetyCheckStatus.issue).length;
  int get _pendingCount => _items.where((i) => i.status == SafetyCheckStatus.pending).length;

  double get _readinessRate => _items.isEmpty ? 0 : _passCount / _items.length;

  void _setStatus(String id, SafetyCheckStatus status) {
    setState(() {
      _items = _items.map((item) {
        if (item.id != id) return item;
        return item.copyWith(status: status);
      }).toList();
    });
  }

  void _resetAll() {
    setState(() {
      _items = _items
          .map((item) => item.copyWith(status: SafetyCheckStatus.pending, note: ''))
          .toList();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Checklist reset for a new inspection round.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showNoteSheet(BuildingSafetyItem item) {
    final controller = TextEditingController(text: item.note);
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
                'Inspection Note',
                style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                item.title,
                style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                      color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Observation or follow-up action',
                  hintText: 'e.g. Blocked exit cleared or maintenance ticket filed',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _items = _items.map((existing) {
                            if (existing.id != item.id) return existing;
                            return existing.copyWith(
                              status: SafetyCheckStatus.issue,
                              note: controller.text.trim(),
                            );
                          }).toList();
                        });
                        Navigator.of(sheetContext).pop();
                      },
                      icon: const Icon(Icons.flag_rounded, size: 18),
                      label: const Text('Flag Issue'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        setState(() {
                          _items = _items.map((existing) {
                            if (existing.id != item.id) return existing;
                            return existing.copyWith(
                              status: SafetyCheckStatus.pass,
                              note: controller.text.trim(),
                            );
                          }).toList();
                        });
                        Navigator.of(sheetContext).pop();
                      },
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Save & Pass'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddItemSheet() {
    final titleController = TextEditingController();
    final locationController = TextEditingController(text: 'Floor 1 • Main Corridor');
    SafetyCategory category = _selectedCategory ?? SafetyCategory.exits;

    showModalBottomSheet<void>(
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
                    'Add Safety Check',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Inspection item',
                      hintText: 'e.g. Test lobby PA speaker volume',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(labelText: 'Location / floor'),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final cat in SafetyCategory.values)
                        ChoiceChip(
                          label: Text(cat.label),
                          selected: category == cat,
                          onSelected: (_) => setSheetState(() => category = cat),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        final title = titleController.text.trim();
                        if (title.isEmpty) return;
                        final newId = 'bs-${_items.length + 1}';
                        setState(() {
                          _items = [
                            BuildingSafetyItem(
                              id: newId,
                              title: title,
                              location: locationController.text.trim().isEmpty
                                  ? 'All floors'
                                  : locationController.text.trim(),
                              category: category,
                            ),
                            ..._items,
                          ];
                        });
                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text('Added "$title" to checklist.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_task_rounded),
                      label: const Text('Add Check Item'),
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

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final filtered = _filteredItems;
    final readinessPct = (_readinessRate * 100).round();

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
                            color: AppTheme.accentTeal,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.fact_check_rounded,
                            color: Colors.white,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _mode == _ChecklistTabMode.evacuation
                                    ? 'Evacuation Checklist'
                                    : 'Building Safety Checklist',
                                style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                _mode == _ChecklistTabMode.evacuation
                                    ? 'Step-by-step action list during an emergency exit'
                                    : 'Track exits, fire gear, lighting & medical readiness',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        if (_mode == _ChecklistTabMode.building) ...[
                          IconButton.filledTonal(
                            tooltip: 'Add check item',
                            onPressed: _showAddItemSheet,
                            icon: const Icon(Icons.add_rounded),
                          ),
                          const SizedBox(width: 8),
                          IconButton.outlined(
                            tooltip: 'Reset checklist',
                            onPressed: _resetAll,
                            icon: const Icon(Icons.refresh_rounded),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        for (final mode in _ChecklistTabMode.values)
                          ChoiceChip(
                            avatar: Icon(mode.icon, size: 17),
                            label: Text(mode.label),
                            selected: _mode == mode,
                            onSelected: (_) => setState(() => _mode = mode),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_mode == _ChecklistTabMode.evacuation)
                      const EvacuationChecklistPanel()
                    else ...[
                    _ReadinessSummaryBanner(
                      readinessPct: readinessPct,
                      progress: _readinessRate,
                      passCount: _passCount,
                      issueCount: _issueCount,
                      pendingCount: _pendingCount,
                      onAddItem: _showAddItemSheet,
                    ),
                    const SizedBox(height: 18),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: Text('All (${_items.length})'),
                            selected: _selectedCategory == null,
                            onSelected: (_) => setState(() => _selectedCategory = null),
                          ),
                          const SizedBox(width: 8),
                          for (final cat in SafetyCategory.values) ...[
                            FilterChip(
                              avatar: Icon(cat.icon, size: 16, color: cat.color),
                              label: Text(cat.label),
                              selected: _selectedCategory == cat,
                              onSelected: (selected) {
                                setState(() => _selectedCategory = selected ? cat : null);
                              },
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (isWide)
                      GridView.builder(
                        itemCount: filtered.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 204,
                        ),
                        itemBuilder: (context, index) => _SafetyItemCard(
                          item: filtered[index],
                          onMarkPass: () => _setStatus(filtered[index].id, SafetyCheckStatus.pass),
                          onMarkIssue: () => _setStatus(filtered[index].id, SafetyCheckStatus.issue),
                          onReset: () => _setStatus(filtered[index].id, SafetyCheckStatus.pending),
                          onEditNote: () => _showNoteSheet(filtered[index]),
                        ),
                      )
                    else
                      for (var i = 0; i < filtered.length; i++) ...[
                        if (i > 0) const SizedBox(height: 12),
                        _SafetyItemCard(
                          item: filtered[i],
                          onMarkPass: () => _setStatus(filtered[i].id, SafetyCheckStatus.pass),
                          onMarkIssue: () => _setStatus(filtered[i].id, SafetyCheckStatus.issue),
                          onReset: () => _setStatus(filtered[i].id, SafetyCheckStatus.pending),
                          onEditNote: () => _showNoteSheet(filtered[i]),
                        ),
                      ],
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
}

class _ReadinessSummaryBanner extends StatelessWidget {
  const _ReadinessSummaryBanner({
    required this.readinessPct,
    required this.progress,
    required this.passCount,
    required this.issueCount,
    required this.pendingCount,
    required this.onAddItem,
  });

  final int readinessPct;
  final double progress;
  final int passCount;
  final int issueCount;
  final int pendingCount;
  final VoidCallback onAddItem;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F766E),
            Color(0xFF1E3A5F),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F766E).withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SAFETY READINESS SCORE',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$readinessPct% Passed',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: Colors.white.withValues(alpha: 0.22),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF5EEAD4)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              FilledButton.icon(
                onPressed: onAddItem,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF0F766E),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add check', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _BannerStatPill(label: 'Pass', value: '$passCount', color: const Color(0xFF5EEAD4)),
              const SizedBox(width: 10),
              _BannerStatPill(label: 'Issues', value: '$issueCount', color: const Color(0xFFFDA4AF)),
              const SizedBox(width: 10),
              _BannerStatPill(label: 'Pending', value: '$pendingCount', color: const Color(0xFFFDE68A)),
            ],
          ),
        ],
      ),
    );
  }
}

class _BannerStatPill extends StatelessWidget {
  const _BannerStatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              '$value $label',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SafetyItemCard extends StatelessWidget {
  const _SafetyItemCard({
    required this.item,
    required this.onMarkPass,
    required this.onMarkIssue,
    required this.onReset,
    required this.onEditNote,
  });

  final BuildingSafetyItem item;
  final VoidCallback onMarkPass;
  final VoidCallback onMarkIssue;
  final VoidCallback onReset;
  final VoidCallback onEditNote;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final statusColor = item.status.color;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: item.category.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(item.category.icon, color: item.category.color, size: 19),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.category.label} • ${item.location}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    item.status.label,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (item.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                item.note,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: item.status == SafetyCheckStatus.issue
                      ? AppTheme.accentRose
                      : colors.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                _ActionMiniButton(
                  icon: Icons.check_circle_rounded,
                  label: 'Pass',
                  active: item.status == SafetyCheckStatus.pass,
                  color: AppTheme.accentTeal,
                  onTap: item.status == SafetyCheckStatus.pass ? onReset : onMarkPass,
                ),
                const SizedBox(width: 8),
                _ActionMiniButton(
                  icon: Icons.warning_amber_rounded,
                  label: 'Issue',
                  active: item.status == SafetyCheckStatus.issue,
                  color: AppTheme.accentRose,
                  onTap: item.status == SafetyCheckStatus.issue ? onReset : onMarkIssue,
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onEditNote,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: const Icon(Icons.edit_note_rounded, size: 17),
                  label: const Text('Note'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionMiniButton extends StatelessWidget {
  const _ActionMiniButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? color : color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: active ? Colors.white : color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
