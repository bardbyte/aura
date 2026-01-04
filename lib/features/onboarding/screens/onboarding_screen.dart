import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../home/screens/home_screen.dart';

/// Zero-UI Onboarding - 3 taps to chat
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _currentPage = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _completeOnboarding() {
    final box = Hive.box(AppConfig.storageBoxName);
    box.put('onboarding_completed', true);
    AppNavigator.pushReplacement(context, const HomeScreen());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.3),
            radius: 1.5,
            colors: [
              Color(0xFF1a1a2e),
              Color(0xFF0a0a0f),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: _completeOnboarding,
                  child: Text(
                    l10n.skip,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),

              // Page content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (page) {
                    setState(() => _currentPage = page);
                  },
                  children: [
                    _buildPage1(l10n),
                    _buildPage2(l10n),
                    _buildPage3(l10n),
                  ],
                ),
              ),

              // Page indicators
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    final isActive = index == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: isActive ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        gradient: isActive ? AppTheme.primaryGradient : null,
                        color: isActive ? null : AppTheme.textMuted.withOpacity(0.3),
                      ),
                    );
                  }),
                ),
              ),

              // Continue button
              Padding(
                padding: const EdgeInsets.all(24),
                child: GlassButton(
                  text: _currentPage == 2 ? l10n.onboardingCta : l10n.continueText,
                  onPressed: _nextPage,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage1(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Avatar
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryPurple.withOpacity(0.4),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Center(
              child: Text(
                '👋',
                style: TextStyle(fontSize: 64),
              ),
            ),
          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

          const SizedBox(height: 48),

          // Title
          Text(
            l10n.welcomeTitle,
            style: Theme.of(context).textTheme.displayMedium,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),

          const SizedBox(height: 16),

          // Subtitle
          Text(
            l10n.welcomeSubtitle,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textSecondary,
                ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildPage2(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Feature cards
          _buildFeatureCard(
            icon: '💬',
            title: l10n.get('action_whatsapp'),
            description: l10n.get('action_whatsapp_desc'),
            color: AppTheme.primaryPurple,
          ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.2, end: 0),

          const SizedBox(height: 16),

          _buildFeatureCard(
            icon: '📄',
            title: l10n.get('action_document'),
            description: l10n.get('action_document_desc'),
            color: AppTheme.accentCyan,
          ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.2, end: 0),

          const SizedBox(height: 16),

          _buildFeatureCard(
            icon: '🎤',
            title: 'Voice First',
            description: l10n.get('voice_hint'),
            color: AppTheme.accentPink,
          ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildPage3(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Regional flags
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildRegionCard(
                flag: '🇧🇷',
                country: 'Brasil',
                address: 'Você',
              ).animate().fadeIn(delay: 100.ms).scale(),
              const SizedBox(width: 24),
              _buildRegionCard(
                flag: '🇲🇽',
                country: 'México',
                address: 'Tú',
              ).animate().fadeIn(delay: 200.ms).scale(),
            ],
          ),

          const SizedBox(height: 48),

          Text(
            l10n.isBrazil
                ? 'Pronta para ajudar você!'
                : '¡Lista para ayudarte!',
            style: Theme.of(context).textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: 16),

          Text(
            l10n.isBrazil
                ? 'Uma assistente que entende o seu idioma e sua cultura'
                : 'Una asistente que entiende tu idioma y tu cultura',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textSecondary,
                ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 500.ms),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required String icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return GlassContainer(
      padding: const EdgeInsets.all(20),
      borderColor: color.withOpacity(0.3),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: color.withOpacity(0.2),
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegionCard({
    required String flag,
    required String country,
    required String address,
  }) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        children: [
          Text(flag, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            country,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '"$address"',
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
