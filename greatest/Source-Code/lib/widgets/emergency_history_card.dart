import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum _HistoryType {
  all('All', Icons.history_rounded, Color(0xFF4F46E5)),
  drill('Fire Drill', Icons.campaign_rounded, Color(0xFF4F46E5)),
  incident('Incident', Icons.local_fire_department_rounded, Color(0xFFE11D48)),
  inspection('Inspection', Icons.fact_check_rounded, Color(0xFF0D9488)),
  medical('Medical', Icons.medical_services_rounded, Color(0xFF0284C7));

  const _HistoryType(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class _EmergencyHistoryEntry {
  const _EmergencyHistoryEntry({
    required this.id,
    required this.title,
    required this.type,
    required this.date,
    required this.location,
    required this.duration,
    required this.outcome,
  });

  final String id;
  final String title;
  final _HistoryType type;
  final String date;
  final String location;
  final String duration;
  final String outcome;
}

class EmergencyHistoryCard extends StatefulWidget {
  const EmergencyHistoryCard({super.key});

  @override
  State<EmergencyHistoryCard> createState() => _EmergencyHistoryCardState();
}

class _EmergencyHistoryCardState extends State<EmergencyHistoryCard> {
  _HistoryType _filter = _HistoryType.all;
  late List<_EmergencyHistoryEntry> _entries;

  @override
  void initState() {
    super.initState();
    _entries = const [
      _EmergencyHistoryEntry(
        id: 'EH-405',
        title: 'Q4 Full-Building Fire Evacuation Drill',
        type: _HistoryType.drill,
        date: 'Dec 18, 2026',
        location: 'Floors 1–3 • Zones A & B',
        duration: '3m 42s',
        outcome: '142/142 accounted safe • Passed target (<4 min)',
      ),
      _EmergencyHistoryEntry(
        id: 'EH-404',
        title: 'False Heat Sensor — East Pantry',
        type: _HistoryType.incident,
        date: 'Dec 09, 2026',
        location: 'Floor 2 • East Pantry',
        duration: '6m 10s',
        outcome: 'Verified steam from kettle • Sensor cleaned & reset',
      ),
      _EmergencyHistoryEntry(
        id: 'EH-403',
        title: 'Monthly Emergency Lighting & Exit Test',
        type: _HistoryType.inspection,
        date: 'Nov 28, 2026',
        location: 'Stairwells A, B & C',
        duration: '90 min test',
        outcome: 'All illuminated EXIT signs & backup LEDs passed',
      ),
      _EmergencyHistoryEntry(
        id: 'EH-402',
        title: 'First-Aid Response — Minor Sprain',
        type: _HistoryType.medical,
        date: 'Nov 14, 2026',
        location: 'Floor 1 • North Courtyard',
        duration: '14 min',
        outcome: 'Treated by Dr. Kavya Rao • Follow-up completed',
      ),
    ];
  }

  List<_EmergencyHistoryEntry> get _filtered {
    if (_filter == _HistoryType.all) return _entries;
    return _entries.where((e) => e.type == _filter).toList();
  }

  void _showAddEntrySheet() {
    final titleController = TextEditingController();
    final locationController = TextEditingController(text: 'Floors 1–3');
    final durationController = TextEditingController(text: '3m 50s');
    final outcomeController = TextEditingController();
    _HistoryType type = _HistoryType.drill;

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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Log Emergency History Record',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in _HistoryType.values.where((t) => t != _HistoryType.all))
                          ChoiceChip(
                            avatar: Icon(item.icon, size: 15, color: item.color),
                            label: Text(item.label),
                            selected: type == item,
                            onSelected: (_) => setSheetState(() => type = item),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Event title',
                        hintText: 'e.g. Afternoon Earthquake Drill',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: locationController,
                            decoration: const InputDecoration(labelText: 'Location'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: durationController,
                            decoration: const InputDecoration(labelText: 'Duration'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: outcomeController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Outcome / notes',
                        hintText: 'e.g. All staff accounted safe at Zone A',
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          final title = titleController.text.trim();
                          if (title.isEmpty) return;
                          setState(() {
                            _entries = [
                              _EmergencyHistoryEntry(
                                id: 'EH-${405 + _entries.length}',
                                title: title,
                                type: type,
                                date: 'Today',
                                location: locationController.text.trim().isEmpty
                                    ? 'Main Office'
                                    : locationController.text.trim(),
                                duration: durationController.text.trim().isEmpty
                                    ? '—'
                                    : durationController.text.trim(),
                                outcome: outcomeController.text.trim().isEmpty
                                    ? 'Logged via OfficeExit Emergency History.'
                                    : outcomeController.text.trim(),
                              ),
                              ..._entries,
                            ];
                          });
                          Navigator.of(sheetContext).pop();
                        },
                        icon: const Icon(Icons.save_rounded, size: 18),
                        label: const Text('Save Record'),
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

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final items = _filtered;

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
                    color: AppTheme.seed.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.history_rounded,
                    color: AppTheme.seed,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Emergency History Record',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${_entries.length} logged drills, incidents & inspections',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: _showAddEntrySheet,
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: const Text('Log'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final item in _HistoryType.values) ...[
                    FilterChip(
                      label: Text(item.label),
                      selected: _filter == item,
                      onSelected: (_) => setState(() => _filter = item),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'No history records match this filter.',
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              )
            else
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _HistoryRowTile(entry: items[i]),
              ],
          ],
        ),
      ),
    );
  }
}

class _HistoryRowTile extends StatelessWidget {
  const _HistoryRowTile({required this.entry});

  final _EmergencyHistoryEntry entry;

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
          color: isDark ? const Color(0xFF243041) : const Color(0xFFE2E8F0),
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
                  color: entry.type.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(entry.type.icon, color: entry.type.color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${entry.date} • ${entry.location}',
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
                  color: entry.type.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  entry.duration,
                  style: TextStyle(
                    color: entry.type.color,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            entry.outcome,
            style: textTheme.bodySmall?.copyWith(height: 1.32),
          ),
        ],
      ),
    );
  }
}
