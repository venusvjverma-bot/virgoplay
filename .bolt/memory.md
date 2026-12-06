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
- **Public test chat**: assistant messages render via an extended Markdown renderer (bold/italic, headings, nested lists, blockquotes, code, tables, links). `whitespace-pre-wrap` on bubbles conflicts with Markdown block spacing (narrowed). User bubbles remain plain text.
- Preserve existing VirgoPlay design system, colours, themes, and chat bubble appearance; avoid full chat redesign.
- **Sequential bubble delivery** (implemented): multi-bubble responses reveal one at a time in original order; existing Typing animation shows before each bubble; input stays locked for the whole sequence; auto-scroll per bubble; clean abort on unmount/new send/failure.
- **HelpSupportModal**: shared component reachable from creator dashboard/nav; support email as clickable mailto link + plain text below.
- **ChildProfilePage**: two separate support-contact blocks, each with mailto link + plain-text address.

## Decisions, constraints & rationale

- User requires full investigation and explicit approval before any file modifications. Session log convention: `update.md` appended per change; don't consume the previous entry's heading.
- Contact email replacement pending: `support@virgoplay.net` → `contact@virgoimagination.com` (6 occurrences across 2 source files). Scope options: **Minimal** (emails only) vs **Extended** (also 2 reset-link URLs + 2 `noreply@virgoplay.net` senders).
- **Multi-bubble chat backend**: edge function `supabase/functions/public-test-chat/index.ts` splits LLM output on `[[NEW_MESSAGE]]` (case-insensitive), trims, drops empties, caps at 3, falls back to single bubble; returns `replies[]` plus backward-compatible `reply`.
- Frontend filters non-string/empty replies, hard 3-bubble cap, consecutive-duplicate collapsing; scene description marker on first bubble, unlock invitation on last; scene progression increments once per user turn, not per bubble.
- Persistence: flat `history` array in localStorage and `client_chat_messages` — multi-bubble save/restore needs no extra code.
- **Prompt assembly** (index.ts ~lines 433–479): `fullSystemPrompt = identityPrefix + role.system_prompt + "\n\n" + behaviourHierarchy`.
- **Root cause (multi-bubble bug, diagnosed 2025)**: appended `behaviourHierarchy` Section 6 "REPLY FORMAT" (lines 469–473) overrides role System Prompt mandates — it says "YOU decide" bubble count and "one message is the default". In-chat user requests win because they're last in the message array with no conflicting rule. The "exactly 2 bubbles" instruction exists only in the "Milfy Aunt" role's stored prompt (verified in DB); nothing strips or merges messages downstream — parsing and frontend rendering are correct.
- **Recommended smallest fix (awaiting approval)**: one wording change in `behaviourHierarchy` Section 6 (lines 470–471) to defer to role-level fixed-bubble-count instructions, then redeploy. No DB/frontend/parsing changes needed.

## Open questions & assumptions

- Awaiting user approval on scope (Minimal vs Extended) for email/domain replacement.
- Whether `noreply@virgoplay.net` senders and password-reset URLs should migrate to `virgoimagination.com`.
- Awaiting user approval to apply the Section 6 behaviourHierarchy fix; should it apply to all roles or only "Milfy Aunt"? Note only 1 of 10 roles currently carries the 2-bubble instruction.
- Assumption: `dist/` occurrences need no manual action (auto-regenerated on next build).
- Browser verification pending (no browser tool): user should manually verify `/test-chat` sequential delivery, history persistence, and scene progression after any fix.