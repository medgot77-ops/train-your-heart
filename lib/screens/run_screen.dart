import 'package:flutter/material.dart';
import '../models/run.dart';
import '../services/run_tracker.dart';
import '../services/storage_service.dart';
import '../theme.dart';

class RunScreen extends StatefulWidget {
  final double weightKg;
  const RunScreen({super.key, required this.weightKg});

  @override
  State<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends State<RunScreen> {
  late final RunTracker _tracker;
  final _storage = StorageService();

  @override
  void initState() {
    super.initState();
    _tracker = RunTracker(weightKg: widget.weightKg);
    _tracker.addListener(_onUpdate);
    _tracker.start();
  }

  void _onUpdate() => setState(() {});

  @override
  void dispose() {
    _tracker.removeListener(_onUpdate);
    _tracker.dispose();
    super.dispose();
  }

  Future<void> _stopAndSave() async {
    if (_tracker.duration.inSeconds < 3) {
      await _tracker.stop();
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Terminer la course ?'),
        content: const Text('Votre activité sera sauvegardée.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Terminer',
                style: TextStyle(color: AppColors.stravaOrange)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    await _tracker.stop();
    final run = Run(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startTime: _tracker.startTime ?? DateTime.now(),
      duration: _tracker.duration,
      distanceMeters: _tracker.distanceMeters,
      caloriesBurned: _tracker.caloriesBurned,
      averageSpeedKmh: _tracker.averageSpeedKmh,
    );
    await _storage.addRun(run);
    if (mounted) Navigator.of(context).pop();
  }

  String _fmtDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: _stopAndSave,
                  ),
                  const Spacer(),
                  if (_tracker.isPaused)
                    const Chip(
                      backgroundColor: Colors.white12,
                      label: Text('EN PAUSE'),
                    ),
                ],
              ),
              const SizedBox(height: 40),
              const Text(
                'DURÉE',
                style: TextStyle(
                  color: AppColors.subtleGrey,
                  letterSpacing: 2,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _fmtDuration(_tracker.duration),
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 40),
              _BigMetric(
                label: 'DISTANCE',
                value: _tracker.distanceKm.toStringAsFixed(2),
                unit: 'km',
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      label: 'VITESSE',
                      value: _tracker.currentSpeedKmh.toStringAsFixed(1),
                      unit: 'km/h',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricTile(
                      label: 'CALORIES',
                      value: _tracker.caloriesBurned.toStringAsFixed(0),
                      unit: 'kcal',
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CircleButton(
                    icon: _tracker.isPaused ? Icons.play_arrow : Icons.pause,
                    color: Colors.white24,
                    onTap: () =>
                        _tracker.isPaused ? _tracker.resume() : _tracker.pause(),
                  ),
                  _CircleButton(
                    icon: Icons.stop,
                    color: AppColors.stravaOrange,
                    size: 84,
                    onTap: _stopAndSave,
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _BigMetric extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  const _BigMetric({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.subtleGrey,
            letterSpacing: 2,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 72,
                fontWeight: FontWeight.w900,
                color: AppColors.stravaOrange,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              unit,
              style: const TextStyle(
                color: AppColors.subtleGrey,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  const _MetricTile({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.subtleGrey,
                letterSpacing: 1.2,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: const TextStyle(
                    color: AppColors.subtleGrey,
                    fontSize: 12,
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

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback onTap;
  const _CircleButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.5),
      ),
    );
  }
}
