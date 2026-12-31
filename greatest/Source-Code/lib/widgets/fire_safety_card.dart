import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class _ProtocolTileData {
  const _ProtocolTileData({
    required this.letter,
    required this.title,
    required this.detail,
    required this.color,
  });

  final String letter;
  final String title;
  final String detail;
  final Color color;
}

class FireSafetyInstructionsCard extends StatelessWidget {
  const FireSafetyInstructionsCard({super.key});

  static const _raceSteps = [
    _ProtocolTileData(
      letter: 'R',
      title: 'Rescue',
      detail: 'Help anyone in immediate danger move away from flames or smoke if safe.',
      color: Color(0xFFE11D48),
    ),
    _ProtocolTileData(
      letter: 'A',
      title: 'Alarm',
      detail: 'Pull the nearest manual fire alarm and alert Security Desk (Ext. 1001).',
      color: Color(0xFFD97706),
    ),
    _ProtocolTileData(
      letter: 'C',
      title: 'Contain',
      detail: 'Close doors behind you as you exit to slow down fire and smoke spread.',
      color: Color(0xFF4F46E5),
    ),
    _ProtocolTileData(
      letter: 'E',
      title: 'Evacuate',
      detail: 'Use fire stairwells only. Attempt extinguishing only for small, contained fires.',
      color: Color(0xFF0D9488),
    ),
  ];

  static const _passSteps = [
    _ProtocolTileData(
      letter: 'P',
      title: 'Pull',
      detail: 'Pull the safety pin to break the tamper seal.',
      color: Color(0xFFE11D48),
    ),
    _ProtocolTileData(
      letter: 'A',
      title: 'Aim',
      detail: 'Aim the nozzle low at the base of the fire.',
      color: Color(0xFFD97706),
    ),
    _ProtocolTileData(
      letter: 'S',
      title: 'Squeeze',
      detail: 'Squeeze the lever steadily to release agent.',
      color: Color(0xFF0284C7),
    ),
    _ProtocolTileData(
      letter: 'S',
      title: 'Sweep',
      detail: 'Sweep side to side until flames are fully out.',
      color: Color(0xFF0D9488),
    ),
  ];

  static const _doRules = [
    'Stay low below smoke level while moving toward the exit.',
    'Check closed doors with the back of your hand before opening.',
    'Follow illuminated green EXIT signs to the nearest stairwell.',
    'Check in with your Floor Warden at the assembly point.',
  ];

  static const _dontRules = [
    'Never use elevators during a fire alarm or smoke event.',
    'Do not stop to collect laptops, bags, or personal belongings.',
    'Never block fire exits, extinguishers, or hose cabinets.',
    'Do not re-enter the building until cleared by responders.',
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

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
                        color: AppTheme.accentRose.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_fire_department_rounded,
                        color: AppTheme.accentRose,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fire Safety Instructions',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'R.A.C.E. emergency protocol & P.A.S.S. extinguisher guide',
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'R.A.C.E. Action Protocol',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  itemCount: _raceSteps.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 4 : 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    mainAxisExtent: isWide ? 142 : 134,
                  ),
                  itemBuilder: (context, index) => _LetterStepTile(data: _raceSteps[index]),
                ),
                const SizedBox(height: 18),
                Text(
                  'P.A.S.S. Extinguisher Method',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 10),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < _passSteps.length; i++) ...[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(child: _PassCompactPill(data: _passSteps[i])),
                      ],
                    ],
                  )
                else
                  GridView.builder(
                    itemCount: _passSteps.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      mainAxisExtent: 96,
                    ),
                    itemBuilder: (context, index) => _PassCompactPill(data: _passSteps[index]),
                  ),
                const SizedBox(height: 18),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _RulesBox(
                          title: 'DO — Safe Actions',
                          rules: _doRules,
                          color: AppTheme.accentTeal,
                          icon: Icons.check_circle_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _RulesBox(
                          title: "DON'T — Hazards to Avoid",
                          rules: _dontRules,
                          color: AppTheme.accentRose,
                          icon: Icons.cancel_rounded,
                        ),
                      ),
                    ],
                  )
                else ...[
                  _RulesBox(
                    title: 'DO — Safe Actions',
                    rules: _doRules,
                    color: AppTheme.accentTeal,
                    icon: Icons.check_circle_rounded,
                  ),
                  const SizedBox(height: 10),
                  _RulesBox(
                    title: "DON'T — Hazards to Avoid",
                    rules: _dontRules,
                    color: AppTheme.accentRose,
                    icon: Icons.cancel_rounded,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LetterStepTile extends StatelessWidget {
  const _LetterStepTile({required this.data});

  final _ProtocolTileData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: data.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: data.color.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: data.color,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  data.letter,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Text(
              data.detail,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.32,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PassCompactPill extends StatelessWidget {
  const _PassCompactPill({required this.data});

  final _ProtocolTileData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: data.color.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                data.letter,
                style: TextStyle(
                  color: data.color,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            data.detail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _RulesBox extends StatelessWidget {
  const _RulesBox({
    required this.title,
    required this.rules,
    required this.color,
    required this.icon,
  });

  final String title;
  final List<String> rules;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.labelLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < rules.length; i++) ...[
            if (i > 0) const SizedBox(height: 7),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    rules[i],
                    style: textTheme.bodySmall?.copyWith(height: 1.32),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
