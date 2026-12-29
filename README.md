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

## Quick Setup

1. **Create a 16k VRAM-tuned Ollama model** (fits completely inside 24 GB VRAM):
   ```bash
   ollama pull qwen3:30b-a3b
   printf "FROM qwen3:30b-a3b\nPARAMETER num_ctx 16384\n" > Modelfile
   ollama create qwen3-30b-16k -f Modelfile
   ```

2. **Configure OpenCode** to use your local Ollama endpoint:
   ```bash
   mkdir -p ~/.config/opencode
   cp opencode.json.example ~/.config/opencode/opencode.json
   ```

3. **Place `AGENTS.md` and `decomp_runner.fish`** in your target repository directory and make the script executable:
   ```bash
   chmod +x decomp_runner.fish
   ./decomp_runner.fish
   ```

## Enterprise Security & Compliance
- **English:** See [SECURITY_BLUEPRINT.md](./SECURITY_BLUEPRINT.md) for guidelines on **Data Leakage Prevention**, **Docker Sandbox Isolation**, and **ISO 27001 / revDSG** alignment.
- **Deutsch:** Siehe [SECURITY_BLUEPRINT.de.md](./SECURITY_BLUEPRINT.de.md) für Richtlinien zu **Datenschutz (revDSG)**, **Docker-Sandbox-Isolation** und **ISO 27001**.
