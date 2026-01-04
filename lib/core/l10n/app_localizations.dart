import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Localization support for Brazil (Portuguese) and Mexico (Spanish)
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = [
    Locale('pt', 'BR'), // Portuguese (Brazil)
    Locale('es', 'MX'), // Spanish (Mexico)
  ];

  // Check if current locale is Brazilian Portuguese
  bool get isBrazil => locale.languageCode == 'pt';

  // Get formal address based on region
  String get formalAddress => isBrazil ? 'Você' : 'Tú';

  // Translations
  static final Map<String, Map<String, String>> _localizedValues = {
    'pt': {
      // General
      'app_name': 'Aura AI',
      'continue': 'Continuar',
      'cancel': 'Cancelar',
      'close': 'Fechar',
      'save': 'Salvar',
      'send': 'Enviar',
      'loading': 'Carregando...',
      'error': 'Erro',
      'success': 'Sucesso',

      // Onboarding
      'welcome_title': 'Olá! Eu sou a Aura',
      'welcome_subtitle':
          'Sua assistente executiva pessoal, pronta para ajudar você em tudo',
      'onboarding_cta': 'Começar agora',
      'skip': 'Pular',

      // Home
      'home_greeting': 'Olá, como posso ajudar você hoje?',
      'home_actions_title': 'Ações Rápidas',
      'type_message': 'Digite sua mensagem...',
      'voice_hint': 'Toque e segure para gravar',

      // Action Cards
      'action_whatsapp': 'Profissionalizador de WhatsApp',
      'action_whatsapp_desc': 'Transforme suas mensagens em texto profissional',
      'action_tax': 'Scanner de CNPJ/NF-e',
      'action_tax_desc': 'Escaneie e analise documentos fiscais',
      'action_resume': 'Gerador de Currículo',
      'action_resume_desc': 'Crie um currículo profissional em minutos',
      'action_document': 'Chat com Documentos',
      'action_document_desc': 'Faça perguntas sobre seus PDFs e contratos',
      'action_translate': 'Tradutor Inteligente',
      'action_translate_desc': 'Traduções contextuais perfeitas',

      // Chat
      'chat_placeholder': 'Pergunte qualquer coisa...',
      'chat_thinking': 'Pensando...',
      'chat_typing': 'Aura está digitando...',
      'new_chat': 'Nova conversa',

      // Document Chat
      'upload_document': 'Enviar Documento',
      'document_supported': 'PDF, DOC, DOCX, TXT (máx. 10MB)',
      'analyzing_document': 'Analisando documento...',
      'ask_about_document': 'Pergunte sobre o documento...',

      // Voice
      'recording': 'Gravando...',
      'transcribing': 'Transcrevendo...',
      'voice_error': 'Erro ao processar áudio',

      // Paywall
      'paywall_title': 'Desbloqueie o Poder da Aura',
      'paywall_subtitle': 'Acesso ilimitado à sua assistente pessoal',
      'paywall_feature_1': 'Mensagens ilimitadas',
      'paywall_feature_2': 'Análise de documentos',
      'paywall_feature_3': 'Transcrição de voz ilimitada',
      'paywall_feature_4': 'Respostas prioritárias',
      'trial_offer': '3 dias grátis',
      'then_price': 'Depois R\$ 34,90/semana',
      'start_trial': 'Começar Teste Grátis',
      'restore_purchases': 'Restaurar compras',
      'terms': 'Termos de uso',
      'privacy': 'Política de privacidade',

      // Settings
      'settings': 'Configurações',
      'language': 'Idioma',
      'subscription': 'Assinatura',
      'subscription_active': 'Aura Pro Ativo',
      'subscription_inactive': 'Versão Gratuita',
      'help': 'Ajuda',
      'about': 'Sobre',
      'logout': 'Sair',

      // Errors
      'error_network': 'Erro de conexão. Verifique sua internet.',
      'error_general': 'Algo deu errado. Tente novamente.',
      'error_document': 'Não foi possível processar o documento.',
    },
    'es': {
      // General
      'app_name': 'Aura AI',
      'continue': 'Continuar',
      'cancel': 'Cancelar',
      'close': 'Cerrar',
      'save': 'Guardar',
      'send': 'Enviar',
      'loading': 'Cargando...',
      'error': 'Error',
      'success': 'Éxito',

      // Onboarding
      'welcome_title': '¡Hola! Soy Aura',
      'welcome_subtitle':
          'Tu asistente ejecutiva personal, lista para ayudarte en todo',
      'onboarding_cta': 'Empezar ahora',
      'skip': 'Saltar',

      // Home
      'home_greeting': 'Hola, ¿cómo puedo ayudarte hoy?',
      'home_actions_title': 'Acciones Rápidas',
      'type_message': 'Escribe tu mensaje...',
      'voice_hint': 'Mantén presionado para grabar',

      // Action Cards
      'action_whatsapp': 'Profesionalizador de WhatsApp',
      'action_whatsapp_desc': 'Transforma tus mensajes en texto profesional',
      'action_tax': 'Scanner de RFC/SAT',
      'action_tax_desc': 'Escanea y analiza documentos fiscales',
      'action_resume': 'Generador de CV',
      'action_resume_desc': 'Crea un currículum profesional en minutos',
      'action_document': 'Chat con Documentos',
      'action_document_desc': 'Haz preguntas sobre tus PDFs y contratos',
      'action_translate': 'Traductor Inteligente',
      'action_translate_desc': 'Traducciones contextuales perfectas',

      // Chat
      'chat_placeholder': 'Pregunta lo que quieras...',
      'chat_thinking': 'Pensando...',
      'chat_typing': 'Aura está escribiendo...',
      'new_chat': 'Nueva conversación',

      // Document Chat
      'upload_document': 'Subir Documento',
      'document_supported': 'PDF, DOC, DOCX, TXT (máx. 10MB)',
      'analyzing_document': 'Analizando documento...',
      'ask_about_document': 'Pregunta sobre el documento...',

      // Voice
      'recording': 'Grabando...',
      'transcribing': 'Transcribiendo...',
      'voice_error': 'Error al procesar audio',

      // Paywall
      'paywall_title': 'Desbloquea el Poder de Aura',
      'paywall_subtitle': 'Acceso ilimitado a tu asistente personal',
      'paywall_feature_1': 'Mensajes ilimitados',
      'paywall_feature_2': 'Análisis de documentos',
      'paywall_feature_3': 'Transcripción de voz ilimitada',
      'paywall_feature_4': 'Respuestas prioritarias',
      'trial_offer': '3 días gratis',
      'then_price': 'Después \$129 MXN/semana',
      'start_trial': 'Empezar Prueba Gratis',
      'restore_purchases': 'Restaurar compras',
      'terms': 'Términos de uso',
      'privacy': 'Política de privacidad',

      // Settings
      'settings': 'Configuración',
      'language': 'Idioma',
      'subscription': 'Suscripción',
      'subscription_active': 'Aura Pro Activo',
      'subscription_inactive': 'Versión Gratuita',
      'help': 'Ayuda',
      'about': 'Acerca de',
      'logout': 'Cerrar sesión',

      // Errors
      'error_network': 'Error de conexión. Verifica tu internet.',
      'error_general': 'Algo salió mal. Intenta de nuevo.',
      'error_document': 'No se pudo procesar el documento.',
    },
  };

  String get(String key) {
    final langCode = locale.languageCode;
    return _localizedValues[langCode]?[key] ??
        _localizedValues['pt']?[key] ??
        key;
  }

  // Common getters for convenience
  String get appName => get('app_name');
  String get continueText => get('continue');
  String get cancel => get('cancel');
  String get close => get('close');
  String get save => get('save');
  String get send => get('send');
  String get loading => get('loading');
  String get error => get('error');
  String get success => get('success');

  String get welcomeTitle => get('welcome_title');
  String get welcomeSubtitle => get('welcome_subtitle');
  String get onboardingCta => get('onboarding_cta');
  String get skip => get('skip');

  String get homeGreeting => get('home_greeting');
  String get homeActionsTitle => get('home_actions_title');
  String get typeMessage => get('type_message');
  String get voiceHint => get('voice_hint');

  String get chatPlaceholder => get('chat_placeholder');
  String get chatThinking => get('chat_thinking');
  String get chatTyping => get('chat_typing');
  String get newChat => get('new_chat');

  String get paywallTitle => get('paywall_title');
  String get paywallSubtitle => get('paywall_subtitle');
  String get trialOffer => get('trial_offer');
  String get startTrial => get('start_trial');
  String get restorePurchases => get('restore_purchases');

  String get settings => get('settings');
  String get language => get('language');
  String get subscription => get('subscription');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['pt', 'es'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
