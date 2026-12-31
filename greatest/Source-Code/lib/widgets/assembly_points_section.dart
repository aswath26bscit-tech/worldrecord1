import 'package:material_ui/material_ui.dart';

import '../models/evacuation_models.dart';
import '../theme/app_theme.dart';

class AssemblyPointsSection extends StatefulWidget {
  const AssemblyPointsSection({
    super.key,
    this.onViewMap,
  });

  final VoidCallback? onViewMap;

  @override
  State<AssemblyPointsSection> createState() => _AssemblyPointsSectionState();
}

class _AssemblyPointsSectionState extends State<AssemblyPointsSection> {
  String? _checkedInZone;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 700;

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
                        Icons.where_to_vote_rounded,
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
                            'Assembly Point Locations',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            _checkedInZone == null
                                ? 'Gather at your assigned zone & check in for headcount'
                                : 'Checked in at $_checkedInZone',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: _checkedInZone == null
                                  ? colors.onSurfaceVariant
                                  : AppTheme.accentTeal,
                              fontWeight: _checkedInZone == null ? null : FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.onViewMap != null)
                      TextButton.icon(
                        onPressed: widget.onViewMap,
                        icon: const Icon(Icons.map_outlined, size: 17),
                        label: const Text('Map'),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < seedAssemblyPoints.length; i++) ...[
                        if (i > 0) const SizedBox(width: 12),
                        Expanded(
                          child: _AssemblyLocationCard(
                            point: seedAssemblyPoints[i],
                            isCheckedIn: _checkedInZone == seedAssemblyPoints[i].name,
                            onToggleCheckIn: () {
                              setState(() {
                                _checkedInZone = _checkedInZone == seedAssemblyPoints[i].name
                                    ? null
                                    : seedAssemblyPoints[i].name;
                              });
                            },
                          ),
                        ),
                      ],
                    ],
                  )
                else
                  for (var i = 0; i < seedAssemblyPoints.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _AssemblyLocationCard(
                      point: seedAssemblyPoints[i],
                      isCheckedIn: _checkedInZone == seedAssemblyPoints[i].name,
                      onToggleCheckIn: () {
                        setState(() {
                          _checkedInZone = _checkedInZone == seedAssemblyPoints[i].name
                              ? null
                              : seedAssemblyPoints[i].name;
                        });
                      },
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

class _AssemblyLocationCard extends StatelessWidget {
  const _AssemblyLocationCard({
    required this.point,
    required this.isCheckedIn,
    required this.onToggleCheckIn,
  });

  final AssemblyPoint point;
  final bool isCheckedIn;
  final VoidCallback onToggleCheckIn;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isCheckedIn
            ? point.accentColor.withValues(alpha: 0.12)
            : (isDark ? const Color(0xFF0E1520) : const Color(0xFFF8FAFC)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCheckedIn
              ? point.accentColor
              : (isDark ? const Color(0xFF243041) : const Color(0xFFE2E8F0)),
          width: isCheckedIn ? 1.8 : 1,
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
                  color: point.accentColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.location_on_rounded, color: point.accentColor, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      point.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      point.zone,
                      style: textTheme.labelSmall?.copyWith(
                        color: point.accentColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            point.landmark,
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.32,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _MiniMetaBadge(icon: Icons.layers_rounded, text: point.floorsAssigned),
              _MiniMetaBadge(icon: Icons.directions_walk_rounded, text: point.walkTime),
              _MiniMetaBadge(icon: Icons.groups_rounded, text: point.capacity),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.shield_outlined, size: 14, color: colors.onSurfaceVariant),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${point.wardenName} • ${point.wardenExt}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onToggleCheckIn,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: isCheckedIn ? AppTheme.accentTeal : point.accentColor,
                ),
                icon: Icon(
                  isCheckedIn ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  size: 16,
                ),
                label: Text(isCheckedIn ? 'Checked in' : 'Check in'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniMetaBadge extends StatelessWidget {
  const _MiniMetaBadge({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: colors.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
