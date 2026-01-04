import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/models/chat_message.dart';
import 'typing_indicator.dart';

/// Chat bubble widget for messages
class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isTyping;

  const ChatBubble({
    super.key,
    required this.message,
    this.isTyping = false,
  });

  bool get isUser => message.role == MessageRole.user;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: isUser ? 48 : 0,
        right: isUser ? 0 : 48,
        bottom: 16,
      ),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            _buildAvatar(),
            const SizedBox(width: 12),
          ],
          Flexible(
            child: GestureDetector(
              onLongPress: () => _copyToClipboard(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: Radius.circular(isUser ? 20 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 20),
                  ),
                  gradient: isUser
                      ? AppTheme.primaryGradient
                      : null,
                  color: isUser ? null : AppTheme.surfaceGlass,
                  border: isUser
                      ? null
                      : Border.all(
                          color: Colors.white.withOpacity(0.1),
                        ),
                ),
                child: isTyping
                    ? const TypingIndicator()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Message content
                          SelectableText(
                            message.content,
                            style: TextStyle(
                              fontSize: 15,
                              color: isUser
                                  ? Colors.white
                                  : AppTheme.textPrimary,
                              height: 1.4,
                            ),
                          ),
                          // Attachment preview if any
                          if (message.attachmentUrl != null)
                            _buildAttachmentPreview(),
                          // Timestamp
                          const SizedBox(height: 4),
                          Text(
                            _formatTime(message.timestamp),
                            style: TextStyle(
                              fontSize: 11,
                              color: isUser
                                  ? Colors.white.withOpacity(0.7)
                                  : AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 12),
            _buildUserAvatar(),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppTheme.primaryGradient,
      ),
      child: const Center(
        child: Text(
          'A',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildUserAvatar() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.surfaceGlass,
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
        ),
      ),
      child: const Icon(
        Iconsax.user,
        color: AppTheme.textSecondary,
        size: 18,
      ),
    );
  }

  Widget _buildAttachmentPreview() {
    IconData icon;
    String label;

    switch (message.attachmentType) {
      case AttachmentType.document:
        icon = Iconsax.document;
        label = 'Documento';
        break;
      case AttachmentType.image:
        icon = Iconsax.image;
        label = 'Imagem';
        break;
      case AttachmentType.audio:
      case AttachmentType.voice:
        icon = Iconsax.microphone;
        label = 'Áudio';
        break;
      default:
        icon = Iconsax.attach_circle;
        label = 'Anexo';
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white.withOpacity(0.1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppTheme.textSecondary),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: message.content));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Mensagem copiada'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.backgroundCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
