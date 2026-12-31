import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class _EvacuationStep {
  const _EvacuationStep({
    required this.number,
    required this.title,
    required this.duration,
    required this.instruction,
    required this.safetyTip,
    required this.icon,
    required this.color,
  });

  final int number;
  final String title;
  final String duration;
  final String instruction;
  final String safetyTip;
  final IconData icon;
  final Color color;
}

class EvacuationProceduresCard extends StatefulWidget {
  const EvacuationProceduresCard({super.key});

  @override
  State<EvacuationProceduresCard> createState() =>
      _EvacuationProceduresCardState();
}

class _EvacuationProceduresCardState extends State<EvacuationProceduresCard> {
  int _currentIndex = 0;

  static const _steps = [
    _EvacuationStep(
      number: 1,
      title: 'Hear Alarm & Stay Calm',
      duration: '0–10 sec',
      instruction:
          'Stop work immediately when the fire alarm or PA announcement sounds. Take a breath, look around, and listen for Floor Warden instructions.',
      safetyTip: 'Never assume an alarm is false — treat every activation as real.',
      icon: Icons.notifications_active_rounded,
      color: Color(0xFFE11D48),
    ),
    _EvacuationStep(
      number: 2,
      title: 'Leave Belongings & Assist Others',
      duration: '10–25 sec',
      instruction:
          'Leave laptops, bags, and heavy items behind. Take only your essential ID badge or required medication. Alert nearby colleagues and escort visitors.',
      safetyTip: 'Pair up with any teammate who needs mobility or hearing assistance.',
      icon: Icons.diversity_3_rounded,
      color: Color(0xFFD97706),
    ),
    _EvacuationStep(
      number: 3,
      title: 'Check Doors & Close Behind You',
      duration: '25–40 sec',
      instruction:
          'Feel closed doors with the back of your hand before opening. If cool, exit smoothly and close doors behind you without locking to slow smoke spread.',
      safetyTip: 'If a door feels hot or smoke pours in, use your alternate stairwell.',
      icon: Icons.door_front_door_rounded,
      color: Color(0xFF4F46E5),
    ),
    _EvacuationStep(
      number: 4,
      title: 'Take the Nearest Fire Stairwell',
      duration: '40–90 sec',
      instruction:
          'Follow illuminated green EXIT signs to Stairwell A, B, or C. Stay low under any smoke, hold the handrail, and walk briskly in single file.',
      safetyTip: 'Never use elevators during an emergency evacuation.',
      icon: Icons.stairs_rounded,
      color: Color(0xFF0284C7),
    ),
    _EvacuationStep(
      number: 5,
      title: 'Exit Building & Clear Fire Lanes',
      duration: '90–120 sec',
      instruction:
          'Move away from the building facade immediately after exiting. Keep at least 50 meters clear of glass windows and never block red fire truck access lanes.',
      safetyTip: 'Follow outdoor directional markers straight to your assigned zone.',
      icon: Icons.directions_run_rounded,
      color: Color(0xFF1E3A5F),
    ),
    _EvacuationStep(
      number: 6,
      title: 'Check In & Await All Clear',
      duration: '2+ min',
      instruction:
          'Report your presence to your Floor Warden at Zone A, B, or C so headcount can be verified. Report any missing colleagues immediately and await official All Clear.',
      safetyTip: 'Do not re-enter the building until emergency responders clear it.',
      icon: Icons.verified_rounded,
      color: Color(0xFF0D9488),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final step = _steps[_currentIndex];
    final progress = (_currentIndex + 1) / _steps.length;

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
                    Icons.format_list_numbered_rounded,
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
                        'Step-by-Step Evacuation Procedures',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Guided walkthrough — Step ${step.number} of ${_steps.length}',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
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
                valueColor: AlwaysStoppedAnimation<Color>(step.color),
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < _steps.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          'Step ${_steps[i].number}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        selected: _currentIndex == i,
                        onSelected: (_) => setState(() => _currentIndex = i),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: step.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: step.color.withValues(alpha: 0.28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: step.color,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(step.icon, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${step.number}. ${step.title}',
                              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Target window: ${step.duration}',
                              style: textTheme.labelSmall?.copyWith(
                                color: step.color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    step.instruction,
                    style: textTheme.bodyMedium?.copyWith(height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color ?? colors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lightbulb_outline_rounded, color: step.color, size: 17),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            step.safetyTip,
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.32,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _currentIndex == 0
                      ? null
                      : () => setState(() => _currentIndex--),
                  icon: const Icon(Icons.arrow_back_rounded, size: 17),
                  label: const Text('Previous'),
                ),
                const Spacer(),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: step.color),
                  onPressed: () {
                    setState(() {
                      _currentIndex = (_currentIndex + 1) % _steps.length;
                    });
                  },
                  icon: Icon(
                    _currentIndex == _steps.length - 1
                        ? Icons.replay_rounded
                        : Icons.arrow_forward_rounded,
                    size: 17,
                  ),
                  label: Text(
                    _currentIndex == _steps.length - 1 ? 'Restart' : 'Next Step',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
