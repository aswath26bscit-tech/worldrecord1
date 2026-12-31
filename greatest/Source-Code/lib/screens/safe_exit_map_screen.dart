import 'package:material_ui/material_ui.dart';

import '../models/evacuation_models.dart';
import '../theme/app_theme.dart';
import '../widgets/exit_route_map.dart';

enum _MapViewMode {
  campus('Campus View', Icons.map_rounded),
  floors('Floor Plans', Icons.layers_rounded);

  const _MapViewMode(this.label, this.icon);

  final String label;
  final IconData icon;
}

class SafeExitMapScreen extends StatefulWidget {
  const SafeExitMapScreen({super.key});

  @override
  State<SafeExitMapScreen> createState() => _SafeExitMapScreenState();
}

class _SafeExitMapScreenState extends State<SafeExitMapScreen> {
  _MapViewMode _viewMode = _MapViewMode.campus;
  int _selectedZoneIndex = 0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                sliver: SliverList.list(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.map_rounded,
                            color: Colors.white,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Safe Exit Map',
                                style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                'Campus muster zones & indoor evacuation paths',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        for (final mode in _MapViewMode.values)
                          ChoiceChip(
                            avatar: Icon(mode.icon, size: 17),
                            label: Text(mode.label),
                            selected: _viewMode == mode,
                            onSelected: (_) => setState(() => _viewMode = mode),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_viewMode == _MapViewMode.floors)
                      const ExitRouteMapCard()
                    else ...[
                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.shield_outlined,
                                    color: AppTheme.accentTeal,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Outdoor Assembly & Safe Exit Map',
                                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.accentTeal.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Text(
                                      'All Clear',
                                      style: TextStyle(
                                        color: AppTheme.accentTeal,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF0E1520) : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: isDark ? const Color(0xFF243041) : const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: AspectRatio(
                                    aspectRatio: 16 / 10,
                                    child: CustomPaint(
                                      painter: _CampusSafeExitPainter(
                                        selectedZoneIndex: _selectedZoneIndex,
                                        isDark: isDark,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Wrap(
                                spacing: 14,
                                runSpacing: 8,
                                children: [
                                  _MapLegendItem(color: AppTheme.accentTeal, label: 'Zone A — North'),
                                  _MapLegendItem(color: AppTheme.seed, label: 'Zone B — South'),
                                  _MapLegendItem(color: AppTheme.accentIndigo, label: 'Zone C — East'),
                                  _MapLegendItem(color: AppTheme.accentRose, label: 'Fire Truck Lane'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < seedAssemblyPoints.length; i++) ...[
                              if (i > 0) const SizedBox(width: 12),
                              Expanded(
                                child: _ZoneSelectorCard(
                                  point: seedAssemblyPoints[i],
                                  selected: _selectedZoneIndex == i,
                                  onTap: () => setState(() => _selectedZoneIndex = i),
                                ),
                              ),
                            ],
                          ],
                        )
                      else
                        for (var i = 0; i < seedAssemblyPoints.length; i++) ...[
                          if (i > 0) const SizedBox(height: 10),
                          _ZoneSelectorCard(
                            point: seedAssemblyPoints[i],
                            selected: _selectedZoneIndex == i,
                            onTap: () => setState(() => _selectedZoneIndex = i),
                          ),
                        ],
                    ],
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.accentAmber.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.accentAmber.withValues(alpha: 0.28)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded, color: AppTheme.accentAmber, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Keep fire truck access lanes clear and remain at least 50 m away from building glass until all-clear.',
                              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MapLegendItem extends StatelessWidget {
  const _MapLegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _ZoneSelectorCard extends StatelessWidget {
  const _ZoneSelectorCard({
    required this.point,
    required this.selected,
    required this.onTap,
  });

  final AssemblyPoint point;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected
              ? point.accentColor
              : (Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF243041)
                  : const Color(0xFFE2E8F0)),
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on_rounded, color: point.accentColor, size: 20),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      point.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                point.zone,
                style: textTheme.labelSmall?.copyWith(
                  color: point.accentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${point.floorsAssigned} • ${point.walkTime} • ${point.capacity}',
                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CampusSafeExitPainter extends CustomPainter {
  _CampusSafeExitPainter({
    required this.selectedZoneIndex,
    required this.isDark,
  });

  final int selectedZoneIndex;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    // Fire truck access lane along bottom-west perimeter
    final roadPaint = Paint()
      ..color = AppTheme.accentRose.withValues(alpha: 0.12)
      ..strokeWidth = size.height * 0.09
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, size.height * 0.90),
      Offset(size.width, size.height * 0.90),
      roadPaint,
    );

    final roadLabel = TextPainter(
      text: TextSpan(
        text: 'FIRE TRUCK ACCESS LANE — KEEP CLEAR',
        style: TextStyle(
          color: AppTheme.accentRose.withValues(alpha: 0.85),
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.7,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    roadLabel.paint(canvas, Offset(size.width * 0.04, size.height * 0.875));

    // Main office building footprint
    final buildingRect = Rect.fromLTWH(
      size.width * 0.31,
      size.height * 0.31,
      size.width * 0.34,
      size.height * 0.36,
    );
    final buildingRRect = RRect.fromRectAndRadius(buildingRect, const Radius.circular(14));
    canvas.drawRRect(
      buildingRRect,
      Paint()..color = isDark ? const Color(0xFF1E293B) : Colors.white,
    );
    canvas.drawRRect(
      buildingRRect,
      Paint()
        ..color = isDark ? const Color(0xFF475569) : const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    final bldgText = TextPainter(
      text: TextSpan(
        text: 'MAIN OFFICE\nFloors 1–3',
        style: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF1E293B),
          fontSize: 12,
          fontWeight: FontWeight.w800,
          height: 1.25,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    bldgText.paint(
      canvas,
      Offset(buildingRect.center.dx - bldgText.width / 2, buildingRect.center.dy - bldgText.height / 2),
    );

    // Outdoor safe assembly zones
    final zones = [
      (
        rect: Rect.fromLTWH(size.width * 0.30, size.height * 0.05, size.width * 0.36, size.height * 0.16),
        label: 'Zone A\nNorth Courtyard',
        color: AppTheme.accentTeal,
        route: [Offset(size.width * 0.48, size.height * 0.31), Offset(size.width * 0.48, size.height * 0.21)],
      ),
      (
        rect: Rect.fromLTWH(size.width * 0.04, size.height * 0.56, size.width * 0.21, size.height * 0.23),
        label: 'Zone B\nSouth Bay',
        color: AppTheme.seed,
        route: [
          Offset(size.width * 0.31, size.height * 0.56),
          Offset(size.width * 0.25, size.height * 0.65),
        ],
      ),
      (
        rect: Rect.fromLTWH(size.width * 0.72, size.height * 0.32, size.width * 0.24, size.height * 0.34),
        label: 'Zone C\nEast Lawn',
        color: AppTheme.accentIndigo,
        route: [Offset(size.width * 0.65, size.height * 0.49), Offset(size.width * 0.72, size.height * 0.49)],
      ),
    ];

    for (var i = 0; i < zones.length; i++) {
      final zone = zones[i];
      final isSelected = i == selectedZoneIndex;

      // Safe walking path
      final pathPaint = Paint()
        ..color = zone.color.withValues(alpha: isSelected ? 1.0 : 0.42)
        ..strokeWidth = isSelected ? 5.5 : 3.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(zone.route.first, zone.route.last, pathPaint);

      // Assembly zone rectangle
      final zr = RRect.fromRectAndRadius(zone.rect, const Radius.circular(14));
      canvas.drawRRect(
        zr,
        Paint()..color = zone.color.withValues(alpha: isSelected ? 0.24 : 0.10),
      );
      canvas.drawRRect(
        zr,
        Paint()
          ..color = zone.color.withValues(alpha: isSelected ? 1.0 : 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 2.6 : 1.4,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: zone.label,
          style: TextStyle(
            color: isSelected ? (isDark ? Colors.white : zone.color) : (isDark ? Colors.white70 : const Color(0xFF334155)),
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: zone.rect.width - 8);
      tp.paint(canvas, Offset(zone.rect.center.dx - tp.width / 2, zone.rect.center.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _CampusSafeExitPainter oldDelegate) {
    return oldDelegate.selectedZoneIndex != selectedZoneIndex || oldDelegate.isDark != isDark;
  }
}
