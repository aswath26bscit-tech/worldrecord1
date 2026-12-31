import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum _GuidelineTopic {
  all('All'),
  workplace('Workplace'),
  electrical('Electrical'),
  visitors('Visitors'),
  incidents('Incidents');

  const _GuidelineTopic(this.label);

  final String label;
}

class _SafetyGuideline {
  const _SafetyGuideline({
    required this.title,
    required this.detail,
    required this.topic,
    required this.icon,
    required this.color,
  });

  final String title;
  final String detail;
  final _GuidelineTopic topic;
  final IconData icon;
  final Color color;
}

class EmployeeSafetyGuidelinesCard extends StatefulWidget {
  const EmployeeSafetyGuidelinesCard({super.key});

  @override
  State<EmployeeSafetyGuidelinesCard> createState() =>
      _EmployeeSafetyGuidelinesCardState();
}

class _EmployeeSafetyGuidelinesCardState
    extends State<EmployeeSafetyGuidelinesCard> {
  _GuidelineTopic _selectedTopic = _GuidelineTopic.all;
  bool _acknowledged = false;

  static const _guidelines = [
    _SafetyGuideline(
      title: 'Keep aisles & exits clear',
      detail: 'Never leave boxes, backpacks, or charging cables across walkways or stairwell doors.',
      topic: _GuidelineTopic.workplace,
      icon: Icons.accessibility_new_rounded,
      color: AppTheme.accentTeal,
    ),
    _SafetyGuideline(
      title: 'Ergonomic desk & break habits',
      detail: 'Keep monitors at eye level and take a 2-minute stretch break every hour.',
      topic: _GuidelineTopic.workplace,
      icon: Icons.chair_rounded,
      color: AppTheme.seed,
    ),
    _SafetyGuideline(
      title: 'Avoid overloaded power strips',
      detail: 'Do not daisy-chain extension cords or plug high-wattage heaters under desks.',
      topic: _GuidelineTopic.electrical,
      icon: Icons.electrical_services_rounded,
      color: AppTheme.accentAmber,
    ),
    _SafetyGuideline(
      title: 'Report damaged cords promptly',
      detail: 'Unplug frayed chargers or sparking outlets and alert Facilities (Ext. 1805).',
      topic: _GuidelineTopic.electrical,
      icon: Icons.power_off_rounded,
      color: AppTheme.accentRose,
    ),
    _SafetyGuideline(
      title: 'Escort & register guests',
      detail: 'Ensure visitors wear a badge and guide them to your assembly zone during any alarm.',
      topic: _GuidelineTopic.visitors,
      icon: Icons.badge_rounded,
      color: AppTheme.accentIndigo,
    ),
    _SafetyGuideline(
      title: 'Support buddy system',
      detail: 'Pair up with teammates who may need extra assistance using evacuation stairwells.',
      topic: _GuidelineTopic.visitors,
      icon: Icons.diversity_3_rounded,
      color: AppTheme.accentTeal,
    ),
    _SafetyGuideline(
      title: 'Report spills & hazards immediately',
      detail: 'Mark wet floors or loose tiles right away and notify Building Security (Ext. 1001).',
      topic: _GuidelineTopic.incidents,
      icon: Icons.cleaning_services_rounded,
      color: AppTheme.accentAmber,
    ),
    _SafetyGuideline(
      title: 'Log near-misses & injuries',
      detail: 'Report even minor workplace incidents to HR & First Aid so root causes are fixed.',
      topic: _GuidelineTopic.incidents,
      icon: Icons.assignment_late_rounded,
      color: AppTheme.accentRose,
    ),
  ];

  List<_SafetyGuideline> get _filtered {
    if (_selectedTopic == _GuidelineTopic.all) return _guidelines;
    return _guidelines.where((g) => g.topic == _selectedTopic).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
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
                        color: AppTheme.seed.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.verified_user_rounded,
                        color: AppTheme.seed,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Employee Safety Guidelines',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Everyday workplace, electrical, visitor & incident rules',
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final topic in _GuidelineTopic.values) ...[
                        FilterChip(
                          label: Text(topic.label),
                          selected: _selectedTopic == topic,
                          onSelected: (_) => setState(() => _selectedTopic = topic),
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
                    mainAxisExtent: 92,
                  ),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: item.color.withValues(alpha: 0.22)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: item.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(item.icon, color: item.color, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.detail,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.28,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _acknowledged
                        ? AppTheme.accentTeal.withValues(alpha: 0.1)
                        : colors.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _acknowledged
                          ? AppTheme.accentTeal.withValues(alpha: 0.35)
                          : Colors.transparent,
                    ),
                  ),
                  child: CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: AppTheme.accentTeal,
                    value: _acknowledged,
                    title: Text(
                      _acknowledged
                          ? 'Guidelines reviewed & acknowledged'
                          : 'I have reviewed the employee safety guidelines',
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: _acknowledged ? AppTheme.accentTeal : null,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => _acknowledged = value ?? false);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
