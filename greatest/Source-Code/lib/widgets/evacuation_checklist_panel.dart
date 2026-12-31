import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class _EvacCheckItem {
  const _EvacCheckItem({
    required this.id,
    required this.group,
    required this.title,
    required this.detail,
    this.done = false,
  });

  final String id;
  final String group;
  final String title;
  final String detail;
  final bool done;

  _EvacCheckItem copyWith({bool? done}) {
    return _EvacCheckItem(
      id: id,
      group: group,
      title: title,
      detail: detail,
      done: done ?? this.done,
    );
  }
}

class EvacuationChecklistPanel extends StatefulWidget {
  const EvacuationChecklistPanel({super.key});

  @override
  State<EvacuationChecklistPanel> createState() =>
      _EvacuationChecklistPanelState();
}

class _EvacuationChecklistPanelState extends State<EvacuationChecklistPanel> {
  late List<_EvacCheckItem> _items;

  @override
  void initState() {
    super.initState();
    _items = _seedItems();
  }

  static List<_EvacCheckItem> _seedItems() => const [
        _EvacCheckItem(
          id: 'ec-1',
          group: 'Immediate Action',
          title: 'Stop work & stay calm',
          detail: 'Pause active tasks immediately when the alarm or PA sounds.',
        ),
        _EvacCheckItem(
          id: 'ec-2',
          group: 'Immediate Action',
          title: 'Grab only essential ID & medication',
          detail: 'Leave laptops, backpacks, and heavy personal items behind.',
        ),
        _EvacCheckItem(
          id: 'ec-3',
          group: 'Assist & Secure',
          title: 'Alert nearby colleagues & visitors',
          detail: 'Ensure guests and teammates with headphones hear the alarm.',
        ),
        _EvacCheckItem(
          id: 'ec-4',
          group: 'Assist & Secure',
          title: 'Close doors without locking',
          detail: 'Slows smoke and fire spread while keeping rooms accessible.',
        ),
        _EvacCheckItem(
          id: 'ec-5',
          group: 'Exit Safely',
          title: 'Use nearest fire stairwell only',
          detail: 'Follow illuminated green EXIT signs — never use elevators.',
        ),
        _EvacCheckItem(
          id: 'ec-6',
          group: 'Exit Safely',
          title: 'Stay low if smoke is present',
          detail: 'Keep one hand on the handrail and move in single file.',
        ),
        _EvacCheckItem(
          id: 'ec-7',
          group: 'Outdoor Headcount',
          title: 'Reach assigned assembly zone',
          detail: 'Proceed to Zone A, B, or C — stay 50 m clear of building glass.',
        ),
        _EvacCheckItem(
          id: 'ec-8',
          group: 'Outdoor Headcount',
          title: 'Check in with Floor Warden',
          detail: 'Report your presence and flag any missing colleagues immediately.',
        ),
      ];

  int get _doneCount => _items.where((i) => i.done).length;
  double get _progress => _items.isEmpty ? 0 : _doneCount / _items.length;

  void _toggle(String id) {
    setState(() {
      _items = _items
          .map((item) => item.id == id ? item.copyWith(done: !item.done) : item)
          .toList();
    });
  }

  void _markAllDone() {
    setState(() {
      _items = _items.map((item) => item.copyWith(done: true)).toList();
    });
  }

  void _resetAll() {
    setState(() {
      _items = _items.map((item) => item.copyWith(done: false)).toList();
    });
  }

  void _showAddItemSheet() {
    final titleController = TextEditingController();
    final detailController = TextEditingController();
    String group = 'Immediate Action';
    const groups = [
      'Immediate Action',
      'Assist & Secure',
      'Exit Safely',
      'Outdoor Headcount',
    ];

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
                    'Add Evacuation Step',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Checklist step',
                      hintText: 'e.g. Bring floor visitor log sheet',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: detailController,
                    decoration: const InputDecoration(
                      labelText: 'Short instruction (optional)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final g in groups)
                        ChoiceChip(
                          label: Text(g),
                          selected: group == g,
                          onSelected: (_) => setSheetState(() => group = g),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        final title = titleController.text.trim();
                        if (title.isEmpty) return;
                        setState(() {
                          _items = [
                            ..._items,
                            _EvacCheckItem(
                              id: 'ec-${DateTime.now().millisecondsSinceEpoch % 10000}',
                              group: group,
                              title: title,
                              detail: detailController.text.trim().isEmpty
                                  ? 'Custom team evacuation action.'
                                  : detailController.text.trim(),
                            ),
                          ];
                        });
                        Navigator.of(sheetContext).pop();
                      },
                      icon: const Icon(Icons.add_task_rounded, size: 18),
                      label: const Text('Add Step'),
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
    final percent = (_progress * 100).round();

    final groups = <String, List<_EvacCheckItem>>{};
    for (final item in _items) {
      groups.putIfAbsent(item.group, () => []).add(item);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF9F1239), Color(0xFF1E3A5F)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'EVACUATION CHECKLIST',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$_doneCount of ${_items.length} Completed ($percent%)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _showAddItemSheet,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF9F1239),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: _progress.clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF5EEAD4)),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: _markAllDone,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.done_all_rounded, size: 16),
                    label: const Text('Mark All Done'),
                  ),
                  TextButton.icon(
                    onPressed: _resetAll,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Reset'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final entry in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 4),
            child: Text(
              entry.key,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.primary,
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Column(
              children: [
                for (var i = 0; i < entry.value.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: colors.outlineVariant.withValues(alpha: 0.45),
                    ),
                  CheckboxListTile(
                    value: entry.value[i].done,
                    activeColor: AppTheme.accentTeal,
                    onChanged: (_) => _toggle(entry.value[i].id),
                    title: Text(
                      entry.value[i].title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        decoration: entry.value[i].done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(entry.value[i].detail),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
