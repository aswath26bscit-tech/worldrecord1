import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class _FloorProgress {
  const _FloorProgress({
    required this.floor,
    required this.warden,
    required this.zone,
    required this.cleared,
    required this.total,
    required this.color,
  });

  final String floor;
  final String warden;
  final String zone;
  final int cleared;
  final int total;
  final Color color;

  double get ratio => total == 0 ? 1.0 : cleared / total;
  bool get isClear => cleared >= total;

  _FloorProgress copyWith({int? cleared}) {
    return _FloorProgress(
      floor: floor,
      warden: warden,
      zone: zone,
      cleared: cleared ?? this.cleared,
      total: total,
      color: color,
    );
  }
}

class EvacuationProgressTrackerCard extends StatefulWidget {
  const EvacuationProgressTrackerCard({super.key});

  @override
  State<EvacuationProgressTrackerCard> createState() =>
      _EvacuationProgressTrackerCardState();
}

class _EvacuationProgressTrackerCardState
    extends State<EvacuationProgressTrackerCard> {
  Timer? _timer;
  int _elapsedSeconds = 112;
  bool _running = false;
  late List<_FloorProgress> _floors;

  @override
  void initState() {
    super.initState();
    _floors = _seedFloors();
  }

  static List<_FloorProgress> _seedFloors() => const [
        _FloorProgress(
          floor: 'Floor 1 — Lobby & People Ops',
          warden: 'Meera Krishnan',
          zone: 'Zone C',
          cleared: 38,
          total: 38,
          color: AppTheme.accentTeal,
        ),
        _FloorProgress(
          floor: 'Floor 2 — Product & Design',
          warden: 'Arjun Nair',
          zone: 'Zone A',
          cleared: 41,
          total: 52,
          color: AppTheme.accentIndigo,
        ),
        _FloorProgress(
          floor: 'Floor 3 — Engineering & QA',
          warden: 'Divya Sharma',
          zone: 'Zone B',
          cleared: 36,
          total: 52,
          color: AppTheme.accentAmber,
        ),
      ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _totalCleared => _floors.fold(0, (sum, f) => sum + f.cleared);
  int get _totalPeople => _floors.fold(0, (sum, f) => sum + f.total);
  double get _overallRatio =>
      _totalPeople == 0 ? 1.0 : _totalCleared / _totalPeople;

  String get _formattedTime {
    final mins = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsedSeconds++);
    });
  }

  void _resetDrill() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _elapsedSeconds = 0;
      _floors = _floors.map((f) => f.copyWith(cleared: 0)).toList();
    });
  }

  void _incrementFloor(int index, int delta) {
    setState(() {
      final f = _floors[index];
      final next = (f.cleared + delta).clamp(0, f.total);
      _floors = [
        for (var i = 0; i < _floors.length; i++)
          i == index ? f.copyWith(cleared: next) : _floors[i],
      ];
    });
  }

  void _markFloorClear(int index) {
    setState(() {
      final f = _floors[index];
      _floors = [
        for (var i = 0; i < _floors.length; i++)
          i == index ? f.copyWith(cleared: f.total) : _floors[i],
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final percent = (_overallRatio * 100).round();
    final allClear = _totalCleared >= _totalPeople;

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
                    color: (allClear ? AppTheme.accentTeal : AppTheme.accentIndigo)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.track_changes_rounded,
                    color: allClear ? AppTheme.accentTeal : AppTheme.accentIndigo,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Evacuation Progress Tracker',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        allClear
                            ? 'All floors evacuated & accounted safe'
                            : '$_totalCleared of $_totalPeople evacuated ($percent%)',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: (_running ? AppTheme.accentRose : AppTheme.seed)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.timer_rounded,
                        size: 15,
                        color: _running ? AppTheme.accentRose : AppTheme.seed,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formattedTime,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: _running ? AppTheme.accentRose : AppTheme.seed,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: _overallRatio,
                minHeight: 10,
                backgroundColor: colors.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  allClear ? AppTheme.accentTeal : AppTheme.accentIndigo,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: _toggleTimer,
                  icon: Icon(
                    _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 18,
                  ),
                  label: Text(_running ? 'Pause Timer' : 'Start Timer'),
                ),
                OutlinedButton.icon(
                  onPressed: _resetDrill,
                  icon: const Icon(Icons.restart_alt_rounded, size: 17),
                  label: const Text('Reset Drill'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < _floors.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _FloorProgressTile(
                data: _floors[i],
                onAddFive: () => _incrementFloor(i, 5),
                onMarkClear: () => _markFloorClear(i),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FloorProgressTile extends StatelessWidget {
  const _FloorProgressTile({
    required this.data,
    required this.onAddFive,
    required this.onMarkClear,
  });

  final _FloorProgress data;
  final VoidCallback onAddFive;
  final VoidCallback onMarkClear;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pct = (data.ratio * 100).round();
    final barColor = data.isClear ? AppTheme.accentTeal : data.color;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0E1520) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: data.isClear
              ? AppTheme.accentTeal.withValues(alpha: 0.4)
              : (isDark ? const Color(0xFF243041) : const Color(0xFFE2E8F0)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.floor,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Warden: ${data.warden} • ${data.zone}',
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: barColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  data.isClear ? 'Cleared' : '${data.cleared}/${data.total} ($pct%)',
                  style: TextStyle(
                    color: barColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: data.ratio,
              minHeight: 7,
              backgroundColor: colors.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          if (!data.isClear) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: onAddFive,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text('+5 Evacuated'),
                ),
                const SizedBox(width: 4),
                TextButton.icon(
                  onPressed: onMarkClear,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    foregroundColor: AppTheme.accentTeal,
                  ),
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                  label: const Text('Mark Clear'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
