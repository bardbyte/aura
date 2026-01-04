import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/chat_message.dart';
import '../../../main.dart';
import '../../home/widgets/chat_input_bar.dart';
import '../../voice/services/voice_service.dart';
import '../../monetization/services/revenue_cat_service.dart';
import '../../monetization/screens/paywall_screen.dart';
import '../services/ai_service.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/typing_indicator.dart';

/// Main chat screen with AI conversation
class ChatScreen extends ConsumerStatefulWidget {
  final String? initialPrompt;
  final String? actionType;
  final bool startWithVoice;

  const ChatScreen({
    super.key,
    this.initialPrompt,
    this.actionType,
    this.startWithVoice = false,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  late ChatConfig _chatConfig;
  bool _isVoiceMode = false;

  @override
  void initState() {
    super.initState();
    _isVoiceMode = widget.startWithVoice;

    // Set up chat config based on current locale
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final locale = ref.read(localeProvider);
      _chatConfig = ChatConfig(
        region: locale.countryCode ?? 'BR',
        actionType: widget.actionType,
      );

      // Send initial prompt if provided
      if (widget.initialPrompt != null) {
        _sendMessage(widget.initialPrompt!);
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String content) async {
    if (content.trim().isEmpty) return;

    final chatNotifier = ref.read(chatProvider(_chatConfig).notifier);
    final chatState = ref.read(chatProvider(_chatConfig));
    final subscription = ref.read(subscriptionProvider);

    // Check paywall - trigger after 2nd message
    if (!subscription.isPremium && chatState.userMessageCount >= 2) {
      AppNavigator.push(context, const PaywallScreen());
      return;
    }

    _messageController.clear();
    await chatNotifier.sendMessage(content);
    _scrollToBottom();
  }

  void _toggleVoiceMode() {
    setState(() {
      _isVoiceMode = !_isVoiceMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    _chatConfig = ChatConfig(
      region: locale.countryCode ?? 'BR',
      actionType: widget.actionType,
    );

    final chatState = ref.watch(chatProvider(_chatConfig));
    final voiceState = ref.watch(voiceProvider);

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
              _buildHeader(l10n),

              // Messages
              Expanded(
                child: chatState.messages.isEmpty
                    ? _buildEmptyState(l10n)
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        itemCount: chatState.messages.length,
                        itemBuilder: (context, index) {
                          final message = chatState.messages[index];
                          return ChatBubble(
                            message: message,
                            isTyping: message.status == MessageStatus.pending,
                          ).animate().fadeIn(duration: 300.ms).slideY(
                                begin: 0.1,
                                end: 0,
                                duration: 300.ms,
                              );
                        },
                      ),
              ),

              // Voice recording overlay
              if (_isVoiceMode && voiceState.isRecording)
                _buildVoiceRecordingOverlay(voiceState, l10n),

              // Input area
              if (!_isVoiceMode || !voiceState.isRecording)
                _isVoiceMode
                    ? _buildVoiceInput(voiceState, l10n)
                    : ChatInputBar(
                        controller: _messageController,
                        focusNode: _focusNode,
                        hintText: l10n.chatPlaceholder,
                        onSend: () => _sendMessage(_messageController.text),
                        onVoiceTap: _toggleVoiceMode,
                        isLoading: chatState.isLoading,
                      ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    String title = 'Aura AI';
    if (widget.actionType != null) {
      switch (widget.actionType) {
        case 'whatsapp_professionalizer':
          title = l10n.get('action_whatsapp');
          break;
        case 'tax_scanner':
          title = l10n.get('action_tax');
          break;
        case 'resume_builder':
          title = l10n.get('action_resume');
          break;
        case 'translator':
          title = l10n.get('action_translate');
          break;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
      ),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  l10n.isBrazil ? 'Online' : 'En línea',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF10B981),
                  ),
                ),
              ],
            ),
          ),
          GlassContainer(
            borderRadius: 12,
            padding: const EdgeInsets.all(10),
            onTap: () {
              ref.read(chatProvider(_chatConfig).notifier).clearChat();
            },
            child: const Icon(
              Iconsax.refresh,
              color: AppTheme.textPrimary,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryPurple.withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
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
          Text(
            l10n.homeGreeting,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.chatPlaceholder,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms);
  }

  Widget _buildVoiceInput(VoiceState voiceState, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        children: [
          // Voice button
          GestureDetector(
            onLongPressStart: (_) async {
              await ref.read(voiceProvider.notifier).startRecording();
            },
            onLongPressEnd: (_) async {
              final text = await ref.read(voiceProvider.notifier).stopAndTranscribe();
              if (text != null && text.isNotEmpty) {
                _sendMessage(text);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: voiceState.isRecording ? 100 : 80,
              height: voiceState.isRecording ? 100 : 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: voiceState.isRecording
                    ? const LinearGradient(
                        colors: [Color(0xFFEF4444), Color(0xFFF97316)],
                      )
                    : AppTheme.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: voiceState.isRecording
                        ? const Color(0xFFEF4444).withOpacity(0.5)
                        : AppTheme.primaryPurple.withOpacity(0.4),
                    blurRadius: voiceState.isRecording ? 40 : 20,
                    spreadRadius: voiceState.isRecording ? 10 : 0,
                  ),
                ],
              ),
              child: Icon(
                voiceState.isRecording ? Iconsax.microphone : Iconsax.microphone,
                color: Colors.white,
                size: voiceState.isRecording ? 40 : 32,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            voiceState.isRecording
                ? l10n.get('recording')
                : l10n.voiceHint,
            style: TextStyle(
              color: voiceState.isRecording
                  ? const Color(0xFFEF4444)
                  : AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          // Switch to text mode
          TextButton.icon(
            onPressed: _toggleVoiceMode,
            icon: const Icon(Iconsax.keyboard, size: 20),
            label: Text(
              l10n.isBrazil ? 'Digitar mensagem' : 'Escribir mensaje',
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceRecordingOverlay(VoiceState voiceState, AppLocalizations l10n) {
    final duration = voiceState.recordingDuration;
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Waveform visualization placeholder
          Container(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(20, (index) {
                final height = 20 + (voiceState.amplitude.abs() * index % 40);
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 4,
                  height: height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: AppTheme.primaryGradient,
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '$minutes:$seconds',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.get('recording'),
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFFEF4444),
            ),
          ),
        ],
      ),
    );
  }
}
