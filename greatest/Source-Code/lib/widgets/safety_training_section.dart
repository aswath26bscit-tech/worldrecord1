import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum _TrainingCategory {
  all('All'),
  fire('Fire'),
  evacuation('Evacuation'),
  firstAid('First Aid'),
  workplace('Workplace');

  const _TrainingCategory(this.label);

  final String label;
}

class _TrainingModule {
  const _TrainingModule({
    required this.id,
    required this.title,
    required this.duration,
    required this.renewal,
    required this.category,
    required this.icon,
    required this.color,
    required this.summary,
    required this.keyPoints,
    this.completed = false,
  });

  final String id;
  final String title;
  final String duration;
  final String renewal;
  final _TrainingCategory category;
  final IconData icon;
  final Color color;
  final String summary;
  final List<String> keyPoints;
  final bool completed;

  _TrainingModule copyWith({bool? completed}) {
    return _TrainingModule(
      id: id,
      title: title,
      duration: duration,
      renewal: renewal,
      category: category,
      icon: icon,
      color: color,
      summary: summary,
      keyPoints: keyPoints,
      completed: completed ?? this.completed,
    );
  }
}

class SafetyTrainingSection extends StatefulWidget {
  const SafetyTrainingSection({super.key});

  @override
  State<SafetyTrainingSection> createState() => _SafetyTrainingSectionState();
}

class _SafetyTrainingSectionState extends State<SafetyTrainingSection> {
  _TrainingCategory _filter = _TrainingCategory.all;
  late List<_TrainingModule> _modules;

  @override
  void initState() {
    super.initState();
    _modules = _seedModules();
  }

  static List<_TrainingModule> _seedModules() => const [
        _TrainingModule(
          id: 'tr-1',
          title: 'Fire Extinguisher & P.A.S.S. Lab',
          duration: '12 min',
          renewal: 'Annual',
          category: _TrainingCategory.fire,
          icon: Icons.fire_extinguisher_rounded,
          color: AppTheme.accentRose,
          summary: 'Hands-on basics for small contained fires and when to evacuate instead.',
          keyPoints: [
            'Pull the safety pin, Aim low at the base, Squeeze steadily, Sweep side to side.',
            'Always keep your back to an unobstructed exit route.',
            'Evacuate immediately if smoke thickens or fire exceeds wastebasket size.',
          ],
          completed: true,
        ),
        _TrainingModule(
          id: 'tr-2',
          title: 'Emergency Evacuation & Floor Wardens',
          duration: '10 min',
          renewal: 'Annual',
          category: _TrainingCategory.evacuation,
          icon: Icons.directions_run_rounded,
          color: AppTheme.accentTeal,
          summary: 'Step-by-step floor evacuation flow, stairwell etiquette, and Zone A/B/C headcounts.',
          keyPoints: [
            'Use illuminated stairwells only — never elevators during an alarm.',
            'Close doors behind you without locking to slow smoke spread.',
            'Check in with your assigned Floor Warden before leaving the muster zone.',
          ],
          completed: true,
        ),
        _TrainingModule(
          id: 'tr-3',
          title: 'CPR & AED Rapid Response',
          duration: '18 min',
          renewal: 'Every 2 yrs',
          category: _TrainingCategory.firstAid,
          icon: Icons.monitor_heart_rounded,
          color: Color(0xFF0284C7),
          summary: 'Essential chest compression cadence and AED pad placement for office emergencies.',
          keyPoints: [
            'Call 112 immediately and send a teammate for the nearest AED.',
            'Push hard and fast at 100–120 compressions per minute.',
            'Follow AED voice prompts once electrodes are attached.',
          ],
          completed: false,
        ),
        _TrainingModule(
          id: 'tr-4',
          title: 'Electrical & Ergonomic Office Safety',
          duration: '8 min',
          renewal: 'Annual',
          category: _TrainingCategory.workplace,
          icon: Icons.electrical_services_rounded,
          color: AppTheme.accentAmber,
          summary: 'Preventing overloaded power strips, trip hazards, and everyday desk strain.',
          keyPoints: [
            'Never daisy-chain surge protectors or run cables across walkways.',
            'Report frayed chargers or warm outlets to Facilities (Ext. 1805).',
            'Keep exit corridors clear of bags, cartons, and spare chairs.',
          ],
          completed: false,
        ),
        _TrainingModule(
          id: 'tr-5',
          title: 'Earthquake Drill: Drop, Cover & Hold On',
          duration: '6 min',
          renewal: 'Semi-annual',
          category: _TrainingCategory.evacuation,
          icon: Icons.vibration_rounded,
          color: AppTheme.accentIndigo,
          summary: 'How to protect yourself during shaking and evacuate safely afterward.',
          keyPoints: [
            'Move away from glass partitions and unsecured shelving.',
            'Drop under a sturdy desk, cover head/neck, and hold on.',
            'Evacuate via stairs only after shaking stops completely.',
          ],
          completed: false,
        ),
      ];

