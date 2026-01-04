/// OpenRouter API configuration for AI model routing
class OpenRouterConfig {
  OpenRouterConfig._();

  // OpenRouter API Base URL
  static const String baseUrl = 'https://openrouter.ai/api/v1';

  // Model IDs
  static const String claudeSonnet = 'anthropic/claude-3.5-sonnet';
  static const String gpt4oMini = 'openai/gpt-4o-mini';

  // Model selection based on task complexity
  static String getModelForTask(TaskComplexity complexity) {
    switch (complexity) {
      case TaskComplexity.high:
        return claudeSonnet; // Complex reasoning, document analysis
      case TaskComplexity.medium:
        return claudeSonnet; // Standard chat with context
      case TaskComplexity.low:
        return gpt4oMini; // Quick responses, simple queries
    }
  }

  // Request headers template
  static Map<String, String> getHeaders(String apiKey) => {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://aura-ai.app',
        'X-Title': 'Aura AI',
      };
}

enum TaskComplexity { low, medium, high }
