import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:signup_adventure/screens/success_screen.dart';
import '../widgets/progress_tracker.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedAvatar;

  double _progress = 0.0;
  double _passwordStrength = 0.0;
  bool _hidePassword = true;

  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bounceAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  // ------------------- FORM HELPERS -------------------

  void _updateProgress() {
    double progress = 0.0;
    if (_name.text.trim().isNotEmpty) progress += 0.25;
    if (_email.text.trim().isNotEmpty) progress += 0.25;
    if (_password.text.trim().isNotEmpty) progress += 0.25;
    if (_selectedAvatar != null && _selectedDate != null) progress += 0.25;
    setState(() => _progress = progress);
  }

  void _checkPasswordStrength(String value) {
    double strength = 0;
    if (value.isEmpty) {
      strength = 0;
    } else if (value.length < 6) {
      strength = 0.25;
    } else if (value.contains(RegExp(r'[A-Z]')) &&
        value.contains(RegExp(r'[0-9]'))) {
      strength = 0.75;
    } else if (value.length > 8 &&
        value.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) {
      strength = 1.0;
    } else {
      strength = 0.5;
    }
    setState(() => _passwordStrength = strength);
  }

  Color _passwordStrengthColor() {
    if (_passwordStrength >= 0.75) return Colors.green;
    if (_passwordStrength >= 0.5) return Colors.orange;
    return Colors.red;
  }

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1980),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _updateProgress();
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      _bounceController.forward(from: 0.0);
      HapticFeedback.heavyImpact();
      return;
    }

    bool strongPass = _passwordStrength >= 0.75;
    bool allFields = _progress >= 1.0;
    bool earlyBird = DateTime.now().hour < 12;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SuccessScreen(
          name: _name.text.trim(),
          avatarPath: _selectedAvatar ?? 'assets/avatars/avatar1.png',
          strongPassword: strongPass,
          completedAllFields: allFields,
          earlyBird: earlyBird,
        ),
      ),
    );
  }

  // ------------------- AVATAR SELECTOR -------------------

  Widget _buildAvatarSelector() {
    final avatars = [
      'assets/avatars/avatar1.png',
      'assets/avatars/avatar2.png',
      'assets/avatars/avatar3.png',
      'assets/avatars/avatar4.png',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: avatars.map((path) {
          final isSelected = _selectedAvatar == path;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedAvatar = path;
                _updateProgress();
                HapticFeedback.lightImpact();
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isSelected ? Colors.pinkAccent : Colors.grey,
                  width: isSelected ? 4 : 2,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  if (isSelected)
                    BoxShadow(
                      color: Colors.pinkAccent.withOpacity(0.5),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                ],
              ),
              child: CircleAvatar(
                backgroundImage: AssetImage(path),
                radius: isSelected ? 42 : 36,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ------------------- UI BUILD -------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Signup Adventure",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF7F00FF), Color(0xFFE100FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: AnimatedBuilder(
          animation: _bounceAnimation,
          builder: (context, child) {
            final offsetY = -5 * _bounceAnimation.value;
            return Transform.translate(
              offset: Offset(0, offsetY),
              child: child,
            );
          },
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      onChanged: _updateProgress,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            "Choose Your Avatar",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildAvatarSelector(),
                          const SizedBox(height: 25),

                          // Full Name
                          TextFormField(
                            controller: _name,
                            decoration: const InputDecoration(
                              labelText: 'Full Name',
                              prefixIcon: Icon(Icons.person),
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => v == null || v.trim().isEmpty
                                ? 'Enter your name!'
                                : null,
                          ),
                          const SizedBox(height: 16),

                          // Email
                          TextFormField(
                            controller: _email,
                            decoration: const InputDecoration(
                              labelText: 'Email Address',
                              prefixIcon: Icon(Icons.email),
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Email is required!';
                              }
                              if (!v.contains('@')) {
                                return 'Invalid email format!';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Password
                          TextFormField(
                            controller: _password,
                            obscureText: _hidePassword,
                            onChanged: _checkPasswordStrength,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock),
                              border: const OutlineInputBorder(),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _hidePassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                                onPressed: () => setState(
                                  () => _hidePassword = !_hidePassword,
                                ),
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Enter your password!';
                              }
                              if (v.length < 6) return 'Too short!';
                              return null;
                            },
                          ),
                          const SizedBox(height: 8),

                          // Password Strength
                          LinearProgressIndicator(
                            value: _passwordStrength,
                            color: _passwordStrengthColor(),
                            backgroundColor: Colors.grey[300],
                            minHeight: 6,
                          ),
                          const SizedBox(height: 16),

                          // Date Picker
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _selectedDate == null
                                      ? "Select your birth date"
                                      : "Birthday: ${_selectedDate!.toLocal().toString().split(' ')[0]}",
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.calendar_today),
                                color: Colors.deepPurple,
                                onPressed: _pickDate,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Progress Tracker
                          ProgressTracker(progress: _progress),
                          const SizedBox(height: 30),

                          // Submit Button
                          ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.pinkAccent,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 4,
                            ),
                            child: const Text(
                              "Complete Signup",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
