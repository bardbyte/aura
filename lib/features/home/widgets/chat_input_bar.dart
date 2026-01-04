import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_theme.dart';

/// Bottom chat input bar with voice button
class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final VoidCallback onSend;
  final VoidCallback? onVoiceTap;
  final VoidCallback? onAttachmentTap;
  final bool isLoading;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.onSend,
    this.onVoiceTap,
    this.onAttachmentTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundDark.withOpacity(0.9),
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: AppTheme.surfaceGlass,
              border: Border.all(
                color: Colors.white.withOpacity(0.15),
              ),
            ),
            child: Row(
              children: [
                // Attachment button
                if (onAttachmentTap != null)
                  _buildIconButton(
                    icon: Iconsax.attach_circle,
                    onTap: onAttachmentTap!,
                  ),

                // Text input
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      hintText: hintText,
                      hintStyle: TextStyle(
                        color: AppTheme.textMuted.withOpacity(0.6),
                        fontSize: 16,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    maxLines: 4,
                    minLines: 1,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => onSend(),
                  ),
                ),

                // Voice button
                if (onVoiceTap != null)
                  _buildVoiceButton(onTap: onVoiceTap!),

                const SizedBox(width: 4),

                // Send button
                _buildSendButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.05),
        ),
        child: Icon(
          icon,
          color: AppTheme.textSecondary,
          size: 22,
        ),
      ),
    );
  }

  Widget _buildVoiceButton({required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.05),
        ),
        child: const Icon(
          Iconsax.microphone,
          color: AppTheme.textSecondary,
          size: 22,
        ),
      ),
    );
  }

  Widget _buildSendButton() {
    return GestureDetector(
      onTap: isLoading ? null : onSend,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppTheme.primaryGradient,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryPurple.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: isLoading
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(
                Iconsax.send_1,
                color: Colors.white,
                size: 20,
              ),
      ),
    );
  }
}

/// Floating action button for voice recording
class VoiceRecordingFAB extends StatelessWidget {
  final bool isRecording;
  final double amplitude;
  final VoidCallback onTap;
  final VoidCallback onLongPressStart;
  final VoidCallback onLongPressEnd;

  const VoiceRecordingFAB({
    super.key,
    required this.isRecording,
    required this.amplitude,
    required this.onTap,
    required this.onLongPressStart,
    required this.onLongPressEnd,
  });

  @override
  Widget build(BuildContext context) {
    final normalizedAmplitude = (amplitude + 50) / 50; // Normalize -50 to 0 dB

    return GestureDetector(
      onTap: onTap,
      onLongPressStart: (_) => onLongPressStart(),
      onLongPressEnd: (_) => onLongPressEnd(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: isRecording ? 80 + (normalizedAmplitude * 20) : 64,
        height: isRecording ? 80 + (normalizedAmplitude * 20) : 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isRecording
              ? const LinearGradient(
                  colors: [Color(0xFFEF4444), Color(0xFFF97316)],
                )
              : AppTheme.primaryGradient,
          boxShadow: [
            BoxShadow(
              color: isRecording
                  ? const Color(0xFFEF4444).withOpacity(0.5)
                  : AppTheme.primaryPurple.withOpacity(0.4),
              blurRadius: isRecording ? 30 : 20,
              spreadRadius: isRecording ? 5 : 0,
            ),
          ],
        ),
        child: Icon(
          isRecording ? Iconsax.stop : Iconsax.microphone,
          color: Colors.white,
          size: isRecording ? 32 : 28,
        ),
      ),
    );
  }
}
