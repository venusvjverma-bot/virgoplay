# Project memory

## Product intent & audience

- **VirgoPlay** is a creator-focused web platform with a creator portal, child-creator profiles, and a public test chat for roleplay with AI characters.
- Includes a promotional/landing page (with footer) and authenticated portal areas.
- Legal pages (Terms, Privacy) currently contain no contact email.

## Brand personality & voice

- Support contact shown in friendly "email us" format with mailto links alongside plain-text address.
- Domain transition in progress: `virgoplay.net` → `virgoimagination.com`.

## Visual design & UX direction

- Vite + React frontend; build output in `dist/` (regenerates on build, not hand-edited).
- **Public test chat**: assistant messages render via extended Markdown renderer; user bubbles plain text; `whitespace-pre-wrap` narrowed on assistant bubbles to avoid Markdown spacing conflicts.
- Preserve existing VirgoPlay design system and chat bubble appearance; avoid full redesign.
- **Sequential bubble delivery (implemented)**: multi-bubble responses reveal one at a time with typing animation; input locked during sequence; per-bubble auto-scroll; clean abort on unmount/new send/failure.
- HelpSupportModal and ChildProfilePage support blocks use clickable mailto + plain-text address.

## Decisions, constraints & rationale

- User requires full investigation and explicit approval before any file modifications. Session log convention: append per change to `update.md`, don't consume the previous heading.
- **Email migration pending**: `support@virgoplay.net` → `contact@virgoimagination.com` (6 occurrences, 2 files). Scope options: Minimal (emails only) vs Extended (+ 2 reset-link URLs + 2 `noreply@` senders). User decision outstanding.
- **Multi-bubble backend (structure complete, pending approval)**: `supabase/functions/public-test-chat/index.ts` splits LLM output on `[[NEW_MESSAGE]]` (case-insensitive), trims, drops empties, caps at 3, returns `replies[]` + backward-compatible `reply`. Frontend caps at 3, collapses duplicates; scene marker on first bubble, unlock invitation on last. Pipeline preserves bubble content verbatim — narration (`*...*`) and dialogue (`"..."`) never separated; no blank-line splitting (explicitly forbidden).
- **Requirement refinement (user)**: character's System Prompt decides bubble count; backend must preserve it; bubbles must feel like natural human texting (continuous thought, mixed narration/dialogue per bubble). User directed: focus on backend/prompt structure, don't investigate model capability.
- **Feasibility reported (approved? pending)**: backend structure already satisfies requirements; only gap is prompt side. Proposed minimal change (~8 lines, prompt-assembly block ~433–479): regex-detect mandated count ("exactly N bubbles/N separate messages") from role's `system_prompt`, dynamically replace Section 6 bullets with a hard directive (exact count, `[[NEW_MESSAGE]]` separators, natural-texting framing); default wording if no count found. No parsing/frontend/DB changes.
- Optional enhancement proposed: one-time reformat retry on under-count (~15 lines, extra LLM call only on non-compliance).
- Prior evidence (from earlier session, not re-investigated per user): model (qwen-3-7-plus, reasoning disabled) compliance with split instructions was unreliable (best variant 1/3); dynamic hard directive is the strongest prompt form but compliance can't be guaranteed without extra LLM call or mechanical split.
- Persistence: flat `history` array in localStorage and `client_chat_messages`; multi-bubble save/restore needs no extra code.
- Prompt assembly (index.ts ~433–479): `identityPrefix + role.system_prompt + "\n\n" + behaviourHierarchy`.
- **Section 6 wording fix already deployed (approved)**: REPLY FORMAT defers to character's System Prompt as authoritative for bubble count — correct baseline that the dynamic injection would build on.

## Open questions & assumptions

- Awaiting user approval to implement the dynamic Section 6 count injection (and decide on optional reformat retry); nothing modified or deployed yet.
- Email scope decision (Minimal vs Extended) still pending; whether `noreply@` senders and reset URLs migrate domains.
- Assumption: `dist/` occurrences need no manual action (regenerated on build).
- No browser tool: user should manually verify `/test-chat` sequential delivery, history persistence, and scene progression after any fix.