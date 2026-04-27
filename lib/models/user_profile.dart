class UserProfile {
  final String username;
  final String email;
  final String password;
  final double weightKg;
  final int age;
  final double dailyGoalKm;

  const UserProfile({
    required this.username,
    required this.email,
    required this.password,
    required this.weightKg,
    required this.age,
    required this.dailyGoalKm,
  });

  UserProfile copyWith({
    String? username,
    String? email,
    String? password,
    double? weightKg,
    int? age,
    double? dailyGoalKm,
  }) {
    return UserProfile(
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      weightKg: weightKg ?? this.weightKg,
      age: age ?? this.age,
      dailyGoalKm: dailyGoalKm ?? this.dailyGoalKm,
    );
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'email': email,
        'password': password,
        'weightKg': weightKg,
        'age': age,
        'dailyGoalKm': dailyGoalKm,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        username: json['username'] as String,
        email: json['email'] as String,
        password: json['password'] as String,
        weightKg: (json['weightKg'] as num).toDouble(),
        age: json['age'] as int,
        dailyGoalKm: (json['dailyGoalKm'] as num).toDouble(),
      );

  static const empty = UserProfile(
    username: '',
    email: '',
    password: '',
    weightKg: 70,
    age: 25,
    dailyGoalKm: 3.0,
  );
}
