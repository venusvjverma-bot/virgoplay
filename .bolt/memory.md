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
- **Public test chat**: assistant messages render via an extended Markdown renderer — bold/italic, H1–H3, nested lists, blockquotes, inline code, code blocks, horizontal rules, tables, links. Scoped bubble typography; `whitespace-pre-wrap` on bubbles conflicts with Markdown block spacing (narrowed). User bubbles remain plain text.
- Preserve existing VirgoPlay design system, colours, themes, and chat bubble appearance; avoid full chat redesign.
- **Sequential bubble delivery** (implemented): multi-bubble responses reveal one at a time in original order — the existing Typing animation shows before each bubble (reused styling, no new animation); bubbles never all appear simultaneously; input stays locked (existing sending state) for the whole sequence; auto-scroll maintained per bubble; clean abort on unmount/new send/failure.
- **HelpSupportModal**: shared component reachable from creator dashboard/nav; support email as clickable mailto link + plain text below.
- **ChildProfilePage**: two separate support-contact blocks, each with mailto link + plain-text address.

## Decisions, constraints & rationale

- User requires full investigation and explicit approval before any file modifications.
- Contact email replacement pending: `support@virgoplay.net` → `contact@virgoimagination.com` (6 occurrences across 2 source files). Scope options: **Minimal** (emails only) vs **Extended** (also 2 reset-link URLs + 2 `noreply@virgoplay.net` senders). Sender changes depend on email provider's verified domain.
- **Multi-bubble chat backend** (unchanged, frontend-only contract): edge function `supabase/functions/public-test-chat/index.ts` emits 1–3 messages separated by `[[NEW_MESSAGE]]`; backend splits, trims, drops empties, caps at 3, falls back to single bubble; returns `replies[]` plus backward-compatible `reply`. Venice integration, model config, scene logic, auth untouched.
- Frontend filters non-string/empty replies, hard 3-bubble cap, consecutive-duplicate collapsing; scene description marker on first bubble, unlock invitation on last; scene progression (`sceneReplyCount`) increments once per user turn, not per bubble.
- Persistence is a flat `history` array in localStorage and `client_chat_messages` — multi-bubble save/restore/resend needs no extra code.
- Session log convention: `update.md` is appended per change; watch that edits don't consume the previous entry's heading.
- Sequential reveal implemented in `src/pages/PublicTestChatPage.tsx` (only file changed): dedicated `typing` flag alongside existing sending state, reveal loop after response; single-bubble path untouched.

## Open questions & assumptions

- Awaiting user approval on scope (Minimal vs Extended) for email/domain replacement.
- Whether `noreply@virgoplay.net` sender addresses and password-reset URLs should migrate to `virgoimagination.com`.
- Assumption: `dist/` occurrences need no manual action (auto-regenerated on next build).
- Browser verification pending (no browser tool): user should manually check `/test-chat` for sequential Typing-then-bubble delivery (1–3 bubbles), history persistence, and scene progression.