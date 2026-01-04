// Supabase Edge Function: OCR Scanning
// Uses Google Vision API for document scanning (CNPJ/SAT tax documents)

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

const GOOGLE_VISION_API_KEY = Deno.env.get("GOOGLE_VISION_API_KEY") || "";
const GOOGLE_VISION_URL = `https://vision.googleapis.com/v1/images:annotate?key=${GOOGLE_VISION_API_KEY}`;

interface OCRRequest {
  image: string; // Base64 encoded image
  document_type?: "cnpj" | "nfe" | "sat" | "rfc" | "cfdi" | "general";
}

interface OCRResult {
  text: string;
  structured_data: Record<string, string>;
  confidence: number;
}

// Extract CNPJ (Brazil)
function extractCNPJ(text: string): string | null {
  const cnpjPattern = /\d{2}\.?\d{3}\.?\d{3}\/?\d{4}-?\d{2}/g;
  const match = text.match(cnpjPattern);
  return match ? match[0] : null;
}

// Extract RFC (Mexico)
function extractRFC(text: string): string | null {
  const rfcPattern = /[A-ZÑ&]{3,4}\d{6}[A-Z0-9]{3}/g;
  const match = text.match(rfcPattern);
  return match ? match[0] : null;
}

// Extract common invoice fields
function extractInvoiceData(
  text: string,
  documentType: string
): Record<string, string> {
  const data: Record<string, string> = {};

  // Extract monetary values
  const moneyPattern = /(?:R\$|MXN|\$)\s*[\d.,]+/g;
  const moneyMatches = text.match(moneyPattern);
  if (moneyMatches && moneyMatches.length > 0) {
    data.total_value = moneyMatches[moneyMatches.length - 1];
  }

  // Extract dates
  const datePattern = /\d{1,2}[\/\-]\d{1,2}[\/\-]\d{2,4}/g;
  const dateMatches = text.match(datePattern);
  if (dateMatches && dateMatches.length > 0) {
    data.date = dateMatches[0];
  }

  // Document-specific extraction
  if (documentType === "cnpj" || documentType === "nfe") {
    const cnpj = extractCNPJ(text);
    if (cnpj) data.cnpj = cnpj;

    // NF-e number
    const nfePattern = /(?:NF-?e|Nota\s+Fiscal)\s*(?:N[°o]?\.?)?\s*(\d+)/i;
    const nfeMatch = text.match(nfePattern);
    if (nfeMatch) data.nfe_number = nfeMatch[1];
  }

  if (documentType === "rfc" || documentType === "cfdi" || documentType === "sat") {
    const rfc = extractRFC(text);
    if (rfc) data.rfc = rfc;

    // CFDI UUID
    const uuidPattern = /[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}/i;
    const uuidMatch = text.match(uuidPattern);
    if (uuidMatch) data.uuid = uuidMatch[0];
  }

  return data;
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
    const body: OCRRequest = await req.json();
    const { image, document_type = "general" } = body;

    if (!image) {
      return new Response(
        JSON.stringify({ error: "Image data required" }),
        { status: 400, headers: { "Content-Type": "application/json" } }
      );
    }

    // Call Google Vision API
    const visionResponse = await fetch(GOOGLE_VISION_URL, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        requests: [
          {
            image: { content: image },
            features: [
              { type: "TEXT_DETECTION" },
              { type: "DOCUMENT_TEXT_DETECTION" },
            ],
          },
        ],
      }),
    });

    if (!visionResponse.ok) {
      const error = await visionResponse.text();
      console.error("Google Vision error:", error);
      return new Response(
        JSON.stringify({ error: "OCR failed", details: error }),
        { status: visionResponse.status, headers: { "Content-Type": "application/json" } }
      );
    }

    const visionData = await visionResponse.json();
    const annotations = visionData.responses?.[0];

    if (!annotations) {
      return new Response(
        JSON.stringify({ error: "No text detected" }),
        { status: 400, headers: { "Content-Type": "application/json" } }
      );
    }

    const fullText = annotations.fullTextAnnotation?.text ||
                     annotations.textAnnotations?.[0]?.description || "";

    const confidence = annotations.fullTextAnnotation?.pages?.[0]?.confidence || 0.9;

    // Extract structured data based on document type
    const structuredData = extractInvoiceData(fullText, document_type);

    const result: OCRResult = {
      text: fullText,
      structured_data: structuredData,
      confidence,
    };

    return new Response(
      JSON.stringify(result),
      {
        headers: {
          "Content-Type": "application/json",
          "Access-Control-Allow-Origin": "*",
        },
      }
    );
  } catch (error) {
    console.error("Error in ocr-scan:", error);
    return new Response(
      JSON.stringify({ error: "Internal server error", message: error.message }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});
