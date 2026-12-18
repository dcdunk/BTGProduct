# Mission Control — Claude Code Project Context

## What is this project?

Mission Control is an internal web app for the Blue Tees Golf product team. It's a dashboard for creating and managing specialized AI agents that help with product management workflows. Think of it as a self-hosted, team-shared AI assistant hub where each agent has a specific role (PRD writing, competitive research, brand copy, etc.).

## Commands

```bash
npm run dev          # Next.js dev server
npm run build
npm run lint         # next lint
npx tsc --noEmit     # typecheck
npm test             # vitest run
scripts/check.sh     # typecheck + lint, the fast checks the Stop hook runs
```

Environment variables are listed in `.env.example`.

## Key Architecture Decisions

1. **SQLite, not Postgres.** This is an internal tool for 5-10 users. SQLite in WAL mode is plenty. The database file lives at `./data/mission-control.db` (gitignored, because it holds encrypted API keys). Don't add connection pooling or migration tools; use raw SQL in `src/lib/db.ts`. To change the schema, use the `db-schema-change` skill.

2. **LLM Provider Abstraction.** All LLM calls go through the interface in `src/lib/llm/provider.ts`. Don't call provider SDKs directly from API routes. To add a provider, use the `add-llm-provider` skill.

3. **System Prompt Assembly** (`src/lib/llm/system-prompt.ts`, called from `/api/chat`). The order is workspace context files, agent context files, the agent's `system_prompt`, always-on skills, the active template, then an on-demand skill (single turn only). Don't cache assembled prompts; always build fresh from the DB.

4. **Streaming responses.** All chat endpoints return SSE streams. Don't add WebSocket support; SSE is sufficient.

5. **Encrypted API keys.** Provider API keys entered via the settings UI are encrypted with AES-256-GCM before storing in SQLite. The logic lives in `src/lib/crypto.ts`, not `src/lib/auth.ts`. The key comes from the `ENCRYPTION_SECRET` env var (64-char hex / 32 bytes). See `SECURITY_AUDIT.md` for the full encryption spec, key resolution order, and security checklist.

6. **Server-only enforcement.** Every file in `src/lib/llm/` and `src/lib/crypto.ts` starts with `import 'server-only'` and must not be imported by client components, because that would leak API keys into the browser bundle.

7. **Logging policy.** Don't log API keys (plaintext or encrypted). Don't log full request bodies for `/api/settings/api-keys` routes. Sanitize all LLM provider error messages before logging or returning them to the client, using the sanitizer in `src/lib/sanitize.ts` to redact key patterns.

## Seed data

Starter-pack agents (with their context files), skills and templates are defined in `context/seed-agents.json`, `context/seed-skills.json` and `context/seed-templates.json`, with agent assignments in `context/seed-assignments.json`, plus `context/workspace.md`. The seed in `src/lib/db.ts` only runs when the `agents` table is empty (first run), so edits to these files don't reach an existing database.

## Coding Conventions

- No `any` types unless absolutely necessary.
- Server Components by default. Use `'use client'` only for interactive components.
- Database queries go through helper functions in `src/lib/db.ts`, not inline in routes.
- API routes return proper HTTP status codes with JSON error bodies. Don't swallow errors silently.
- No ORMs (no Prisma, Drizzle). Write raw SQL with better-sqlite3; the schema is simple enough that an ORM adds complexity without value.

## Visual Design

- **All visual decisions are in `DESIGN_SYSTEM.md`.** Read it before writing any UI code.
- Use the CSS custom properties in `src/app/globals.css` (dark and light theme blocks) through the Tailwind extended theme (e.g., `bg-void`, `text-cyan`, `border-subtle`, `font-display`).
- Don't create separate CSS files. Use Tailwind utility classes inline.
- Dark mode is primary. Switch themes with the `data-theme` attribute on `<html>`, not Tailwind's `dark:` prefix.
- Glow effects on hover (box-shadow with neon colors) are the signature interaction. Apply to cards, focused inputs, and primary buttons.
- All label/button/badge/nav text is uppercase monospace (JetBrains Mono). Body text in messages and long-form content stays normal case.

## Out of scope

- Don't add a separate backend service. Everything runs in Next.js API routes.
- Don't implement multi-tenancy or workspace switching. Single workspace only.
- Don't add file upload to chat in v1. Text-only conversations.
- Don't build automated agent-to-agent communication. Use the scratchpad for manual handoff.
