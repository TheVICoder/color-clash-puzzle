import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'shop_screen.dart';

/// The home screen of the game.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.gameBackgroundGradient,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Animated background particles
              ...List.generate(20, (index) => _buildFloatingParticle(index)),

              // Main content
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),

                      // Game title
                      _buildTitle(),

                      const SizedBox(height: 60),

                      // Menu buttons
                      _buildMenuButtons(context),

                      const SizedBox(height: 40),

                      // Bottom buttons
                      _buildBottomButtons(context),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Settings button
              Positioned(
                top: 16,
                right: 16,
                child: AnimatedIconButton(
                  icon: Icons.settings,
                  onPressed: () => _navigateToSettings(context),
                  tooltip: 'Settings',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingParticle(int index) {
    final colors = [
      Colors.purple.withOpacity(0.3),
      Colors.blue.withOpacity(0.3),
      Colors.pink.withOpacity(0.3),
      Colors.cyan.withOpacity(0.3),
    ];

    return Positioned(
      left: (index * 47) % MediaQuery.of(context).size.width,
      top: (index * 73) % MediaQuery.of(context).size.height,
      child: AnimatedBuilder(
        animation: _bgController,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(
              10 *
                  (index % 2 == 0 ? 1 : -1) *
                  (0.5 + 0.5 * (_bgController.value * 2 - 1).abs()),
              20 *
                  (0.5 +
                      0.5 *
                          ((_bgController.value + index / 20) % 1 * 2 - 1)
                              .abs()),
            ),
            child: Container(
              width: 10 + (index % 10).toDouble(),
              height: 10 + (index % 10).toDouble(),
              decoration: BoxDecoration(
                color: colors[index % colors.length],
                shape: BoxShape.circle,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        ShaderMask(
              shaderCallback: (bounds) =>
                  AppColors.goldGradient.createShader(bounds),
              child: const Text(
                'COLOR CLASH',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 4,
                ),
              ),
            )
            .animate()
            .fadeIn(duration: const Duration(milliseconds: 800))
            .slideY(begin: -0.5, end: 0),
        const SizedBox(height: 8),
        ShaderMask(
              shaderCallback: (bounds) =>
                  AppColors.primaryGradient.createShader(bounds),
              child: const Text(
                'PUZZLE',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 8,
                ),
              ),
            )
            .animate()
            .fadeIn(
              duration: const Duration(milliseconds: 800),
              delay: const Duration(milliseconds: 200),
            )
            .slideY(begin: 0.5, end: 0),
      ],
    );
  }

  Widget _buildMenuButtons(BuildContext context) {
    return Column(
      children: [
        GradientButton(
          text: 'Single Player',
          icon: Icons.person,
          gradient: AppColors.primaryGradient,
          width: 280,
          onPressed: () =>
              _showDifficultyDialog(context, GameMode.singlePlayer),
        ),
        const SizedBox(height: 16),
        GradientButton(
          text: 'VS Computer',
          icon: Icons.smart_toy,
          gradient: AppColors.secondaryGradient,
          width: 280,
          onPressed: () => _showDifficultyDialog(context, GameMode.vsComputer),
        ),
      ],
    ).animate().fadeIn(
      duration: const Duration(milliseconds: 600),
      delay: const Duration(milliseconds: 400),
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSmallButton(
          icon: Icons.bar_chart,
          label: 'Stats',
          onTap: () => _navigateToStats(context),
        ),
        const SizedBox(width: 24),
        _buildSmallButton(
          icon: Icons.shopping_bag,
          label: 'Shop',
          onTap: () => _navigateToShop(context),
        ),
      ],
    ).animate().fadeIn(
      duration: const Duration(milliseconds: 600),
      delay: const Duration(milliseconds: 600),
    );
  }

  Widget _buildSmallButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDifficultyDialog(BuildContext context, GameMode mode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Select Difficulty',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: Difficulty.values.map((difficulty) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GradientButton(
                text: difficulty.displayName,
                width: double.infinity,
                height: 48,
                gradient: _getDifficultyGradient(difficulty),
                onPressed: () {
                  Navigator.pop(context);
                  _startGame(context, mode, difficulty);
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  LinearGradient _getDifficultyGradient(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.easy:
        return const LinearGradient(colors: [Colors.green, Colors.teal]);
      case Difficulty.medium:
        return const LinearGradient(colors: [Colors.orange, Colors.deepOrange]);
      case Difficulty.hard:
        return const LinearGradient(colors: [Colors.red, Colors.redAccent]);
    }
  }

  void _startGame(BuildContext context, GameMode mode, Difficulty difficulty) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            GameScreen(mode: mode, difficulty: difficulty),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  void _navigateToSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  void _navigateToStats(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const StatsScreen()),
    );
  }

  void _navigateToShop(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ShopScreen()),
    );
  }
}
