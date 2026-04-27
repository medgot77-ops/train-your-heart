import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'run_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  final _storage = StorageService();
  UserProfile _profile = UserProfile.empty;
  double _todayKm = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final p = await _storage.loadProfile();
    final km = await _storage.todaysDistanceKm();
    if (!mounted) return;
    setState(() {
      _profile = p ?? UserProfile.empty;
      _todayKm = km;
      _loading = false;
    });
  }

  Future<void> _startRun() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RunScreen(weightKg: _profile.weightKg),
      ),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final goal = _profile.dailyGoalKm;
    final progress = goal <= 0 ? 0.0 : (_todayKm / goal).clamp(0.0, 1.0);
    final completed = _todayKm >= goal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TRAIN YOUR HEART'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Bonjour${_profile.username.isNotEmpty ? ', ${_profile.username}' : ''}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Prêt pour aujourd\'hui ?',
              style: TextStyle(color: AppColors.subtleGrey, fontSize: 14),
            ),
            const SizedBox(height: 24),
            _GoalCard(
              goalKm: goal,
              todayKm: _todayKm,
              progress: progress,
              completed: completed,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 60,
              child: ElevatedButton.icon(
                onPressed: _startRun,
                icon: const Icon(Icons.play_arrow, size: 32),
                label: const Text('COMMENCER UNE COURSE'),
              ),
            ),
            const SizedBox(height: 24),
            const _MotivationCard(),
          ],
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final double goalKm;
  final double todayKm;
  final double progress;
  final bool completed;
  const _GoalCard({
    required this.goalKm,
    required this.todayKm,
    required this.progress,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  completed ? Icons.check_circle : Icons.flag,
                  color: AppColors.stravaOrange,
                ),
                const SizedBox(width: 8),
                const Text(
                  'OBJECTIF DU JOUR',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  todayKm.toStringAsFixed(2),
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  ' / ${goalKm.toStringAsFixed(1)} km',
                  style: const TextStyle(
                    fontSize: 20,
                    color: AppColors.subtleGrey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.stravaOrange),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              completed
                  ? 'Objectif atteint ! Excellent travail.'
                  : '${(goalKm - todayKm).toStringAsFixed(2)} km restants',
              style: TextStyle(
                color: completed
                    ? AppColors.stravaOrange
                    : AppColors.subtleGrey,
                fontWeight:
                    completed ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MotivationCard extends StatelessWidget {
  const _MotivationCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(Icons.bolt, color: AppColors.stravaOrange, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Un pas à la fois',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Chaque course compte. Reste concentré sur ton objectif.',
                    style: TextStyle(
                      color: AppColors.subtleGrey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
