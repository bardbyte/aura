import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/l10n/app_localizations.dart';
import '../services/revenue_cat_service.dart';

/// Dynamic paywall screen triggered after 2nd message
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  bool _isLoading = false;
  Package? _selectedPackage;

  @override
  void initState() {
    super.initState();
    _loadOffering();
  }

  Future<void> _loadOffering() async {
    final subscription = ref.read(subscriptionProvider);
    if (subscription.currentOffering?.weekly != null) {
      setState(() {
        _selectedPackage = subscription.currentOffering!.weekly;
      });
    }
  }

  Future<void> _purchase() async {
    if (_selectedPackage == null) return;

    setState(() => _isLoading = true);

    final success = await ref
        .read(subscriptionProvider.notifier)
        .purchasePackage(_selectedPackage!);

    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.pop(context);
      _showSuccessDialog();
    }
  }

  Future<void> _restore() async {
    setState(() => _isLoading = true);

    final success =
        await ref.read(subscriptionProvider.notifier).restorePurchases();

    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Compras restauradas com sucesso!'
                : 'Nenhuma compra encontrada',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.backgroundCard,
        ),
      );

      if (success) {
        Navigator.pop(context);
      }
    }
  }

  void _showSuccessDialog() {
    final l10n = AppLocalizations.of(context);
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
              child: const Icon(
                Iconsax.tick_circle,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.isBrazil ? 'Bem-vindo ao Aura Pro!' : '¡Bienvenido a Aura Pro!',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.isBrazil
                  ? 'Agora você tem acesso ilimitado a todos os recursos.'
                  : 'Ahora tienes acceso ilimitado a todas las funciones.',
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
              l10n.continueText,
              style: const TextStyle(color: AppTheme.primaryPurple),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final subscription = ref.watch(subscriptionProvider);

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
              // Close button
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: GlassContainer(
                    borderRadius: 12,
                    padding: const EdgeInsets.all(10),
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Iconsax.close_circle,
                      color: AppTheme.textSecondary,
                      size: 24,
                    ),
                  ),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Crown icon
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppTheme.primaryGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryPurple.withOpacity(0.5),
                              blurRadius: 40,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Iconsax.crown,
                          size: 48,
                          color: Colors.white,
                        ),
                      ).animate().scale(
                            duration: 800.ms,
                            curve: Curves.elasticOut,
                          ),

                      const SizedBox(height: 32),

                      // Title
                      Text(
                        l10n.paywallTitle,
                        style: Theme.of(context).textTheme.displayMedium,
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 12),

                      // Subtitle
                      Text(
                        l10n.paywallSubtitle,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 300.ms),

                      const SizedBox(height: 40),

                      // Features list
                      ..._buildFeatures(l10n),

                      const SizedBox(height: 40),

                      // Price card
                      _buildPriceCard(l10n, subscription),

                      const SizedBox(height: 24),

                      // CTA Button
                      _buildCTAButton(l10n),

                      const SizedBox(height: 16),

                      // Restore purchases
                      TextButton(
                        onPressed: _isLoading ? null : _restore,
                        child: Text(
                          l10n.restorePurchases,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Legal links
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {
                              // TODO: Open terms URL
                            },
                            child: Text(
                              l10n.get('terms'),
                              style: const TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const Text(
                            ' • ',
                            style: TextStyle(color: AppTheme.textMuted),
                          ),
                          TextButton(
                            onPressed: () {
                              // TODO: Open privacy URL
                            },
                            child: Text(
                              l10n.get('privacy'),
                              style: const TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFeatures(AppLocalizations l10n) {
    final features = [
      (Iconsax.message_text, l10n.get('paywall_feature_1')),
      (Iconsax.document, l10n.get('paywall_feature_2')),
      (Iconsax.microphone, l10n.get('paywall_feature_3')),
      (Iconsax.flash, l10n.get('paywall_feature_4')),
    ];

    return features.asMap().entries.map((entry) {
      final index = entry.key;
      final feature = entry.value;

      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: AppTheme.primaryGradient,
              ),
              child: Icon(
                feature.$1,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                feature.$2,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            const Icon(
              Iconsax.tick_circle,
              color: Color(0xFF10B981),
              size: 24,
            ),
          ],
        ),
      ).animate().fadeIn(delay: Duration(milliseconds: 400 + (index * 100))).slideX(begin: 0.2, end: 0);
    }).toList();
  }

  Widget _buildPriceCard(AppLocalizations l10n, SubscriptionState subscription) {
    final package = subscription.currentOffering?.weekly;
    final priceString = package?.storeProduct.priceString ??
        (l10n.isBrazil ? 'R\$ 34,90' : '\$129.00 MXN');

    return GlassContainer(
      padding: const EdgeInsets.all(24),
      borderColor: AppTheme.primaryPurple.withOpacity(0.5),
      child: Column(
        children: [
          // Trial badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: AppTheme.primaryGradient,
            ),
            child: Text(
              l10n.trialOffer,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Price
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                priceString,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                l10n.isBrazil ? '/semana' : '/semana',
                style: const TextStyle(
                  fontSize: 16,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            l10n.isBrazil
                ? 'Após o período de teste grátis'
                : 'Después del período de prueba gratis',
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms).scale(begin: const Offset(0.95, 0.95));
  }

  Widget _buildCTAButton(AppLocalizations l10n) {
    return GestureDetector(
      onTap: _isLoading ? null : _purchase,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: AppTheme.primaryGradient,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryPurple.withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: _isLoading
            ? const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              )
            : Text(
                l10n.startTrial,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
      ),
    ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.2, end: 0);
  }
}
