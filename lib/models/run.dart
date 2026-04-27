class Run {
  final String id;
  final DateTime startTime;
  final Duration duration;
  final double distanceMeters;
  final double caloriesBurned;
  final double averageSpeedKmh;

  Run({
    required this.id,
    required this.startTime,
    required this.duration,
    required this.distanceMeters,
    required this.caloriesBurned,
    required this.averageSpeedKmh,
  });

  double get distanceKm => distanceMeters / 1000.0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'startTime': startTime.toIso8601String(),
        'durationSeconds': duration.inSeconds,
        'distanceMeters': distanceMeters,
        'caloriesBurned': caloriesBurned,
        'averageSpeedKmh': averageSpeedKmh,
      };

  factory Run.fromJson(Map<String, dynamic> json) => Run(
        id: json['id'] as String,
        startTime: DateTime.parse(json['startTime'] as String),
        duration: Duration(seconds: json['durationSeconds'] as int),
        distanceMeters: (json['distanceMeters'] as num).toDouble(),
        caloriesBurned: (json['caloriesBurned'] as num).toDouble(),
        averageSpeedKmh: (json['averageSpeedKmh'] as num).toDouble(),
      );
}
