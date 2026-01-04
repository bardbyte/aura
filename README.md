# Aura AI

> Your Proactive Executive Assistant for Latin America

A high-performance cross-platform mobile app (iOS/Android) localized for Brazil (Portuguese) and Mexico (Spanish). Built with Flutter, Supabase, and AI-powered features.

## Features

- **Zero-UI Onboarding**: Users reach a functional chat screen in under 3 taps
- **Regional Action Gallery**: Quick-access cards for specialized tasks
  - WhatsApp Professionalizer: Transform informal messages to professional text
  - CNPJ/SAT Tax Scanner: OCR + local tax document analysis
  - Currículo Builder: Generate PDF resumes in regional formats
  - Document Chat: RAG-powered Q&A on uploaded documents
- **Voice First UX**: High-accuracy voice transcription with Whisper
- **Smart Paywall**: Dynamic paywall after 2nd message with 3-day free trial

## Tech Stack

- **Frontend**: Flutter 3.16+
- **Backend**: Supabase (Auth, Postgres, pgvector for RAG)
- **AI Orchestration**: OpenRouter (Claude 3.5 Sonnet + GPT-4o Mini)
- **Monetization**: RevenueCat
- **OCR**: Google Vision API
- **Voice**: Whisper Large v3 via Groq

## Project Structure

```
aura/
├── lib/
│   ├── core/
│   │   ├── config/         # App configuration
│   │   ├── l10n/           # Localization (PT-BR, ES-MX)
│   │   ├── models/         # Data models
│   │   ├── router/         # Navigation
│   │   ├── theme/          # Glassmorphism UI theme
│   │   └── widgets/        # Shared widgets
│   ├── features/
│   │   ├── chat/           # AI chat functionality
│   │   ├── document_chat/  # RAG document Q&A
│   │   ├── home/           # Home screen & action gallery
│   │   ├── monetization/   # RevenueCat paywall
│   │   ├── onboarding/     # Splash & onboarding
│   │   ├── settings/       # App settings
│   │   └── voice/          # Voice recording & transcription
│   └── main.dart
├── supabase/
│   ├── functions/          # Edge Functions
│   │   ├── ai-chat/        # OpenRouter proxy
│   │   ├── process-document/
│   │   ├── query-document/
│   │   ├── whisper-transcribe/
│   │   └── ocr-scan/
│   └── migrations/         # Database schema
├── codemagic.yaml          # CI/CD configuration
└── pubspec.yaml
```

## Getting Started

### Prerequisites

- Flutter 3.16+
- Supabase CLI
- Xcode (for iOS)
- Android Studio

### Environment Setup

1. Clone the repository:
```bash
git clone https://github.com/yourorg/aura-ai.git
cd aura-ai
```

2. Install dependencies:
```bash
flutter pub get
```

3. Configure environment variables:
```bash
# Create .env file with:
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_anon_key
OPENROUTER_API_KEY=your_openrouter_key
REVENUECAT_IOS_KEY=your_ios_key
REVENUECAT_ANDROID_KEY=your_android_key
GOOGLE_VISION_API_KEY=your_vision_key
GROQ_API_KEY=your_groq_key
```

4. Start Supabase locally:
```bash
supabase start
supabase db push
supabase functions serve
```

5. Run the app:
```bash
flutter run
```

## Deployment

### Codemagic CI/CD

The project is configured for automated deployment via Codemagic:

- **iOS**: Builds and submits to TestFlight
- **Android**: Builds and submits to Google Play Internal Track

Trigger a build by pushing to `main` or creating a version tag (`v*`).

### Manual Deployment

```bash
# iOS
flutter build ipa --release

# Android
flutter build appbundle --release
```

## Localization

The app supports two locales:

| Locale | Region | Address Style |
|--------|--------|---------------|
| pt-BR  | Brazil | "Você" |
| es-MX  | Mexico | "Tú" |

## Monetization

- **Free tier**: 2 messages
- **Premium**: $6.99 USD/week (localized pricing)
  - Brazil: R$ 34,90/week
  - Mexico: $129 MXN/week
- **Trial**: 3 days free

## Contributing

1. Fork the repository
2. Create a feature branch
3. Submit a pull request

## License

Proprietary - All rights reserved

---

Built with ❤️ for Latin America
