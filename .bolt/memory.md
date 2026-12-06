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
- **Multi-bubble backend**: `supabase/functions/public-test-chat/index.ts` splits LLM output on `[[NEW_MESSAGE]]` (case-insensitive), trims, drops empties, caps at 3, returns `replies[]` + backward-compatible `reply`. Frontend caps at 3, collapses duplicates; scene marker on first bubble, unlock invitation on last.
- **Section 6 wording fix deployed (approved)**: REPLY FORMAT defers to the character's System Prompt as authoritative for bubble count (fixed count mandatory; roles without one default to model-decided 1–3). Correct but **insufficient alone**: for the 2-bubble role the model never emits `[[NEW_MESSAGE]]` — model-compliance issue (qwen-3-7-plus, reasoning disabled), worsened by the role's own style rules ("One action line. One spoken line.") and prompt recency.
- Placement experiments: end-of-system reminder 0/3; separate last system message 0/3; user-turn suffix 1/3 — none reliable; prompt engineering is a dead end.
- **Current approved-direction plan (not yet implemented — user requested inspect-only)**: deterministic **backend split** scoped to exactly-2-bubble roles. If role mandates exactly 2 and model returns 1 message with 2+ non-empty line-blocks, split at first blank-line boundary (role's style guarantees action-block/blank-line/spoken-block shape). ~15 lines in `index.ts` post-processing (~lines 594–604); one-line regex reads mandate from role `system_prompt`; hard guard keeps single bubble if structure doesn't match. Split happens before `replies[]` is returned, so frontend/persistence/scene logic untouched. Keep deployed Section 6 fix; scope to 2 (3-mandate roles keep prompt-only instruction); delete `probe-bubble-format` during the fix run.
- Persistence: flat `history` array in localStorage and `client_chat_messages`; multi-bubble save/restore needs no extra code.
- Prompt assembly (index.ts ~433–479): `identityPrefix + role.system_prompt + "\n\n" + behaviourHierarchy`.

## Open questions & assumptions

- Awaiting user go-ahead to implement the deterministic backend split; then live-verify (2-bubble role → 2 bubbles every time; no-fixed-count role untouched).
- Undeployed strengthened probe variant of the user-turn suffix is effectively superseded by the backend-split plan.
- Email scope decision (Minimal vs Extended) still pending; whether `noreply@` senders and reset URLs migrate domains.
- Assumption: `dist/` occurrences need no manual action (regenerated on build).
- No browser tool: user should manually verify `/test-chat` sequential delivery, history persistence, and scene progression after any fix.