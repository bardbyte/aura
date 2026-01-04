import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../main.dart';
import '../../monetization/services/revenue_cat_service.dart';
import '../../monetization/screens/paywall_screen.dart';

/// Settings screen
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final subscription = ref.watch(subscriptionProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.5),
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
              // Header
              _buildHeader(context, l10n),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Subscription section
                    _buildSubscriptionCard(context, l10n, subscription),

                    const SizedBox(height: 24),

                    // Language section
                    _buildSectionTitle(l10n.language),
                    const SizedBox(height: 12),
                    _buildLanguageOptions(context, ref, locale),

                    const SizedBox(height: 24),

                    // App section
                    _buildSectionTitle(l10n.isBrazil ? 'Aplicativo' : 'Aplicación'),
                    const SizedBox(height: 12),
                    _buildSettingsItem(
                      icon: Iconsax.message_question,
                      title: l10n.help,
                      onTap: () {
                        // TODO: Open help center
                      },
                    ),
                    _buildSettingsItem(
                      icon: Iconsax.info_circle,
                      title: l10n.get('about'),
                      onTap: () {
                        _showAboutDialog(context, l10n);
                      },
                    ),
                    _buildSettingsItem(
                      icon: Iconsax.document_text,
                      title: l10n.get('terms'),
                      onTap: () {
                        // TODO: Open terms URL
                      },
                    ),
                    _buildSettingsItem(
                      icon: Iconsax.shield_tick,
                      title: l10n.get('privacy'),
                      onTap: () {
                        // TODO: Open privacy URL
                      },
                    ),

                    const SizedBox(height: 40),

                    // Version info
                    Center(
                      child: Text(
                        'Aura AI v1.0.0',
                        style: TextStyle(
                          color: AppTheme.textMuted.withOpacity(0.5),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          GlassContainer(
            borderRadius: 12,
            padding: const EdgeInsets.all(10),
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Iconsax.arrow_left,
              color: AppTheme.textPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Text(
            l10n.settings,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionCard(
    BuildContext context,
    AppLocalizations l10n,
    SubscriptionState subscription,
  ) {
    final isPremium = subscription.isPremium;

    return GlassContainer(
      padding: const EdgeInsets.all(20),
      borderColor: isPremium
          ? AppTheme.primaryPurple.withOpacity(0.5)
          : Colors.white.withOpacity(0.1),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: isPremium
                  ? AppTheme.primaryGradient
                  : null,
              color: isPremium ? null : AppTheme.surfaceGlass,
            ),
            child: Icon(
              isPremium ? Iconsax.crown : Iconsax.user,
              color: isPremium ? Colors.white : AppTheme.textSecondary,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPremium
                      ? l10n.get('subscription_active')
                      : l10n.get('subscription_inactive'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isPremium
                      ? (l10n.isBrazil
                          ? 'Acesso ilimitado ativo'
                          : 'Acceso ilimitado activo')
                      : (l10n.isBrazil
                          ? 'Atualize para ter acesso total'
                          : 'Actualiza para acceso completo'),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!isPremium)
            GestureDetector(
              onTap: () => AppNavigator.push(context, const PaywallScreen()),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: AppTheme.primaryGradient,
                ),
                child: Text(
                  l10n.isBrazil ? 'Atualizar' : 'Actualizar',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.textMuted,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildLanguageOptions(
    BuildContext context,
    WidgetRef ref,
    Locale currentLocale,
  ) {
    return GlassContainer(
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _buildLanguageOption(
              flag: '🇧🇷',
              label: 'Português',
              isSelected: currentLocale.languageCode == 'pt',
              onTap: () {
                ref.read(localeProvider.notifier).state =
                    const Locale('pt', 'BR');
              },
            ),
          ),
          Expanded(
            child: _buildLanguageOption(
              flag: '🇲🇽',
              label: 'Español',
              isSelected: currentLocale.languageCode == 'es',
              onTap: () {
                ref.read(localeProvider.notifier).state =
                    const Locale('es', 'MX');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOption({
    required String flag,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: isSelected ? AppTheme.primaryGradient : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(flag, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? Colors.white : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppTheme.textSecondary, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          trailing ??
              const Icon(
                Iconsax.arrow_right_3,
                color: AppTheme.textMuted,
                size: 20,
              ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.backgroundCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.primaryGradient,
              ),
              child: const Center(
                child: Text(
                  'A',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Aura AI',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'v1.0.0',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.isBrazil
                  ? 'Sua assistente executiva pessoal, feita para ajudar você em tudo.'
                  : 'Tu asistente ejecutiva personal, hecha para ayudarte en todo.',
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              l10n.close,
              style: const TextStyle(color: AppTheme.primaryPurple),
            ),
          ),
        ],
      ),
    );
  }
}
