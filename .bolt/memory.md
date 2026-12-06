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
- **Section 6 wording fix deployed (approved)**: REPLY FORMAT defers to the character's System Prompt as authoritative for bubble count. Correct but insufficient alone — model (qwen-3-7-plus, reasoning disabled) never emits `[[NEW_MESSAGE]]` for the 2-bubble role; prompt-engineering proved unreliable (end-of-system reminder 0/3, separate last system message 0/3, user-turn suffix 1/3).
- **Blank-line deterministic split REJECTED (user clarification)**: user's actual requirement is natural human-texting behavior — two consecutive bubbles forming one continuous thought, each bubble may mix narration and dialogue. A blank-line split would mechanically separate narration/dialogue (for the rigid-style role) or cut arbitrarily; user explicitly forbade continuing that approach.
- Requirement is content-level: only the model can decide natural break points → options: (a) probe alternative models (admin config, no code change) for reliable `[[NEW_MESSAGE]]` compliance — recommended smallest correct path; (b) test parked strengthened user-turn-suffix variant (prior data suggests ~1/3 compliance); (c) abort and keep single-bubble behavior, leaving deployed Section 6 as harmless/correct.
- Persistence: flat `history` array in localStorage and `client_chat_messages`; multi-bubble save/restore needs no extra code.
- Prompt assembly (index.ts ~433–479): `identityPrefix + role.system_prompt + "\n\n" + behaviourHierarchy`.

## Open questions & assumptions

- User decision outstanding: probe alternative models, test parked suffix variant, or stop (keep single-bubble unless model/user splits).
- Email scope decision (Minimal vs Extended) still pending; whether `noreply@` senders and reset URLs migrate domains.
- Assumption: `dist/` occurrences need no manual action (regenerated on build).
- No browser tool: user should manually verify `/test-chat` sequential delivery, history persistence, and scene progression after any fix.