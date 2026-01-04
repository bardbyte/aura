import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../main.dart';
import '../../chat/screens/chat_screen.dart';
import '../../document_chat/screens/document_chat_screen.dart';
import '../../monetization/services/revenue_cat_service.dart';
import '../widgets/action_card.dart';
import '../widgets/chat_input_bar.dart';

/// Home screen with Action Gallery and chat input
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _messageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    _messageController.clear();
    AppNavigator.toChat(context, initialPrompt: message);
  }

  void _openAction(String actionType, String? initialPrompt) {
    AppNavigator.toChat(
      context,
      actionType: actionType,
      initialPrompt: initialPrompt,
    );
  }

  @override
  Widget build(BuildContext context) {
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
              _buildHeader(l10n, subscription.isPremium),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),

                      // Greeting
                      Text(
                        l10n.homeGreeting,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 32),

                      // Action Gallery Title
                      Text(
                        l10n.homeActionsTitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ).animate().fadeIn(delay: 200.ms),

                      const SizedBox(height: 16),

                      // Horizontal scrollable Action Gallery
                      SizedBox(
                        height: 180,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          children: [
                            ActionCard(
                              icon: '💬',
                              title: l10n.get('action_whatsapp'),
                              description: l10n.get('action_whatsapp_desc'),
                              gradientColors: const [
                                Color(0xFF8B5CF6),
                                Color(0xFF6366F1),
                              ],
                              onTap: () => _openAction('whatsapp_professionalizer', null),
                            ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.2, end: 0),
                            const SizedBox(width: 16),

                            ActionCard(
                              icon: locale.languageCode == 'pt' ? '🧾' : '📋',
                              title: l10n.get('action_tax'),
                              description: l10n.get('action_tax_desc'),
                              gradientColors: const [
                                Color(0xFF06B6D4),
                                Color(0xFF0EA5E9),
                              ],
                              onTap: () => _openAction('tax_scanner', null),
                            ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.2, end: 0),
                            const SizedBox(width: 16),

                            ActionCard(
                              icon: '📝',
                              title: l10n.get('action_resume'),
                              description: l10n.get('action_resume_desc'),
                              gradientColors: const [
                                Color(0xFFEC4899),
                                Color(0xFFF43F5E),
                              ],
                              onTap: () => _openAction('resume_builder', null),
                            ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.2, end: 0),
                            const SizedBox(width: 16),

                            ActionCard(
                              icon: '📄',
                              title: l10n.get('action_document'),
                              description: l10n.get('action_document_desc'),
                              gradientColors: const [
                                Color(0xFF10B981),
                                Color(0xFF14B8A6),
                              ],
                              onTap: () => AppNavigator.toDocumentChat(context),
                            ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.2, end: 0),
                            const SizedBox(width: 16),

                            ActionCard(
                              icon: '🌐',
                              title: l10n.get('action_translate'),
                              description: l10n.get('action_translate_desc'),
                              gradientColors: const [
                                Color(0xFFF59E0B),
                                Color(0xFFEAB308),
                              ],
                              onTap: () => _openAction('translator', null),
                            ).animate().fadeIn(delay: 700.ms).slideX(begin: 0.2, end: 0),
                            const SizedBox(width: 20),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Quick Start Section
                      _buildQuickStartSection(l10n),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),

              // Bottom Chat Input
              ChatInputBar(
                controller: _messageController,
                focusNode: _focusNode,
                hintText: l10n.chatPlaceholder,
                onSend: _sendMessage,
                onVoiceTap: () {
                  // Navigate to chat with voice mode active
                  AppNavigator.push(
                    context,
                    const ChatScreen(startWithVoice: true),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n, bool isPremium) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          // Logo
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.primaryGradient,
            ),
            child: const Center(
              child: Text(
                'A',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Aura AI',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              if (isPremium)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: AppTheme.primaryGradient,
                  ),
                  child: const Text(
                    'PRO',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const Spacer(),
          // Settings button
          GlassContainer(
            borderRadius: 12,
            padding: const EdgeInsets.all(10),
            onTap: () => AppNavigator.toSettings(context),
            child: const Icon(
              Iconsax.setting_2,
              color: AppTheme.textPrimary,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStartSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.isBrazil ? 'Sugestões rápidas' : 'Sugerencias rápidas',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildSuggestionChip(
              l10n.isBrazil
                  ? 'Me ajude a escrever um email profissional'
                  : 'Ayúdame a escribir un email profesional',
            ),
            _buildSuggestionChip(
              l10n.isBrazil
                  ? 'Resuma este documento para mim'
                  : 'Resume este documento para mí',
            ),
            _buildSuggestionChip(
              l10n.isBrazil
                  ? 'Traduza isso para inglês'
                  : 'Traduce esto al inglés',
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 800.ms);
  }

  Widget _buildSuggestionChip(String text) {
    return GestureDetector(
      onTap: () => AppNavigator.toChat(context, initialPrompt: text),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.textMuted.withOpacity(0.3),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
