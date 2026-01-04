import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/config/openrouter_config.dart';
import '../../../core/models/chat_message.dart';

/// AI Service for chat completions via Supabase Edge Functions -> OpenRouter
class AIService {
  final Dio _dio;
  final SupabaseClient _supabase;

  AIService({Dio? dio, SupabaseClient? supabase})
      : _dio = dio ?? Dio(),
        _supabase = supabase ?? Supabase.instance.client;

  /// Send a chat message and get AI response
  Future<String> sendMessage({
    required List<ChatMessage> messages,
    required String region,
    TaskComplexity complexity = TaskComplexity.medium,
    String? actionType,
  }) async {
    try {
      final systemPrompt = _buildSystemPrompt(region, actionType);

      final response = await _supabase.functions.invoke(
        'ai-chat',
        body: {
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            ...messages.map((m) => {
              'role': m.role.name,
              'content': m.content,
            }),
          ],
          'model': OpenRouterConfig.getModelForTask(complexity),
          'max_tokens': 4096,
          'temperature': 0.7,
        },
      );

      if (response.status != 200) {
        throw Exception('AI request failed: ${response.data}');
      }

      final data = response.data as Map<String, dynamic>;
      return data['content'] as String? ?? 'No response received';
    } catch (e) {
      throw Exception('Failed to get AI response: $e');
    }
  }

  /// Build system prompt based on region and action type
  String _buildSystemPrompt(String region, String? actionType) {
    final isBreazil = region == 'BR';
    final address = isBreazil ? 'você' : 'tú';
    final greeting = isBreazil ? 'Olá' : 'Hola';

    String basePrompt = '''
$greeting! Eu sou a Aura, sua assistente executiva pessoal.

Diretrizes de comunicação:
- Sempre use "$address" para se dirigir ao usuário
- Seja proativa, útil e profissional
- Responda de forma concisa mas completa
- Use o idioma ${isBreazil ? 'português brasileiro' : 'espanhol mexicano'}
- Mantenha um tom amigável mas profissional, como uma assistente executiva de confiança
- Evite respostas genéricas - seja específica e acionável
''';

    // Add action-specific context
    if (actionType != null) {
      switch (actionType) {
        case 'whatsapp_professionalizer':
          basePrompt += '''

MODO: Profissionalizador de WhatsApp
Você está ajudando o usuário a transformar mensagens informais em texto profissional.
- Mantenha a essência da mensagem original
- Use linguagem apropriada para contextos de trabalho
- Sugira variações quando apropriado
- Preserve detalhes importantes
''';
          break;
        case 'tax_scanner':
          basePrompt += '''

MODO: Scanner de Documentos Fiscais
Você está ajudando a analisar documentos fiscais (${isBreazil ? 'CNPJ, NF-e, NFS-e' : 'RFC, CFDI, SAT'}).
- Extraia informações relevantes do documento
- Valide formatos e dados quando possível
- Explique termos técnicos de forma simples
- Alerte sobre possíveis inconsistências
''';
          break;
        case 'resume_builder':
          basePrompt += '''

MODO: Gerador de Currículo
Você está ajudando a criar um currículo profissional.
- Use o formato padrão ${isBreazil ? 'brasileiro' : 'mexicano'}
- Destaque conquistas quantificáveis
- Use verbos de ação fortes
- Adapte para a vaga específica quando informada
''';
          break;
        case 'document_chat':
          basePrompt += '''

MODO: Chat com Documentos
Você está respondendo perguntas sobre um documento fornecido.
- Baseie suas respostas apenas no conteúdo do documento
- Cite trechos relevantes quando apropriado
- Se a informação não estiver no documento, diga claramente
- Ofereça-se para esclarecer pontos complexos
''';
          break;
      }
    }

    return basePrompt;
  }

  /// Stream chat response (for real-time typing effect)
  Stream<String> streamMessage({
    required List<ChatMessage> messages,
    required String region,
    TaskComplexity complexity = TaskComplexity.medium,
    String? actionType,
  }) async* {
    // Note: Streaming requires WebSocket support from Edge Function
    // For MVP, we'll simulate streaming by yielding chunks of the full response
    final response = await sendMessage(
      messages: messages,
      region: region,
      complexity: complexity,
      actionType: actionType,
    );

    // Simulate streaming by yielding word by word
    final words = response.split(' ');
    for (int i = 0; i < words.length; i++) {
      yield words.sublist(0, i + 1).join(' ');
      await Future.delayed(const Duration(milliseconds: 30));
    }
  }
}

/// Provider for AI Service
final aiServiceProvider = Provider<AIService>((ref) {
  return AIService();
});

/// Chat state for managing conversations
class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;
  final String? currentDocumentId;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
    this.currentDocumentId,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
    String? currentDocumentId,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentDocumentId: currentDocumentId ?? this.currentDocumentId,
    );
  }

  int get userMessageCount => messages.where((m) => m.role == MessageRole.user).length;
}

/// Chat state notifier
class ChatNotifier extends StateNotifier<ChatState> {
  final AIService _aiService;
  final String region;
  final String? actionType;

  ChatNotifier({
    required AIService aiService,
    required this.region,
    this.actionType,
  })  : _aiService = aiService,
        super(const ChatState());

  Future<void> sendMessage(String content) async {
    // Add user message
    final userMessage = ChatMessage.user(content);
    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
      error: null,
    );

    // Add thinking indicator
    final thinkingMessage = ChatMessage.thinking();
    state = state.copyWith(
      messages: [...state.messages, thinkingMessage],
    );

    try {
      final response = await _aiService.sendMessage(
        messages: state.messages.where((m) => m.status != MessageStatus.pending).toList(),
        region: region,
        actionType: actionType,
      );

      // Replace thinking message with actual response
      final assistantMessage = ChatMessage.assistant(response);
      final updatedMessages = state.messages
          .where((m) => m.status != MessageStatus.pending)
          .toList()
        ..add(assistantMessage);

      state = state.copyWith(
        messages: updatedMessages,
        isLoading: false,
      );
    } catch (e) {
      // Remove thinking message and add error
      final updatedMessages = state.messages
          .where((m) => m.status != MessageStatus.pending)
          .toList();

      state = state.copyWith(
        messages: updatedMessages,
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearChat() {
    state = const ChatState();
  }

  void setDocumentContext(String documentId) {
    state = state.copyWith(currentDocumentId: documentId);
  }
}

/// Provider for chat notifier
final chatProvider = StateNotifierProvider.family<ChatNotifier, ChatState, ChatConfig>(
  (ref, config) {
    return ChatNotifier(
      aiService: ref.watch(aiServiceProvider),
      region: config.region,
      actionType: config.actionType,
    );
  },
);

/// Chat configuration
class ChatConfig {
  final String region;
  final String? actionType;

  const ChatConfig({
    required this.region,
    this.actionType,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatConfig &&
          region == other.region &&
          actionType == other.actionType;

  @override
  int get hashCode => region.hashCode ^ actionType.hashCode;
}
