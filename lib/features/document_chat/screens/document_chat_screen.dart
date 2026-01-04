import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/chat_message.dart';
import '../../../core/models/document_model.dart';
import '../../home/widgets/chat_input_bar.dart';
import '../../chat/widgets/chat_bubble.dart';
import '../../chat/services/ai_service.dart';
import '../services/document_service.dart';

/// Document chat screen with RAG functionality
class DocumentChatScreen extends ConsumerStatefulWidget {
  const DocumentChatScreen({super.key});

  @override
  ConsumerState<DocumentChatScreen> createState() => _DocumentChatScreenState();
}

class _DocumentChatScreenState extends ConsumerState<DocumentChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  DocumentModel? _currentDocument;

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

  Future<void> _uploadDocument() async {
    final documentService = ref.read(documentServiceProvider);

    setState(() => _isLoading = true);

    try {
      final file = await documentService.pickDocument();
      if (file == null) {
        setState(() => _isLoading = false);
        return;
      }

      // TODO: Get actual user ID from auth
      const userId = 'anonymous';

      final document = await documentService.processDocument(
        file: file,
        userId: userId,
      );

      setState(() {
        _currentDocument = document;
        _isLoading = false;
        _messages = [
          ChatMessage.assistant(
            _getUploadSuccessMessage(document),
          ),
        ];
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _messages = [
          ChatMessage.assistant(
            'Desculpe, não foi possível processar o documento. Tente novamente.',
          ),
        ];
      });
    }
  }

  String _getUploadSuccessMessage(DocumentModel document) {
    final l10n = AppLocalizations.of(context);
    if (l10n.isBrazil) {
      return '''Documento "${document.fileName}" carregado com sucesso!

📄 Tipo: ${document.fileType.toUpperCase()}
📊 Tamanho: ${document.formattedSize}
${document.pageCount != null ? '📑 Páginas: ${document.pageCount}' : ''}

Agora você pode me fazer perguntas sobre o conteúdo deste documento. Por exemplo:
• "Qual é o resumo deste documento?"
• "Quais são os pontos principais?"
• "Encontre informações sobre..."''';
    } else {
      return '''¡Documento "${document.fileName}" cargado exitosamente!

📄 Tipo: ${document.fileType.toUpperCase()}
📊 Tamaño: ${document.formattedSize}
${document.pageCount != null ? '📑 Páginas: ${document.pageCount}' : ''}

Ahora puedes hacerme preguntas sobre el contenido de este documento. Por ejemplo:
• "¿Cuál es el resumen de este documento?"
• "¿Cuáles son los puntos principales?"
• "Encuentra información sobre..."''';
    }
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _currentDocument == null) return;

    final userMessage = ChatMessage.user(content);
    _messageController.clear();

    setState(() {
      _messages = [..._messages, userMessage];
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final documentService = ref.read(documentServiceProvider);
      final l10n = AppLocalizations.of(context);

      final response = await documentService.queryDocument(
        documentId: _currentDocument!.id,
        query: content,
        region: l10n.isBrazil ? 'BR' : 'MX',
      );

      setState(() {
        _messages = [..._messages, ChatMessage.assistant(response)];
        _isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages = [
          ..._messages,
          ChatMessage.assistant(
            'Desculpe, ocorreu um erro ao processar sua pergunta. Tente novamente.',
          ),
        ];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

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

              // Content
              Expanded(
                child: _currentDocument == null
                    ? _buildUploadPrompt(l10n)
                    : _buildChatView(),
              ),

              // Input (only if document is loaded)
              if (_currentDocument != null)
                ChatInputBar(
                  controller: _messageController,
                  focusNode: _focusNode,
                  hintText: l10n.get('ask_about_document'),
                  onSend: _sendMessage,
                  isLoading: _isLoading,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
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
                  l10n.get('action_document'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                if (_currentDocument != null)
                  Text(
                    _currentDocument!.fileName,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (_currentDocument != null)
            GlassContainer(
              borderRadius: 12,
              padding: const EdgeInsets.all(10),
              onTap: () {
                setState(() {
                  _currentDocument = null;
                  _messages = [];
                });
              },
              child: const Icon(
                Iconsax.document_upload,
                color: AppTheme.textPrimary,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUploadPrompt(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Upload icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF10B981).withOpacity(0.2),
                    const Color(0xFF14B8A6).withOpacity(0.05),
                  ],
                ),
                border: Border.all(
                  color: const Color(0xFF10B981).withOpacity(0.3),
                ),
              ),
              child: const Icon(
                Iconsax.document_upload,
                size: 48,
                color: Color(0xFF10B981),
              ),
            ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

            const SizedBox(height: 32),

            Text(
              l10n.get('upload_document'),
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 12),

            Text(
              l10n.get('document_supported'),
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms),

            const SizedBox(height: 40),

            // Upload button
            GestureDetector(
              onTap: _isLoading ? null : _uploadDocument,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF14B8A6)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF10B981).withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Iconsax.document_upload,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            l10n.isBrazil
                                ? 'Escolher Documento'
                                : 'Elegir Documento',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
          ],
        ),
      ),
    );
  }

  Widget _buildChatView() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      itemCount: _messages.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _messages.length && _isLoading) {
          return ChatBubble(
            message: ChatMessage.thinking(),
            isTyping: true,
          );
        }

        return ChatBubble(
          message: _messages[index],
        ).animate().fadeIn(duration: 300.ms).slideY(
              begin: 0.1,
              end: 0,
              duration: 300.ms,
            );
      },
    );
  }
}
