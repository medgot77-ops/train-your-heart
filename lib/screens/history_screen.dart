import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/run.dart';
import '../services/storage_service.dart';
import '../theme.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _storage = StorageService();
  List<Run> _runs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await _storage.loadRuns();
    if (!mounted) return;
    setState(() {
      _runs = r;
      _loading = false;
    });
  }

  String _fmtDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    if (h > 0) return '${h}h ${m}m';
    if (m > 0) return '${m}m ${s}s';
    return '${s}s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HISTORIQUE')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _runs.isEmpty
              ? _EmptyState()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _runs.length,
                    itemBuilder: (_, i) {
                      final r = _runs[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.directions_run,
                                        color: AppColors.stravaOrange),
                                    const SizedBox(width: 8),
                                    Text(
                                      DateFormat('EEEE d MMM, HH:mm', 'fr_FR')
                                          .format(r.startTime),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 24),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _Stat(
                                      label: 'Distance',
                                      value:
                                          '${r.distanceKm.toStringAsFixed(2)} km',
                                    ),
                                    _Stat(
                                      label: 'Durée',
                                      value: _fmtDuration(r.duration),
                                    ),
                                    _Stat(
                                      label: 'Vitesse',
                                      value:
                                          '${r.averageSpeedKmh.toStringAsFixed(1)} km/h',
                                    ),
                                    _Stat(
                                      label: 'Kcal',
                                      value:
                                          r.caloriesBurned.toStringAsFixed(0),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: AppColors.subtleGrey,
            fontSize: 10,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.directions_run, size: 64, color: AppColors.subtleGrey),
          SizedBox(height: 16),
          Text(
            'Aucune course pour l\'instant',
            style: TextStyle(color: AppColors.subtleGrey, fontSize: 16),
          ),
          SizedBox(height: 8),
          Text(
            'Lancez votre première course !',
            style: TextStyle(color: AppColors.subtleGrey, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
