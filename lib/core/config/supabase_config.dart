/// Supabase configuration
/// Replace with your actual Supabase project credentials
class SupabaseConfig {
  SupabaseConfig._();

  // Supabase Project URL
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://your-project.supabase.co',
  );

  // Supabase Anonymous Key
  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'your-anon-key',
  );

  // Edge Function Endpoints
  static const String aiChatEndpoint = '/functions/v1/ai-chat';
  static const String documentProcessEndpoint = '/functions/v1/process-document';
  static const String whisperEndpoint = '/functions/v1/whisper-transcribe';
  static const String ocrEndpoint = '/functions/v1/ocr-scan';
}
