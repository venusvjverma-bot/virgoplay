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
- **Dynamic Section 6 injection (implemented & deployed, approved)**: `supabase/functions/public-test-chat/index.ts` builds Section 6 of `behaviourHierarchy` dynamically from a regex match on the role's `system_prompt` ("exactly N bubbles" / "exactly N separate messages"). For N=2 or 3: hard mandate for exactly N messages joined by `[[NEW_MESSAGE]]`, framed as one continuous thought split like human texting; each bubble may mix narration and dialogue; narration never separated from dialogue; splits only at natural breaks. No count found → previous default wording unchanged. No retry/extra LLM call, no mechanical splitting, no frontend/parsing/persistence/DB changes.
- One pluralization nit in the injected wording ("Never 2 message") was fixed with a second deploy.
- **Live compliance results (honest)**: 2-bubble role — 8/11 runs produced exactly 2 bubbles across two deploys (post-redeploy batch was 1/3); failures return a single bubble, output preserved verbatim (no incorrect splits). No-fixed-count role: 3/3 single bubble, default fully preserved. **Compliance is not guaranteed**; remaining options (retry call or model switch in admin config) are out of scope for now.
- Verification of 3-bubble case was synthetic (no real role configured for 3); regex and prompt rendering confirmed correct.
- Not a git repository — no commit SHAs exist; changes tracked via files and `update.md` entries.
- Persistence: flat `history` array in localStorage and `client_chat_messages`; multi-bubble save/restore needs no extra code.
- Prompt assembly (index.ts ~433–479): `identityPrefix + role.system_prompt + "\n\n" + behaviourHierarchy`.
- **Session-minting lockdown (applied to live DB, approved)**: migration `20261219120000_revoke_anon_create_client_session.sql` revoked EXECUTE on `public.create_client_session(uuid)` from PUBLIC/anon/authenticated, granted to `service_role` only; both login edge functions call it via service-role admin client. Closes unauthenticated client impersonation vector.
- **Helper lockdown (applied to live DB, approved)**: migration `20261219193000_revoke_anon_verify_revoke_client_session.sql` locked `verify_client_session(uuid, text)` and `revoke_client_sessions(uuid)` to service_role (revoked from PUBLIC/anon/authenticated). Closes force-logout and unauthenticated session-verification vectors. All seven privilege checks passed; public wrapper `verify_session_for_client` remains anon/authenticated for the frontend.
- Rollback plan on file (grant back to PUBLIC) exists but intentionally not run; user may report breakage in session check or logout flows.
- Future hardening (separate later step, not done): clients table policies, chat tables, other functions/policies, existing `client_sessions` rows/tokens untouched so far.

## Open questions & assumptions

- Residual LLM non-compliance (~1 in 4 in sample): user may later choose a one-time reformat retry or a model switch; not decided.
- Email scope decision (Minimal vs Extended) still pending; whether `noreply@` senders and reset URLs migrate domains.
- Assumption: `dist/` occurrences need no manual action (regenerated on build).
- No browser tool: user should manually verify `/test-chat` sequential delivery, history persistence, scene progression, and post-migration login/logout/session-check flows for both client login edge functions (helper revocations could affect them).