# Local LLM Autonomous Agent Runner

A fault-tolerant Fish shell orchestration loop for running local coding agents (**OpenCode** + **Ollama**) against compiler-verified C++ decompilation and open-source repositories on Linux.

## Key Engineering Highlights
- **100% Local GPU Execution:** Tuned for 24 GB VRAM GPUs (`num_ctx: 16384`) using OpenAI-compatible local Ollama endpoints.
- **Context-Window & State Hygiene:** Outer shell loop restarts each task with a clean context window and performs a hard Git reset (`git reset --hard` + `git clean -fd`) between runs to prevent state drift or case-sensitivity file collisions on Linux.
- **Idle-Aware Polling:** Pre-checks task queues before invoking the LLM to keep GPU power draw at zero when no tasks are available.
- **Strict Guardrails (`AGENTS.md`):** Prevents agents from modifying verification scripts or breaking C++ symbol decorations.

## Files
- `decomp_runner.fish` – Autonomous task-polling, reset, execution, and PR submission loop.
- `opencode.json.example` – Local Ollama provider configuration for OpenCode.
- `AGENTS.md` – Reusable prompt guardrails for local coding models.
