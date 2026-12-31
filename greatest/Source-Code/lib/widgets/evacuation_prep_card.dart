import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class _PrepPhase {
  const _PrepPhase({
    required this.stepNumber,
    required this.phase,
    required this.timing,
    required this.summary,
    required this.actions,
    required this.icon,
    required this.color,
  });

  final int stepNumber;
  final String phase;
  final String timing;
  final String summary;
  final List<String> actions;
  final IconData icon;
  final Color color;
}

class EvacuationPrepStepsCard extends StatefulWidget {
  const EvacuationPrepStepsCard({super.key});

  @override
  State<EvacuationPrepStepsCard> createState() => _EvacuationPrepStepsCardState();
}

class _EvacuationPrepStepsCardState extends State<EvacuationPrepStepsCard> {
  final Set<String> _completedActions = {};

  static const _phases = [
    _PrepPhase(
      stepNumber: 1,
      phase: 'Prepare in Advance',
      timing: 'Daily',
      summary: 'Know your nearest exits, gear, and Floor Warden before an alarm occurs.',
      actions: [
        'Identify at least two stairwell exits from your workstation.',
        'Save Building Security (Ext. 1001) & Emergency Dispatch (112).',
        'Know the location of the nearest fire extinguisher and AED.',
      ],
      icon: Icons.event_available_rounded,
      color: Color(0xFF4F46E5),
    ),
    _PrepPhase(
      stepNumber: 2,
      phase: 'Secure & Stop Work',
      timing: '0–15 sec',
      summary: 'Pause active tasks calmly the moment the alarm or warden call sounds.',
      actions: [
        'Stop work immediately and switch off high-heat pantry/lab gear if safe.',
        'Grab only essential ID badge or required personal medication.',
        'Do not delay to pack laptops, bags, or jackets.',
      ],
      icon: Icons.pause_circle_rounded,
      color: Color(0xFFD97706),
    ),
    _PrepPhase(
      stepNumber: 3,
      phase: 'Move to Nearest Exit',
      timing: '15–60 sec',
      summary: 'Follow illuminated EXIT signs and keep corridors moving smoothly.',
      actions: [
        'Close office doors behind you (do not lock) to slow smoke spread.',
        'Assist nearby visitors or colleagues needing mobility support.',
        'Walk briskly down fire stairwells in single file — never use elevators.',
      ],
      icon: Icons.directions_walk_rounded,
      color: Color(0xFFE11D48),
    ),
    _PrepPhase(
      stepNumber: 4,
      phase: 'Assemble & Check In',
      timing: '2+ min',
      summary: 'Gather safely outside and confirm everyone on your team is accounted for.',
      actions: [
        'Proceed directly to your assigned outdoor assembly zone (A, B, or C).',
        'Report your presence and any missing colleagues to the Floor Warden.',
        'Wait for official All Clear before re-entering the building.',
      ],
      icon: Icons.groups_rounded,
      color: Color(0xFF0D9488),
    ),
  ];

  int get _totalActions =>
      _phases.fold(0, (sum, phase) => sum + phase.actions.length);

  void _toggleAction(String key) {
    setState(() {
      if (!_completedActions.remove(key)) {
        _completedActions.add(key);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final total = _totalActions;
    final done = _completedActions.length;
    final progress = total == 0 ? 0.0 : done / total;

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
                    color: AppTheme.accentIndigo.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.playlist_add_check_rounded,
                    color: AppTheme.accentIndigo,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Evacuation Preparation Steps',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Follow this 4-stage timeline from daily readiness to check-in',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (done > 0)
                  TextButton(
                    onPressed: () => setState(_completedActions.clear),
                    child: const Text('Reset'),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.accentIndigo.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '4 Stages',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppTheme.accentIndigo,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: colors.surfaceContainerHighest,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentTeal),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '$done/$total ready',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            for (var i = 0; i < _phases.length; i++)
              _PhaseTimelineRow(
                phase: _phases[i],
                isLast: i == _phases.length - 1,
                completedActions: _completedActions,
                onToggleAction: _toggleAction,
              ),
          ],
        ),
      ),
    );
  }
}

class _PhaseTimelineRow extends StatelessWidget {
  const _PhaseTimelineRow({
    required this.phase,
    required this.isLast,
    required this.completedActions,
    required this.onToggleAction,
  });

  final _PrepPhase phase;
  final bool isLast;
  final Set<String> completedActions;
  final ValueChanged<String> onToggleAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 36,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: phase.color,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${phase.stepNumber}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2.5,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: phase.color.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: phase.color.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: phase.color.withValues(alpha: 0.22)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(phase.icon, color: phase.color, size: 18),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            phase.phase,
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: phase.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            phase.timing,
                            style: TextStyle(
                              color: phase.color,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      phase.summary,
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 10),
                    for (var j = 0; j < phase.actions.length; j++) ...[
                      if (j > 0) const SizedBox(height: 6),
                      Builder(
                        builder: (context) {
                          final key = '${phase.stepNumber}-$j';
                          final isDone = completedActions.contains(key);
                          return InkWell(
                            onTap: () => onToggleAction(key),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    isDone
                                        ? Icons.check_box_rounded
                                        : Icons.check_box_outline_blank_rounded,
                                    size: 18,
                                    color: isDone ? AppTheme.accentTeal : phase.color,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      phase.actions[j],
                                      style: textTheme.bodySmall?.copyWith(
                                        height: 1.32,
                                        decoration: isDone ? TextDecoration.lineThrough : null,
                                        color: isDone ? colors.onSurfaceVariant : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
