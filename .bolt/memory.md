# Project memory

## Product intent & audience

- **VirgoPlay** — creator-focused web platform: creator portal, child-creator profiles, public test chat for roleplay with AI characters, promotional landing page with footer.
- Legal pages (Terms, Privacy) currently lack a contact email.
- Client signup requires an 18+ age gate (mandatory DOB on Create Account only; Sign In and the 18+ consent popup on chat library/chat pages remain unchanged).

## Brand personality & voice

- Friendly "email us" support format with mailto links plus plain-text address in HelpSupportModal and ChildProfilePage.
- Domain transition in progress: `virgoplay.net` → `virgoimagination.com`.

## Visual design & UX direction

- Vite + React; build output in `dist/` (regenerated on build, never hand-edited).
- Preserve existing VirgoPlay design system and chat bubble appearance; no full redesign.
- **Test chat**: assistant messages via extended Markdown renderer; user bubbles plain text; assistant bubble `whitespace-pre-wrap` narrowed to avoid Markdown spacing conflicts. Sequential multi-bubble delivery with typing animation, locked input during sequence, per-bubble auto-scroll, clean abort on unmount/new send/failure.
- **DOB signup field** (Create Account tab only): sits above Continue with Google, matches existing form styling, prefills from localStorage and saves on change, editable.

## Decisions, constraints & rationale

- User requires full investigation and explicit approval before file modifications. Change-log convention: append per change to `update.md`, don't consume previous heading.
- **DOB signup (implemented, deployed, approved)**: nullable `date_of_birth` column added to `clients` (migration applied live + in repo; existing clients unaffected). Both Continue with Google and Send verification code disabled until a valid DOB showing 18+ is entered; under-18 shows "You must be at least 18 years old to create an account". DOB saved on signup for both paths; Google path carries DOB via a short-lived cookie through the OAuth redirect. Stored DOB is never overwritten on later sign-ins. Both changed edge functions deployed; typecheck and build pass. Consent popup, chat, credits, login sessions untouched.
- **Email migration pending**: `support@virgoplay.net` → `contact@virgoimagination.com` (6 occurrences, 2 files). Scope: Minimal (emails only) vs Extended (+ 2 reset-link URLs + 2 `noreply@` senders) — decision outstanding.
- **Dynamic Section 6 injection (deployed, approved)**: `public-test-chat` edge function builds Section 6 of `behaviourHierarchy` from regex on role `system_prompt` ("exactly N bubbles/messages"). N=2–3: hard mandate for exactly N messages joined by `[[NEW_MESSAGE]]`, framed as one continuous thought like human texting; bubbles may mix narration/dialogue, splits only at natural breaks. No count found → default wording. No retry/extra LLM call, no frontend/DB changes. Pluralization fix deployed after.
- **Live compliance (honest)**: 2-bubble role — 8/11 runs exact; failures return a single bubble verbatim (no incorrect splits). No-fixed-count role: 3/3 single bubble. **Compliance not guaranteed**; retry call or model switch remain out of scope. 3-bubble case verified only synthetically.
- **Session-minting lockdown (live DB, approved)**: `create_client_session`, `verify_client_session`, `revoke_client_sessions` revoked from PUBLIC/anon/authenticated, granted to `service_role` only (migrations `20261219120000…`, `20261219193000…`); login edge functions use service-role admin client; public wrapper `verify_session_for_client` stays anon/authenticated. All seven privilege checks passed. Rollback plan on file, intentionally not run.
- Not a git repository — no commit SHAs; tracked via files and `update.md`.
- Persistence: flat `history` array in localStorage and `client_chat_messages`; multi-bubble save/restore needs no extra code.
- Prompt assembly (index.ts ~433–479): `identityPrefix + role.system_prompt + "\n\n" + behaviourHierarchy`.
- Future hardening (not done): clients table policies, chat tables, other functions/policies; existing `client_sessions` rows/tokens untouched.

## Open questions & assumptions

- Residual LLM non-compliance (~1 in 4 sample): one-time reformat retry vs model switch — undecided.
- Email scope decision (Minimal vs Extended) pending; whether `noreply@` senders and reset URLs migrate domains.
- Assumption: `dist/` occurrences need no manual action.
- No browser tool: user to manually verify DOB signup flows (email + Google, under-18 gating, prefill, DB values, no-overwrite on repeat sign-in), `/test-chat` sequential delivery, history persistence, and post-migration login/logout/session-check flows.