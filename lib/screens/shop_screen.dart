import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

/// The shop screen for in-app purchases.
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.gameBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Shop',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    // Coin balance
                    Consumer<IAPService>(
                      builder: (context, iap, child) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.goldGradient,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.monetization_on,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                iap.coins.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Consumer<IAPService>(
                  builder: (context, iap, child) {
                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // Power-ups section
                        _buildSectionTitle('Power-Ups'),
                        const SizedBox(height: 12),
                        _buildPowerUpCard(
                          context,
                          'Hint Pack',
                          '10 hints to help find matches',
                          Icons.lightbulb_outline,
                          iap.hintCount,
                          '\$0.99',
                          AppColors.primaryGradient,
                          () {},
                          0,
                        ),
                        _buildPowerUpCard(
                          context,
                          'Shuffle Pack',
                          '5 shuffles to refresh the board',
                          Icons.shuffle,
                          iap.shuffleCount,
                          '\$0.99',
                          AppColors.secondaryGradient,
                          () {},
                          100,
                        ),
                        _buildPowerUpCard(
                          context,
                          'Time Boost',
                          '3 extra time power-ups',
                          Icons.timer,
                          iap.extraTimeCount,
                          '\$1.49',
                          AppColors.accentGradient,
                          () {},
                          200,
                        ),

                        const SizedBox(height: 24),

                        // Coin packs section
                        _buildSectionTitle('Coin Packs'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildCoinPackCard(
                                '500',
                                '\$1.99',
                                AppColors.goldGradient,
                                () {},
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildCoinPackCard(
                                '1,500',
                                '\$4.99',
                                AppColors.goldGradient,
                                () {},
                                bonus: '+10%',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildCoinPackCard(
                          '5,000',
                          '\$14.99',
                          AppColors.goldGradient,
                          () {},
                          bonus: '+25%',
                          isLarge: true,
                        ),

                        const SizedBox(height: 24),

                        // Premium section
                        _buildSectionTitle('Premium'),
                        const SizedBox(height: 12),
                        _buildPremiumCard(
                          context,
                          iap.adsRemoved,
                          iap.hasPremium,
                        ),

                        const SizedBox(height: 24),

                        // Restore purchases
                        Center(
                          child: TextButton(
                            onPressed: () => iap.restorePurchases(),
                            child: const Text(
                              'Restore Purchases',
                              style: TextStyle(
                                color: Colors.white70,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildPowerUpCard(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    int count,
    String price,
    LinearGradient gradient,
    VoidCallback onBuy,
    int delayMs,
  ) {
    return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Owned: $count',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GradientButton(
                      text: price,
                      height: 36,
                      gradient: gradient,
                      onPressed: onBuy,
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(
          duration: const Duration(milliseconds: 400),
          delay: Duration(milliseconds: delayMs),
        )
        .slideX(
          begin: 0.1,
          end: 0,
          duration: const Duration(milliseconds: 400),
          delay: Duration(milliseconds: delayMs),
        );
  }

  Widget _buildCoinPackCard(
    String coins,
    String price,
    LinearGradient gradient,
    VoidCallback onBuy, {
    String? bonus,
    bool isLarge = false,
  }) {
    return Container(
      height: isLarge ? 100 : 80,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onBuy,
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.monetization_on,
                          color: Colors.white,
                          size: 24,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          coins,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isLarge ? 28 : 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      price,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (bonus != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      bonus,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumCard(
    BuildContext context,
    bool adsRemoved,
    bool hasPremium,
  ) {
    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star, color: Colors.yellow, size: 28),
                  SizedBox(width: 8),
                  Text(
                    'Premium Bundle',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.star, color: Colors.yellow, size: 28),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                '• Remove all ads forever\n'
                '• 10 of each power-up\n'
                '• Exclusive badge',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              if (hasPremium)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'OWNED',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              else
                GradientButton(
                  text: '\$9.99',
                  icon: Icons.shopping_cart,
                  gradient: AppColors.goldGradient,
                  onPressed: () {},
                ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: const Duration(milliseconds: 600))
        .scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1, 1),
          duration: const Duration(milliseconds: 600),
        );
  }
}
