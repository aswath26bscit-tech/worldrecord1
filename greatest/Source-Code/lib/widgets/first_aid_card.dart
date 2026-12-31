import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum _FirstAidTopic {
  burns(
    label: 'Burns',
    icon: Icons.whatshot_rounded,
    color: Color(0xFFE11D48),
    steps: [
      'Move away from the heat source and ensure the area is safe.',
      'Cool the burn under cool (not ice-cold) running water for 10–20 minutes.',
      'Remove tight jewelry or watches near the burn before swelling starts.',
      'Cover loosely with a sterile, non-fluffy dressing or clean cling film.',
    ],
    caution: 'Do not apply ice, butter, or toothpaste, and do not pop blisters.',
  ),
  bleeding(
    label: 'Bleeding',
    icon: Icons.healing_rounded,
    color: Color(0xFFD97706),
    steps: [
      'Put on disposable nitrile gloves from the nearest first-aid kit.',
      'Apply firm, steady direct pressure with a sterile gauze pad.',
      'Keep pressing for at least 10 minutes — add pads on top if soaked.',
      'Secure the dressing firmly and call First Aid Lead if bleeding persists.',
    ],
    caution: 'Do not remove embedded objects — apply pressure around them and call 112.',
  ),
  cpr(
    label: 'CPR / AED',
    icon: Icons.monitor_heart_rounded,
    color: Color(0xFF0284C7),
    steps: [
      'Check responsiveness and breathing; shout for help and call 112 immediately.',
      'Send a colleague to bring the nearest AED from Floor 1 Lobby or Floor 2.',
      'Push hard and fast at the center of the chest (100–120 compressions/min).',
      'Follow AED voice prompts as soon as pads are attached.',
    ],
    caution: 'Only stop compressions when the AED analyzes, the person wakes, or responders take over.',
  ),
  choking(
    label: 'Choking',
    icon: Icons.air_rounded,
    color: Color(0xFF4F46E5),
    steps: [
      'Ask clearly "Are you choking?" and encourage strong coughing if able.',
      'Stand behind and give up to 5 firm back blows between shoulder blades.',
      'If still blocked, give up to 5 quick abdominal thrusts inward and upward.',
      'Alternate 5 back blows and 5 thrusts; call 112 if the airway stays blocked.',
    ],
    caution: 'Do not slap the back of someone who is coughing effectively.',
  ),
  eyeFlush(
    label: 'Eye Splash',
    icon: Icons.visibility_rounded,
    color: Color(0xFF0D9488),
    steps: [
      'Move immediately to the eyewash bottle in the pantry or wellness room.',
      'Hold eyelids open and rinse continuously with sterile saline for 15 minutes.',
      'Let water drain away from the unaffected eye.',
      'Remove contact lenses gently only if they flush easily.',
    ],
    caution: 'Do not rub the eye — seek urgent medical care for chemical splashes.',
  );

  const _FirstAidTopic({
    required this.label,
    required this.icon,
    required this.color,
    required this.steps,
    required this.caution,
  });

  final String label;
  final IconData icon;
  final Color color;
  final List<String> steps;
  final String caution;
}

class FirstAidSafetyCard extends StatefulWidget {
  const FirstAidSafetyCard({super.key});

  @override
  State<FirstAidSafetyCard> createState() => _FirstAidSafetyCardState();
}

class _FirstAidSafetyCardState extends State<FirstAidSafetyCard> {
  _FirstAidTopic _selected = _FirstAidTopic.burns;

  static const _stations = [
    ('Floor 1', 'Main Lobby • Beside Reception', 'AED + Kit'),
    ('Floor 2', 'Wellness Room • West Wing', 'AED + Kit'),
    ('Floor 3', 'East Corridor • Near Pantry', 'First-Aid Kit'),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final topic = _selected;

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
                        color: AppTheme.accentTeal.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.medical_services_rounded,
                        color: AppTheme.accentTeal,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'First-Aid Safety Information',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Quick emergency care steps & AED / kit locations',
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (isWide)
                  Row(
                    children: [
                      for (var i = 0; i < _stations.length; i++) ...[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(
                          child: _StationPill(
                            floor: _stations[i].$1,
                            location: _stations[i].$2,
                            badge: _stations[i].$3,
                          ),
                        ),
                      ],
                    ],
                  )
                else
                  for (var i = 0; i < _stations.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    _StationPill(
                      floor: _stations[i].$1,
                      location: _stations[i].$2,
                      badge: _stations[i].$3,
                    ),
                  ],
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final item in _FirstAidTopic.values) ...[
                        ChoiceChip(
                          avatar: Icon(item.icon, size: 16, color: item.color),
                          label: Text(item.label),
                          selected: _selected == item,
                          onSelected: (_) => setState(() => _selected = item),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < topic.steps.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: topic.color.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            color: topic.color,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            topic.steps[i],
                            style: textTheme.bodyMedium?.copyWith(height: 1.34),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: topic.color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: topic.color.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.priority_high_rounded, color: topic.color, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          topic.caution,
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.32,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.health_and_safety_rounded, size: 16, color: AppTheme.accentTeal),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'First Aid & AED Lead: Dr. Kavya Rao • Ext. 2208 (Floor 2)',
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StationPill extends StatelessWidget {
  const _StationPill({
    required this.floor,
    required this.location,
    required this.badge,
  });

  final String floor;
  final String location;
  final String badge;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0E1520) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF243041) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  floor,
                  style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  location,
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
              color: AppTheme.accentTeal.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                color: AppTheme.accentTeal,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
