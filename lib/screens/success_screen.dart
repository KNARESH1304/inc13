import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'dart:math';

class SuccessScreen extends StatefulWidget {
  final String name;
  final String avatarPath;
  final bool strongPassword;
  final bool completedAllFields;
  final bool earlyBird;

  const SuccessScreen({
    super.key,
    required this.name,
    required this.avatarPath,
    required this.strongPassword,
    required this.completedAllFields,
    required this.earlyBird,
  });

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen>
    with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();

    // 🎉 Confetti setup
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 4));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _confettiController.play();
    });

    // ✨ Avatar glow animation
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  Widget _buildBadge(String title, IconData icon, Color color) {
    return Chip(
      avatar: Icon(icon, color: Colors.white),
      label: Text(title, style: const TextStyle(color: Colors.white)),
      backgroundColor: color,
      elevation: 3,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }

  List<Widget> _buildBadges() {
    final badges = <Widget>[];

    if (widget.strongPassword) {
      badges.add(_buildBadge(
          "Strong Password Master 🛡️", Icons.security, Colors.green));
    }
    if (widget.earlyBird) {
      badges.add(
          _buildBadge("Early Bird Special ☀️", Icons.alarm, Colors.orange));
    }
    if (widget.completedAllFields) {
      badges.add(_buildBadge("Profile Completer 🏅", Icons.check, Colors.blue));
    }
    if (badges.isEmpty) {
      badges.add(_buildBadge("Explorer 🚀", Icons.explore, Colors.purple));
    }

    return badges;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple.shade50,
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text('Adventure Complete!'),
        centerTitle: true,
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          // 🎉 Confetti overlay
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            emissionFrequency: 0.08,
            numberOfParticles: 40,
            gravity: 0.2,
            colors: const [
              Colors.red,
              Colors.blue,
              Colors.green,
              Colors.orange,
              Colors.purple
            ],
          ),

          // 🌟 Main content
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ✨ Animated glowing avatar
                AnimatedBuilder(
                  animation: _glowController,
                  builder: (context, child) {
                    final glow =
                        6 + (sin(_glowController.value * 2 * pi) * 6).abs();
                    return Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurpleAccent.withOpacity(0.5),
                            blurRadius: glow,
                            spreadRadius: glow / 2,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundImage: AssetImage(widget.avatarPath),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Personalized welcome
                Text(
                  "Welcome, ${widget.name}!",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 10),

                const Text(
                  "You’ve completed your signup adventure!",
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 20),

                // 🏅 Badges
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: _buildBadges(),
                ),
                const SizedBox(height: 30),

                // Replay button
                ElevatedButton.icon(
                  icon: const Icon(Icons.replay),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  label: const Text(
                    "Play Again!",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
