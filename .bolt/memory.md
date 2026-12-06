# Project memory

## Product intent & audience

- **VirgoPlay** is a creator-focused web platform with a creator portal, child-creator profiles, and a public test chat for roleplay with AI characters.
- Includes a promotional/landing page (with footer) and authenticated portal areas.
- Has legal pages: Terms & Conditions, Privacy Policy (currently contain no contact email).

## Brand personality & voice

- Public-facing support contact presented in friendly "email us" format with mailto links alongside plain-text address display.
- Domain identity transitioning from `virgoplay.net` to `virgoimagination.com`.

## Visual design & UX direction

- Vite + React frontend; build output in `dist/` (regenerates on build, not hand-edited).
- **Public test chat**: assistant messages render via an extended Markdown renderer; user bubbles remain plain text. `whitespace-pre-wrap` on assistant bubbles was narrowed to avoid Markdown block-spacing conflicts.
- Preserve existing VirgoPlay design system, colours, themes, and chat bubble appearance; avoid full chat redesign.
- **Sequential bubble delivery** (implemented): multi-bubble responses reveal one at a time in order; typing animation before each bubble; input locked for whole sequence; auto-scroll per bubble; clean abort on unmount/new send/failure.
- **HelpSupportModal** and ChildProfilePage support blocks use clickable mailto links + plain-text address.

## Decisions, constraints & rationale

- User requires full investigation and explicit approval before any file modifications. Session log convention: `update.md` appended per change; don't consume the previous entry's heading.
- Contact email replacement pending: `support@virgoplay.net` → `contact@virgoimagination.com` (6 occurrences, 2 files). Scope options: **Minimal** (emails only) vs **Extended** (also 2 reset-link URLs + 2 `noreply@virgoplay.net` senders).
- **Multi-bubble backend**: edge function `supabase/functions/public-test-chat/index.ts` splits LLM output on `[[NEW_MESSAGE]]` (case-insensitive), trims, drops empties, caps at 3, falls back to single bubble; returns `replies[]` + backward-compatible `reply`. Frontend caps at 3, collapses consecutive duplicates; scene marker on first bubble, unlock invitation on last; scene progression once per user turn.
- Persistence: flat `history` array in localStorage and `client_chat_messages` — multi-bubble save/restore needs no extra code.
- **Prompt assembly** (index.ts ~433–479): `fullSystemPrompt = identityPrefix + role.system_prompt + "\n\n" + behaviourHierarchy`.
- **Section 6 fix applied & deployed (approved)**: REPLY FORMAT now defers to the character's System Prompt as authoritative for bubble count (fixed count = mandatory; only roles without one fall back to model-decided 1–3, default 1). Assembled prompt verified conflict-free.
- **Wording fix alone is insufficient** (diagnosed via live tests + temporary probe `probe-bubble-format`): for the 2-bubble role the model never emits `[[NEW_MESSAGE]]` — a model-compliance issue. Dragging factors: role's own style rules ("2–3 short sentences… One action line. One spoken line."), recency (system prompt sits behind scene/history/user turn), and the model (qwen-3-7-plus, reasoning disabled) under-weighting mid-prompt mandates.
- Placement experiments: end-of-system-prompt reminder 0/3; separate last system message 0/3; **suffix appended server-side to the last user turn 1/3** — only lever that worked. Strengthened suffix (explicitly resolves the "one action line, one spoken line" conflict) written in probe but **not yet deployable** (deploy tool budget-capped).
- Fallback option if model stays unreliable: backend splitting — if role mandates N but model returns 1, function splits on lines (action/spoken already separate lines).

## Open questions & assumptions

- Awaiting user go-ahead to deploy `probe-bubble-format` (deployed but latest strengthened variant undeployed) and test the strengthened user-turn suffix over several runs; then port the mechanism to `public-test-chat` and redeploy if compliance is high.
- Backend-split fallback vs continued prompt-engineering if compliance stays flaky.
- Email scope decision (Minimal vs Extended) still pending; whether `noreply@` senders and reset URLs migrate domains.
- Probe deletion after testing (`probe-bubble-format` is harmless: read-only, no data writes).
- Assumption: `dist/` occurrences need no manual action (regenerated on build).
- Browser verification pending (no browser tool): user should manually verify `/test-chat` sequential delivery, history persistence, and scene progression after any fix.