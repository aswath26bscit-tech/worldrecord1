import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/exit_route_models.dart';
import '../theme/app_theme.dart';

enum RouteDisplayMode {
  both('Both Routes'),
  primary('Primary'),
  alternate('Alternate');

  const RouteDisplayMode(this.label);

  final String label;
}

class ExitRouteMapCard extends StatefulWidget {
  const ExitRouteMapCard({super.key});

  @override
  State<ExitRouteMapCard> createState() => _ExitRouteMapCardState();
}

class _ExitRouteMapCardState extends State<ExitRouteMapCard> {
  int _selectedFloorIndex = 0;
  RouteDisplayMode _routeMode = RouteDisplayMode.both;

  OfficeFloorPlan get _floor => seedOfficeFloorPlans[_selectedFloorIndex];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final floor = _floor;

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
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppTheme.accentTeal.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.alt_route_rounded,
                    color: AppTheme.accentTeal,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Office Emergency Exit Routes',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        floor.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var i = 0; i < seedOfficeFloorPlans.length; i++)
                  ChoiceChip(
                    label: Text(seedOfficeFloorPlans[i].shortLabel),
                    selected: _selectedFloorIndex == i,
                    onSelected: (_) => setState(() => _selectedFloorIndex = i),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final mode in RouteDisplayMode.values) ...[
                    FilterChip(
                      label: Text(mode.label),
                      selected: _routeMode == mode,
                      onSelected: (_) => setState(() => _routeMode = mode),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0E1520) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark ? const Color(0xFF243041) : const Color(0xFFE2E8F0),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _FloorPlanPainter(
                                floor: floor,
                                routeMode: _routeMode,
                                isDark: isDark,
                              ),
                            ),
                          ),
                          for (final marker in floor.markers)
                            Positioned(
                              left: (marker.position.dx * constraints.maxWidth) - 14,
                              top: (marker.position.dy * constraints.maxHeight) - 14,
                              child: Tooltip(
                                message: marker.label,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: marker.type.color,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: marker.type.color.withValues(alpha: 0.35),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    marker.type.icon,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                              ),
                            ),
                          // Start marker ("You are here" wing origin)
                          if (floor.primaryRoute.isNotEmpty)
                            Positioned(
                              left: (floor.primaryRoute.first.dx * constraints.maxWidth) - 9,
                              top: (floor.primaryRoute.first.dy * constraints.maxHeight) - 9,
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: AppTheme.accentIndigo,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 3),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Wrap(
              spacing: 14,
              runSpacing: 8,
              children: [
                _LegendDot(color: AppTheme.accentTeal, label: 'Primary Route'),
                _LegendDot(color: AppTheme.accentAmber, label: 'Alternate Route'),
                _LegendDot(color: AppTheme.accentIndigo, label: 'Start Point'),
                _LegendDot(color: Color(0xFF0284C7), label: 'AED'),
                _LegendDot(color: AppTheme.accentRose, label: 'Extinguisher'),
                _LegendDot(color: Color(0xFF64748B), label: 'No Elevator'),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _RouteInfoPill(
                    title: 'Primary Exit',
                    value: floor.primaryExitName,
                    detail: '${floor.primaryDistance} • ${floor.primaryTime}',
                    color: AppTheme.accentTeal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _RouteInfoPill(
                    title: 'Alternate Exit',
                    value: floor.alternateExitName,
                    detail: '${floor.alternateDistance} • ${floor.alternateTime}',
                    color: AppTheme.accentAmber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.flag_rounded, size: 16, color: colors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Assembly point: ${floor.assemblyPoint}',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onSurfaceVariant,
                    ),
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

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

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

class _RouteInfoPill extends StatelessWidget {
  const _RouteInfoPill({
    required this.title,
    required this.value,
    required this.detail,
    required this.color,
  });

  final String title;
  final String value;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _FloorPlanPainter extends CustomPainter {
  _FloorPlanPainter({
    required this.floor,
    required this.routeMode,
    required this.isDark,
  });

  final OfficeFloorPlan floor;
  final RouteDisplayMode routeMode;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    // Background blueprint grid
    final gridPaint = Paint()
      ..color = (isDark ? Colors.white : const Color(0xFF94A3B8)).withValues(alpha: 0.09)
      ..strokeWidth = 1;
    const gridSteps = 12;
    for (var i = 1; i < gridSteps; i++) {
      final x = size.width * (i / gridSteps);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    const ySteps = 8;
    for (var i = 1; i < ySteps; i++) {
      final y = size.height * (i / ySteps);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Outer building border
    final outerRect = Rect.fromLTWH(
      size.width * 0.03,
      size.height * 0.04,
      size.width * 0.94,
      size.height * 0.92,
    );
    final wallPaint = Paint()
      ..color = isDark ? const Color(0xFF475569) : const Color(0xFF64748B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    canvas.drawRRect(
      RRect.fromRectAndRadius(outerRect, const Radius.circular(12)),
      wallPaint,
    );

    // Draw rooms
    for (final room in floor.rooms) {
      final scaled = Rect.fromLTWH(
        room.rect.left * size.width,
        room.rect.top * size.height,
        room.rect.width * size.width,
        room.rect.height * size.height,
      );
      final fillPaint = Paint()
        ..color = room.isCore
            ? (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0))
            : (isDark ? const Color(0xFF1E293B) : Colors.white);
      final borderPaint = Paint()
        ..color = isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;

      final rrect = RRect.fromRectAndRadius(scaled, const Radius.circular(8));
      canvas.drawRRect(rrect, fillPaint);
      canvas.drawRRect(rrect, borderPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: room.label,
          style: TextStyle(
            color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
            fontSize: math.max(9.5, size.width * 0.019),
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 2,
        textAlign: TextAlign.center,
      )..layout(maxWidth: scaled.width - 8);

      textPainter.paint(
        canvas,
        Offset(
          scaled.center.dx - textPainter.width / 2,
          room.isCore ? scaled.top + 8 : scaled.center.dy - textPainter.height / 2,
        ),
      );
    }

    // Draw alternate route (dashed amber)
    if (routeMode == RouteDisplayMode.both || routeMode == RouteDisplayMode.alternate) {
      _drawRoute(
        canvas,
        size,
        floor.alternateRoute,
        AppTheme.accentAmber,
        dashed: true,
        strokeWidth: 3.4,
      );
    }

    // Draw primary route (solid teal with glow & arrows)
    if (routeMode == RouteDisplayMode.both || routeMode == RouteDisplayMode.primary) {
      _drawRoute(
        canvas,
        size,
        floor.primaryRoute,
        AppTheme.accentTeal,
        dashed: false,
        strokeWidth: 4.5,
      );
    }
  }

  void _drawRoute(
    Canvas canvas,
    Size size,
    List<Offset> points,
    Color color, {
    required bool dashed,
    required double strokeWidth,
  }) {
    if (points.length < 2) return;

    final scaled = points.map((p) => Offset(p.dx * size.width, p.dy * size.height)).toList();

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..strokeWidth = strokeWidth + 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()..moveTo(scaled.first.dx, scaled.first.dy);
    for (var i = 1; i < scaled.length; i++) {
      path.lineTo(scaled[i].dx, scaled[i].dy);
    }

    if (!dashed) {
      canvas.drawPath(path, glowPaint);
    }

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    if (dashed) {
      const dashLen = 8.0;
      const gapLen = 6.0;
      for (final metric in path.computeMetrics()) {
        var dist = 0.0;
        while (dist < metric.length) {
          final end = math.min(dist + dashLen, metric.length);
          canvas.drawPath(metric.extractPath(dist, end), linePaint);
          dist += dashLen + gapLen;
        }
      }
    } else {
      canvas.drawPath(path, linePaint);
    }

    // Draw directional arrowheads along the final segment
    final from = scaled[scaled.length - 2];
    final to = scaled.last;
    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const arrowLen = 10.0;
    const arrowSpread = 0.55;
    final arrowTip = Offset(
      to.dx - math.cos(angle) * 14,
      to.dy - math.sin(angle) * 14,
    );
    final p1 = Offset(
      arrowTip.dx - arrowLen * math.cos(angle - arrowSpread),
      arrowTip.dy - arrowLen * math.sin(angle - arrowSpread),
    );
    final p2 = Offset(
      arrowTip.dx - arrowLen * math.cos(angle + arrowSpread),
      arrowTip.dy - arrowLen * math.sin(angle + arrowSpread),
    );
    final arrowPath = Path()
      ..moveTo(arrowTip.dx, arrowTip.dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..close();
    canvas.drawPath(arrowPath, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _FloorPlanPainter oldDelegate) {
    return oldDelegate.floor.id != floor.id ||
        oldDelegate.routeMode != routeMode ||
        oldDelegate.isDark != isDark;
  }
}
