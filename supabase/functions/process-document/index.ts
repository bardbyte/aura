// Supabase Edge Function: Document Processing
// Extracts text from documents and creates embeddings for RAG

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const OPENROUTER_API_KEY = Deno.env.get("OPENROUTER_API_KEY") || "";
const SUPABASE_URL = Deno.env.get("SUPABASE_URL") || "";
const SUPABASE_SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";

interface ProcessRequest {
  document_id: string;
  storage_path: string;
  file_type: string;
}

// Simple text chunking function
function chunkText(text: string, chunkSize: number = 1000, overlap: number = 200): string[] {
  const chunks: string[] = [];
  let start = 0;

  while (start < text.length) {
    const end = Math.min(start + chunkSize, text.length);
    chunks.push(text.slice(start, end));
    start = end - overlap;
    if (start < 0) start = 0;
    if (end === text.length) break;
  }

  return chunks;
}

// Get embeddings using OpenRouter (via OpenAI compatible endpoint)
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
    const body: ProcessRequest = await req.json();
    const { document_id, storage_path, file_type } = body;

    if (!document_id || !storage_path) {
      return new Response(
        JSON.stringify({ error: "document_id and storage_path required" }),
        { status: 400, headers: { "Content-Type": "application/json" } }
      );
    }

    // Initialize Supabase client
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_KEY);

    // Download file from storage
    const { data: fileData, error: downloadError } = await supabase.storage
      .from("documents")
      .download(storage_path);

    if (downloadError) {
      throw new Error(`Failed to download file: ${downloadError.message}`);
    }

    // Extract text based on file type
    let extractedText = "";
    let pageCount: number | null = null;

    if (file_type === "txt") {
      extractedText = await fileData.text();
    } else if (file_type === "pdf") {
      // For PDF, we'd use a PDF parsing library
      // In production, use Google Vision API or similar
      // For now, return placeholder
      extractedText = await fileData.text(); // Simplified
      pageCount = 1; // Placeholder
    } else {
      // For other formats, attempt text extraction
      extractedText = await fileData.text();
    }

    // Chunk the text
    const chunks = chunkText(extractedText);

    // Create embeddings and store chunks
    for (let i = 0; i < chunks.length; i++) {
      const chunk = chunks[i];
      const embedding = await getEmbedding(chunk);

      // Store chunk with embedding in database
      const { error: insertError } = await supabase
        .from("document_chunks")
        .insert({
          document_id,
          chunk_index: i,
          content: chunk,
          embedding,
          metadata: { file_type, chunk_size: chunk.length },
        });

      if (insertError) {
        console.error(`Failed to insert chunk ${i}:`, insertError);
      }
    }

    // Update document status
    await supabase
      .from("documents")
      .update({
        status: "processed",
        page_count: pageCount,
        extracted_text: extractedText.slice(0, 1000), // Preview only
        processed_at: new Date().toISOString(),
      })
      .eq("id", document_id);

    return new Response(
      JSON.stringify({
        success: true,
        document_id,
        chunks_created: chunks.length,
        page_count: pageCount,
        text_preview: extractedText.slice(0, 500),
      }),
      {
        headers: {
          "Content-Type": "application/json",
          "Access-Control-Allow-Origin": "*",
        },
      }
    );
  } catch (error) {
    console.error("Error processing document:", error);
    return new Response(
      JSON.stringify({ error: "Processing failed", message: error.message }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});
