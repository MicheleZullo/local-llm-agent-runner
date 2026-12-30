# Sovereign AI Dev Platform

A privacy-first, locally hosted AI coding and automation platform built on **Ollama** and **OpenCode** for Linux, featuring hardened Docker container isolation and compliance blueprints aligned with **ISO 27001** and the Swiss **revDSG**.

## Architecture & Key Highlights

- **100% Sovereign Local Execution:** Runs open-weight models (tuned for 24 GB VRAM GPUs) strictly over local loopback (`127.0.0.1`), preventing any outbound data leakage.
- **Hardened Container Sandbox (`Dockerfile` / `docker-compose.yml`):** Isolates coding agents in a non-root, read-only container mounted exclusively to a single target project directory.
- **One-Command Sandbox Launcher (opencode-box.fish):** Convenient Fish shell helper that launches the isolated container directly inside any active project directory.
- **Governance & Guardrails (`AGENTS.md` / `SECURITY_BLUEPRINT`):** Enforces strict agent boundaries and audit-ready security documentation in English and German.

## Repository Structure

- `Dockerfile` & `docker-compose.yml` – Hardened, read-only sandbox environment for running OpenCode safely against a single workspace.
- `opencode-box.fish` – Fish shell helper to launch the sandbox from any workspace.
- `opencode.json.example` – Hardened local Ollama provider configuration with cloud sharing explicitly disabled (`"share": "disabled"`).
- `AGENTS.md` – General safety rules and guardrails for coding agents.
- `SECURITY_BLUEPRINT.md` & `SECURITY_BLUEPRINT.de.md` – Enterprise governance guidelines covering data protection, network isolation, and compliance.

## Quick Start (Isolated Sandbox)

1. **Prepare a local VRAM-tuned model in Ollama:**
   ```fish
   ollama pull qwen3:30b-a3b
   printf "FROM qwen3:30b-a3b\nPARAMETER num_ctx 16384\n" > Modelfile
   ollama create qwen3-30b-16k -f Modelfile
   ```
2. **Install the hardened OpenCode config:**
   ```fish
   mkdir -p ~/.config/opencode
   cp opencode.json.example ~/.config/opencode/opencode.json
   ```
3. **Launch OpenCode inside the isolated Docker sandbox for any project:**
   ```fish
   PROJECT_DIR=/path/to/your/project UID=(id -u) GID=(id -g) docker compose run --rm opencode-sandbox
   ```
   
   Alternatively, install the Fish shell helper (cp opencode-box.fish ~/.config/fish/functions/) and simply run opencode-box inside any project directory.