  List<_TrainingModule> get _filtered {
    if (_filter == _TrainingCategory.all) return _modules;
    return _modules.where((m) => m.category == _filter).toList();
  }

  int get _completedCount => _modules.where((m) => m.completed).length;

  void _toggleComplete(String id) {
    setState(() {
      _modules = _modules
          .map((m) => m.id == id ? m.copyWith(completed: !m.completed) : m)
          .toList();
    });
  }

  void _openModuleSheet(_TrainingModule module) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        final colors = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: module.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(module.icon, color: module.color, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            module.title,
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${module.category.label} • ${module.duration} • Renewal: ${module.renewal}',
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  module.summary,
                  style: textTheme.bodyMedium?.copyWith(height: 1.35),
                ),
                const SizedBox(height: 14),
                Text(
                  'Key Takeaways',
                  style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < module.keyPoints.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: module.color.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            color: module.color,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          module.keyPoints[i],
                          style: textTheme.bodySmall?.copyWith(height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: module.completed ? colors.secondary : module.color,
                    ),
                    onPressed: () {
                      _toggleComplete(module.id);
                      Navigator.of(sheetContext).pop();
                    },
                    icon: Icon(
                      module.completed
                          ? Icons.refresh_rounded
                          : Icons.check_circle_rounded,
                      size: 18,
                    ),
                    label: Text(
                      module.completed ? 'Mark as Pending' : 'Mark Training Complete',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final total = _modules.length;
    final completed = _completedCount;
    final progress = total == 0 ? 0.0 : completed / total;
    final items = _filtered;

    return Card(
      margin: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 680;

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
                        color: AppTheme.accentIndigo.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: AppTheme.accentIndigo,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Safety Training',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '$completed of $total modules completed (${(progress * 100).round()}%)',
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: (completed == total
                                ? AppTheme.accentTeal
                                : AppTheme.accentIndigo)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        completed == total ? 'Certified' : '$completed/$total Done',
                        style: TextStyle(
                          color: completed == total
                              ? AppTheme.accentTeal
                              : AppTheme.accentIndigo,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: colors.surfaceContainerHighest,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentIndigo),
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final cat in _TrainingCategory.values) ...[
                        FilterChip(
                          label: Text(cat.label),
                          selected: _filter == cat,
                          onSelected: (_) => setState(() => _filter = cat),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GridView.builder(
                  itemCount: items.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 2 : 1,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 10,
                    mainAxisExtent: 104,
                  ),
                  itemBuilder: (context, index) {
                    final module = items[index];
                    return _TrainingModuleCard(
                      module: module,
                      onTap: () => _openModuleSheet(module),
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

class _TrainingModuleCard extends StatelessWidget {
  const _TrainingModuleCard({
    required this.module,
    required this.onTap,
  });

  final _TrainingModule module;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: module.completed
          ? AppTheme.accentTeal.withValues(alpha: 0.07)
          : (isDark ? const Color(0xFF0E1520) : const Color(0xFFF8FAFC)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: module.completed
              ? AppTheme.accentTeal.withValues(alpha: 0.35)
              : (isDark ? const Color(0xFF243041) : const Color(0xFFE2E8F0)),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: module.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(module.icon, color: module.color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      module.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${module.category.label} • ${module.duration} • ${module.renewal}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                module.completed
                    ? Icons.check_circle_rounded
                    : Icons.play_circle_outline_rounded,
                color: module.completed ? AppTheme.accentTeal : module.color,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
