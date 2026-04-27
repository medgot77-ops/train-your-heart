import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'home_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _storage = StorageService();

  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _weightCtrl = TextEditingController(text: '70');
  final _ageCtrl = TextEditingController(text: '25');
  final _goalCtrl = TextEditingController(text: '3.0');

  bool _isSignUp = true;
  bool _loading = false;
  UserProfile? _existing;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    final p = await _storage.loadProfile();
    if (p != null && mounted) {
      setState(() {
        _existing = p;
        _isSignUp = false;
        _usernameCtrl.text = p.username;
        _emailCtrl.text = p.email;
      });
    }
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _weightCtrl.dispose();
    _ageCtrl.dispose();
    _goalCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    if (_isSignUp) {
      final profile = UserProfile(
        username: _usernameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        weightKg: double.tryParse(_weightCtrl.text) ?? 70,
        age: int.tryParse(_ageCtrl.text) ?? 25,
        dailyGoalKm: double.tryParse(_goalCtrl.text) ?? 3.0,
      );
      await _storage.saveProfile(profile);
      await _storage.setLoggedIn(true);
    } else {
      if (_existing == null ||
          _existing!.email != _emailCtrl.text.trim() ||
          _existing!.password != _passwordCtrl.text) {
        setState(() => _loading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Identifiants invalides')),
          );
        }
        return;
      }
      await _storage.setLoggedIn(true);
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                const Center(
                  child: Icon(
                    Icons.favorite,
                    size: 80,
                    color: AppColors.stravaOrange,
                  ),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'TRAIN YOUR HEART',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'Run. Track. Progress.',
                    style: TextStyle(
                      color: AppColors.subtleGrey,
                      fontSize: 14,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                if (_isSignUp)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      controller: _usernameCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Nom d\'utilisateur'),
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Requis'
                          : null,
                    ),
                  ),
                TextFormField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      (v == null || !v.contains('@')) ? 'Email invalide' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordCtrl,
                  decoration: const InputDecoration(labelText: 'Mot de passe'),
                  obscureText: true,
                  validator: (v) =>
                      (v == null || v.length < 4) ? 'Min 4 caractères' : null,
                ),
                if (_isSignUp) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _weightCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Poids (kg)'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _ageCtrl,
                          decoration: const InputDecoration(labelText: 'Âge'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _goalCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Objectif quotidien (km)'),
                    keyboardType: TextInputType.number,
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text(_isSignUp ? 'CRÉER MON COMPTE' : 'SE CONNECTER'),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => setState(() => _isSignUp = !_isSignUp),
                  child: Text(
                    _isSignUp
                        ? 'J\'ai déjà un compte'
                        : 'Créer un nouveau compte',
                    style: const TextStyle(color: AppColors.stravaOrange),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
