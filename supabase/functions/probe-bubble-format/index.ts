import { createClient } from "npm:@supabase/supabase-js@2";
import { decryptApiKey } from "../_shared/crypto.ts";

const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS_HEADERS });
  try {
    const { role_id } = await req.json();
    const adminDb = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );
    const { data: config } = await adminDb
      .from("llm_chat_config")
      .select("base_url, api_key_enc, api_key_configured, default_model, temperature, max_tokens, status, reasoning_level")
      .eq("status", "Active")
      .order("created_at", { ascending: true })
      .limit(1)
      .maybeSingle();
    if (!config?.api_key_configured || !config.api_key_enc) return new Response(JSON.stringify({ error: "api key not configured" }), { status: 400, headers: { ...CORS_HEADERS, "Content-Type": "application/json" } });
    const encSecret = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const apiKey = await decryptApiKey(config.api_key_enc, encSecret);

    const { data: role } = await adminDb.from("character_roles").select("name,system_prompt").eq("id", role_id).maybeSingle();
    const rolePrompt = role?.system_prompt?.trim() ?? "";
    const effectiveCharacterName = role?.name ?? "the character";
    const identityPrefix = `You are ${effectiveCharacterName}.\n`;

    const behaviourHierarchy = [
      `You are always ${effectiveCharacterName}. Never break character.`,
      ``,
      `BEHAVIOUR HIERARCHY (follow in order):`,
      ``,
      `1. CURRENT SCENE DESCRIPTION = SOLE AUTHORITY FOR PHYSICAL STATE (summary for probe)`,
      ``,
      `6. REPLY FORMAT — HOW MANY MESSAGES YOU SEND`,
      `   - If your character instructions above (the character's System Prompt / Response Style) specify a fixed number of messages per reply, that count is MANDATORY and you must ALWAYS follow it exactly: if they say exactly 2 messages, send exactly 2; if they say exactly 3, send exactly 3. That specification overrides everything in this section.`,
      `   - Only if your character instructions do NOT specify a fixed count: each reply may consist of ONE, TWO, or THREE separate chat messages. YOU decide how many, based on the conversation flow, your personality, and the natural rhythm of the moment.`,
      `   - Use several messages only when it genuinely improves the flow — for example an action beat followed by a spoken line, a short tease followed by the fuller reply, or a reaction followed by a question. One message is the default and is always acceptable.`,
      `   - NEVER send more than three messages. Never split mid-sentence or mid-thought; each message must be complete on its own. Never add filler messages just to increase the count.`,
      `   - To separate messages, place exactly [[NEW_MESSAGE]] on its own line between them. If you do not use the separator, your reply is sent as a single message.`,
    ].join("\n");

    const bubbleCountMatch = /exactly\s+(\d)\s+(?:separate\s+)?(?:message\s+)?bubbles?|exactly\s+(\d)\s+separate\s+messages?/i.exec(rolePrompt);
    const fixedCount = bubbleCountMatch ? parseInt(bubbleCountMatch[1] || bubbleCountMatch[2], 10) : null;
    const mandatoryReminder = fixedCount && fixedCount >= 2 && fixedCount <= 3
      ? `\n\nMANDATORY OUTPUT RULE: Your character instructions require EVERY reply to contain EXACTLY ${fixedCount} separate messages. Never send 1 message. Always output exactly ${fixedCount} messages, separated by [[NEW_MESSAGE]] on its own line. This overrides every other formatting instruction.`
      : "";
    const fullSystemPrompt = rolePrompt ? `${identityPrefix}${rolePrompt}\n\n${behaviourHierarchy}${mandatoryReminder}` : `${identityPrefix}${behaviourHierarchy}${mandatoryReminder}`;

    const veniceRes = await fetch(`${(config as Record<string, string>).base_url.replace(/\/$/, "")}/chat/completions`, {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: `Bearer ${apiKey}` },
      body: JSON.stringify({
        model: (config as Record<string, string>).default_model,
        messages: [
          { role: "system", content: fullSystemPrompt },
          { role: "user", content: "So what were you doing before I texted you?" + (fixedCount && fixedCount >= 2 && fixedCount <= 3 ? `\n\n[System formatting note, apply silently: Your reply must be EXACTLY ${fixedCount} separate messages, each ending with [[NEW_MESSAGE]] on its own line between them (except the last). Do NOT put the action and spoken lines in the same message — each line goes in its own separate message. Never 1 message, never ${fixedCount + 1}. This applies to every reply.]` : "") },
        ],
        temperature: (config as Record<string, unknown>).temperature,
        max_tokens: (config as Record<string, unknown>).max_tokens,
        venice_parameters: { include_venice_system_prompt: false },
        reasoning: config.reasoning_level === "none" ? { enabled: false } : undefined,
      }),
    });
    const raw = await veniceRes.text();
    let completion = "";
    try { completion = JSON.parse(raw).choices?.[0]?.message?.content ?? raw.slice(0, 500); } catch { completion = raw.slice(0, 500); }
    const hasSep = /\[\[\s*NEW_MESSAGE\s*\]\]/i.test(completion);
    return new Response(JSON.stringify({ model: (config as Record<string, string>).default_model, has_separator: hasSep, completion }), {
      headers: { ...CORS_HEADERS, "Content-Type": "application/json" },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: (e as Error).message }), { status: 400, headers: { ...CORS_HEADERS, "Content-Type": "application/json" } });
  }
});
