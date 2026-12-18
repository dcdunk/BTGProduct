---
name: add-llm-provider
description: Steps for adding a new LLM provider (alongside Anthropic, OpenAI, Google) to Mission Control. Use when asked to support a new model provider.
---

### Adding a new LLM provider
1. Create `src/lib/llm/{provider}.ts` implementing `LLMProvider` interface
2. Add provider name to the `provider` CHECK constraint in the `agents` table
3. Register in `src/lib/llm/index.ts` factory function
4. Add model options to the agent creation form dropdown
