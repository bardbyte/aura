// Supabase Edge Function: Whisper Transcription
// Transcribes audio using Whisper via OpenRouter/Groq

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

const GROQ_API_KEY = Deno.env.get("GROQ_API_KEY") || "";

interface TranscribeRequest {
  audio: string; // Base64 encoded audio
  model?: string;
  language?: string;
}

serve(async (req: Request) => {
  // Handle CORS
  if (req.method === "OPTIONS") {
    return new Response(null, {
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Methods": "POST, OPTIONS",
        "Access-Control-Allow-Headers": "Content-Type, Authorization",
      },
    });
  }

  try {
    const body: TranscribeRequest = await req.json();
    const { audio, model = "whisper-large-v3", language = "auto" } = body;

    if (!audio) {
      return new Response(
        JSON.stringify({ error: "Audio data required" }),
        { status: 400, headers: { "Content-Type": "application/json" } }
      );
    }

    // Decode base64 audio
    const audioBytes = Uint8Array.from(atob(audio), (c) => c.charCodeAt(0));
    const audioBlob = new Blob([audioBytes], { type: "audio/m4a" });

    // Create form data for Groq API
    const formData = new FormData();
    formData.append("file", audioBlob, "audio.m4a");
    formData.append("model", model);

    // Auto-detect language for LatAm (Portuguese or Spanish)
    if (language !== "auto") {
      formData.append("language", language);
    }

    // Call Groq's Whisper API (faster and cheaper than OpenAI)
    const response = await fetch(
      "https://api.groq.com/openai/v1/audio/transcriptions",
      {
        method: "POST",
        headers: {
          "Authorization": `Bearer ${GROQ_API_KEY}`,
        },
        body: formData,
      }
    );

    if (!response.ok) {
      const error = await response.text();
      console.error("Groq transcription error:", error);
      return new Response(
        JSON.stringify({ error: "Transcription failed", details: error }),
        { status: response.status, headers: { "Content-Type": "application/json" } }
      );
    }

    const data = await response.json();

    return new Response(
      JSON.stringify({
        text: data.text,
        language: data.language || "detected",
        duration: data.duration,
      }),
      {
        headers: {
          "Content-Type": "application/json",
          "Access-Control-Allow-Origin": "*",
        },
      }
    );
  } catch (error) {
    console.error("Error in whisper-transcribe:", error);
    return new Response(
      JSON.stringify({ error: "Internal server error", message: error.message }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});
