// Supabase Edge Function: Query Document using RAG
// Uses pgvector for semantic search and OpenRouter for response generation

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const OPENROUTER_API_KEY = Deno.env.get("OPENROUTER_API_KEY") || "";
const SUPABASE_URL = Deno.env.get("SUPABASE_URL") || "";
const SUPABASE_SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";

interface QueryRequest {
  document_id: string;
  query: string;
  region: string;
}

// Get embeddings for query
async function getEmbedding(text: string): Promise<number[]> {
  const response = await fetch("https://openrouter.ai/api/v1/embeddings", {
    method: "POST",
    headers: {
      "Authorization": `Bearer ${OPENROUTER_API_KEY}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      model: "openai/text-embedding-3-small",
      input: text,
    }),
  });

  if (!response.ok) {
    throw new Error(`Embedding error: ${await response.text()}`);
  }

  const data = await response.json();
  return data.data[0].embedding;
}

// Generate answer using OpenRouter
async function generateAnswer(
  query: string,
  context: string,
  region: string
): Promise<string> {
  const isBrazil = region === "BR";
  const systemPrompt = isBrazil
    ? `Você é a Aura, uma assistente executiva proativa. Responda às perguntas do usuário baseando-se APENAS no contexto fornecido abaixo.

CONTEXTO DO DOCUMENTO:
${context}

REGRAS:
- Use "você" para se dirigir ao usuário
- Seja concisa e direta
- Se a informação não estiver no contexto, diga claramente
- Cite trechos relevantes quando apropriado
- Responda em português brasileiro`
    : `Eres Aura, una asistente ejecutiva proactiva. Responde las preguntas del usuario basándote SOLO en el contexto proporcionado abajo.

CONTEXTO DEL DOCUMENTO:
${context}

REGLAS:
- Usa "tú" para dirigirte al usuario
- Sé concisa y directa
- Si la información no está en el contexto, dilo claramente
- Cita fragmentos relevantes cuando sea apropiado
- Responde en español mexicano`;

  const response = await fetch("https://openrouter.ai/api/v1/chat/completions", {
    method: "POST",
    headers: {
      "Authorization": `Bearer ${OPENROUTER_API_KEY}`,
      "Content-Type": "application/json",
      "HTTP-Referer": "https://aura-ai.app",
      "X-Title": "Aura AI",
    },
    body: JSON.stringify({
      model: "anthropic/claude-3.5-sonnet",
      messages: [
        { role: "system", content: systemPrompt },
        { role: "user", content: query },
      ],
      max_tokens: 2048,
      temperature: 0.3, // Lower temperature for factual responses
    }),
  });

  if (!response.ok) {
    throw new Error(`Generation error: ${await response.text()}`);
  }

  const data = await response.json();
  return data.choices?.[0]?.message?.content || "No response generated";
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
    const body: QueryRequest = await req.json();
    const { document_id, query, region } = body;

    if (!document_id || !query) {
      return new Response(
        JSON.stringify({ error: "document_id and query required" }),
        { status: 400, headers: { "Content-Type": "application/json" } }
      );
    }

    // Initialize Supabase client
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_KEY);

    // Get query embedding
    const queryEmbedding = await getEmbedding(query);

    // Semantic search using pgvector
    // Uses the match_document_chunks function created in migrations
    const { data: chunks, error: searchError } = await supabase.rpc(
      "match_document_chunks",
      {
        query_embedding: queryEmbedding,
        match_document_id: document_id,
        match_threshold: 0.5,
        match_count: 5,
      }
    );

    if (searchError) {
      throw new Error(`Search error: ${searchError.message}`);
    }

    if (!chunks || chunks.length === 0) {
      return new Response(
        JSON.stringify({
          answer: region === "BR"
            ? "Não encontrei informações relevantes no documento para responder essa pergunta."
            : "No encontré información relevante en el documento para responder esa pregunta.",
        }),
        {
          headers: {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*",
          },
        }
      );
    }

    // Combine relevant chunks as context
    const context = chunks
      .map((chunk: { content: string }) => chunk.content)
      .join("\n\n---\n\n");

    // Generate answer using LLM
    const answer = await generateAnswer(query, context, region);

    return new Response(
      JSON.stringify({
        answer,
        sources: chunks.length,
      }),
      {
        headers: {
          "Content-Type": "application/json",
          "Access-Control-Allow-Origin": "*",
        },
      }
    );
  } catch (error) {
    console.error("Error querying document:", error);
    return new Response(
      JSON.stringify({ error: "Query failed", message: error.message }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});
