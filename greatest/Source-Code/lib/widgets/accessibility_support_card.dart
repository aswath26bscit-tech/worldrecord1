import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum _AssistCategory {
  mobility(
    label: 'Mobility',
    icon: Icons.accessible_forward_rounded,
    color: Color(0xFF0284C7),
    steps: [
      'Guide individuals who cannot use stairs to the nearest marked Fire Refuge Area inside the stairwell lobby.',
      'Use the emergency intercom inside the refuge bay to notify Building Security (Ext. 1001) of floor and location.',
      'Deploy the stairwell evacuation chair only with two trained buddies if immediate smoke threat exists.',
      'Never use standard elevators during an alarm unless cleared by Fire & Rescue.',
    ],
  ),
  visual(
    label: 'Visual',
    icon: Icons.visibility_off_rounded,
    color: Color(0xFF4F46E5),
    steps: [
      'Introduce yourself clearly by name and offer your elbow — never grab someone\'s arm or cane.',
      'Describe upcoming obstacles, doors, turns, and stair counts verbally ("4 steps down, landing ahead").',
      'Alert the colleague early to smoke or crowd changes along the route.',
      'Escort them all the way to the assembly zone and confirm check-in with the Floor Warden.',
    ],
  ),
  hearing(
    label: 'Hearing',
    icon: Icons.hearing_disabled_rounded,
    color: Color(0xFFD97706),
    steps: [
      'Tap gently on the shoulder or flicker lights to draw attention if flashing strobes are not in view.',
      'Face the person clearly, speak calmly, or show the live Fire Alert screen / written instructions.',
      'Confirm they understand the assigned exit stairwell and assembly zone.',
      'Ensure they receive SMS / text notifications for the All Clear update.',
    ],
  ),
  cognitive(
    label: 'Sensory / Calm',
    icon: Icons.psychology_rounded,
    color: Color(0xFF0D9488),
    steps: [
      'Speak in a steady, reassuring voice and give one short instruction at a time.',
      'Minimize crowding around the person and assign one familiar buddy to walk beside them.',
      'Offer noise-dampening headphones or a quieter edge of Zone A/C if overwhelmed.',
      'Stay together until emergency services announce All Clear.',
    ],
  );

  const _AssistCategory({
    required this.label,
    required this.icon,
    required this.color,
    required this.steps,
  });

  final String label;
  final IconData icon;
  final Color color;
  final List<String> steps;
}

class AccessibilitySupportCard extends StatefulWidget {
  const AccessibilitySupportCard({super.key});

  @override
  State<AccessibilitySupportCard> createState() =>
      _AccessibilitySupportCardState();
}

class _AccessibilitySupportCardState extends State<AccessibilitySupportCard> {
  _AssistCategory _selected = _AssistCategory.mobility;
  bool _buddyConfirmed = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final cat = _selected;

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
                    color: const Color(0xFF0284C7).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.accessibility_new_rounded,
                    color: Color(0xFF0284C7),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Accessibility Support Instructions',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Inclusive evacuation assistance & refuge area guidance',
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
                  for (final item in _AssistCategory.values) ...[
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
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cat.color.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cat.color.withValues(alpha: 0.24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < cat.steps.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: cat.color,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              cat.steps[i],
                              style: textTheme.bodySmall?.copyWith(height: 1.35),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.meeting_room_rounded, size: 18, color: colors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Fire Refuge Areas: Stairwell A (Floor 2) & Stairwell C (Floor 3) — intercom linked to Ext. 1001.',
                      style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              activeColor: AppTheme.accentTeal,
              value: _buddyConfirmed,
              title: Text(
                _buddyConfirmed
                    ? 'Evacuation buddy pairing confirmed'
                    : 'Confirm my team has a designated evacuation buddy',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: _buddyConfirmed ? AppTheme.accentTeal : null,
                ),
              ),
              onChanged: (value) => setState(() => _buddyConfirmed = value ?? false),
            ),
          ],
        ),
      ),
    );
  }
}
