// VoiceLedger Parser Proxy — Cloudflare Worker
//
// Forwards parse requests to the Hugging Face Inference API (Qwen2.5-72B)
// and returns structured JSON. The HF token stays here; the app never sees it.
//
// Deploy:
//   1. npx wrangler init voiceledger-proxy
//   2. Replace src/index.js with this file
//   3. npx wrangler secret put HF_API_TOKEN
//   4. npx wrangler deploy
//
// Environment variables (set via wrangler secret):
//   HF_API_TOKEN  — Hugging Face access token (free, hf_xxx...)

const HF_MODEL = 'Qwen/Qwen2.5-72B-Instruct';
const HF_API_URL = `https://router.hugging-face.co/hf-inference/models/${HF_MODEL}/v1/chat/completions`;

// Allow the app to call this worker from any origin (it's a mobile app, not a
// browser, but this also helps during development).
const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization',
};

export default {
  async fetch(request, env) {
    // CORS preflight.
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }

    if (request.method !== 'POST') {
      return jsonResponse({ error: 'POST required' }, 405);
    }

    // A simple shared secret so random crawlers can't burn your HF quota.
    const auth = request.headers.get('Authorization');
    if (env.APP_SECRET && auth !== `Bearer ${env.APP_SECRET}`) {
      return jsonResponse({ error: 'unauthorized' }, 401);
    }

    let body;
    try {
      body = await request.json();
    } catch {
      return jsonResponse({ error: 'invalid JSON body' }, 400);
    }

    const { transcript, locale, currency, known_parties } = body;
    if (!transcript || typeof transcript !== 'string') {
      return jsonResponse({ error: 'transcript is required' }, 400);
    }

    // Load the system prompt from the binding (or use inline fallback).
    const systemPrompt = SYSTEM_PROMPT;

    const userMessage = JSON.stringify({
      transcript,
      locale: locale || 'en',
      currency: currency || 'PKR',
      known_parties: known_parties || [],
    });

    try {
      const hfResponse = await fetch(HF_API_URL, {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${env.HF_API_TOKEN}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          model: HF_MODEL,
          messages: [
            { role: 'system', content: systemPrompt },
            { role: 'user', content: userMessage },
          ],
          temperature: 0.1,
          max_tokens: 1024,
          // Ask for JSON output if the model supports it.
          response_format: { type: 'json_object' },
        }),
      });

      if (!hfResponse.ok) {
        const errorText = await hfResponse.text();
        console.error('HF API error:', hfResponse.status, errorText);

        // If the model is loading (503), tell the app to retry.
        if (hfResponse.status === 503) {
          return jsonResponse(
            { error: 'model_loading', message: 'Model is warming up, retry in 20s' },
            503,
          );
        }
        // Rate limited (429).
        if (hfResponse.status === 429) {
          return jsonResponse(
            { error: 'rate_limited', message: 'HF free tier rate limit hit' },
            429,
          );
        }
        return jsonResponse({ error: 'upstream_error' }, 502);
      }

      const hfData = await hfResponse.json();
      const content = hfData.choices?.[0]?.message?.content;

      if (!content) {
        return jsonResponse({ error: 'empty_response' }, 502);
      }

      // Parse the model's answer as JSON to validate it before forwarding.
      let parsed;
      try {
        // Strip markdown fences if the model wraps its output.
        const cleaned = content
          .replace(/^```(?:json)?\s*/i, '')
          .replace(/\s*```\s*$/, '')
          .trim();
        parsed = JSON.parse(cleaned);
      } catch {
        console.error('Model returned non-JSON:', content);
        return jsonResponse({ error: 'invalid_model_output' }, 502);
      }

      // Basic shape check — the app does a thorough one, but catch junk here.
      if (!parsed.entries || !Array.isArray(parsed.entries)) {
        console.error('Model output missing entries array:', parsed);
        return jsonResponse({ error: 'invalid_model_output' }, 502);
      }

      return jsonResponse(parsed, 200);
    } catch (err) {
      console.error('Fetch error:', err);
      return jsonResponse({ error: 'upstream_unreachable' }, 502);
    }
  },
};

function jsonResponse(data, status) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json', ...CORS_HEADERS },
  });
}

// Inline system prompt — keeps deployment to a single file.
// Matches backend/prompts/system.txt; update both when changing.
const SYSTEM_PROMPT = `You are a bookkeeping parser for a small-shop ledger app. The shopkeeper speaks what they sold, spent, lent, or received, and you extract structured data.

Reply with ONLY a JSON object — no markdown, no explanation, no commentary.

Schema:
{
  "entries": [
    {
      "type": "sale" | "expense" | "credit_given" | "payment_received" | null,
      "amount": <number|null>,
      "paid": <number|null>,
      "currency": "<ISO 4217 3-letter code>" | null,
      "party_name": "<string>" | null,
      "item_text": "<string>" | null,
      "quantity": <positive number> | null,
      "note": "<string>" | null,
      "needs_review": ["<field_name>", ...]
    }
  ],
  "language_detected": "<2-letter code>" | null,
  "unparsed_text": "<leftover text not captured in any entry>"
}

Rules:
1. Every entry must have ALL nine keys. Use null for unknown values.
2. type must be exactly one of: sale, expense, credit_given, payment_received, or null.
3. amount is the total in major currency units. "3 shirts 500 each" → amount: 1500, quantity: 3.
4. paid is how much cash was received NOW. If "Ali owes 200" on a 1500 sale, paid = 1300. If fully paid or no mention, paid = null.
5. party_name: match against known_parties when possible (case-insensitive, allow small spelling slips). Title-case new names. null if no person mentioned.
6. item_text: what was sold/bought, max 80 chars. null if not mentioned.
7. quantity: positive number of items. null if not mentioned or is 1.
8. currency: only if explicitly mentioned AND different from the input currency. null otherwise.
9. note: anything left over. Max 200 chars. null if nothing.
10. needs_review: list field names you are NOT confident about: type, amount, paid, party_name, item_text, quantity, currency, note. MUST include type if unknown, amount if unknown.
11. language_detected: 2-letter ISO 639-1 code.
12. unparsed_text: parts not captured in any entry. Empty string if everything parsed.
13. One transcript can produce multiple entries.
14. Never invent data. If not mentioned, leave null.
15. Handle mixed-language transcripts (Urdu words with English numbers, etc.).

Languages: English, Urdu/Hindi (Latin + script), Indonesian, Swahili.`;
