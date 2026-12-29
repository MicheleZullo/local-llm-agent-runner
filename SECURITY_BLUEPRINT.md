# Security & Architecture Blueprint: Enterprise Local LLMs & AI Agents

**Objective:** Privacy-compliant, audit-ready deployment of local open-weight LLMs (Ollama / vLLM) and terminal coding agents (OpenCode) within corporate environments under Swiss Federal Act on Data Protection (revDSG) and ISO/IEC 27001.

---

## 1. Data Leakage Prevention
- **Disable Cloud Sharing & Telemetry:** Enforce `"share": "disabled"` in `opencode.json` and disable telemetry endpoints so session logs and source code never leave internal infrastructure.
- **Strict Provider Whitelisting:** Point agent configurations exclusively to internal inference gateways (`http://llm-gateway.internal`). Block external cloud LLM APIs at the firewall level.
- **Egress Firewalling:** Apply default-deny outbound network rules for agent containers, allowing access only to internal package mirrors and Git repositories.

## 2. Network Segmentation & API Hardening
- **No Public Binding (`0.0.0.0` Prohibited):** Local inference engines (such as Ollama on port `11434`) ship without authentication and must bind strictly to `127.0.0.1` or an isolated backend VLAN.
- **Reverse Proxy & API Gateway:** Route all user and agent requests through an authenticated gateway (**LiteLLM**, **Nginx**, or **Traefik**) enforcing:
  - **TLS Encryption (HTTPS)** for internal traffic.
  - **SSO / LDAP / OIDC** or scoped per-user API tokens.
  - **Rate Limiting** to protect GPU resources against runaway agent loops.

## 3. Agent Sandbox Isolation (Least Privilege)
Because coding agents can execute shell commands, they must never run directly with full host user privileges:
- **Ephemeral Containers (`docker run --rm`):**
  - **Minimal Bind-Mount:** Mount only the single target workspace (`-v /path/to/project:/workspace`). Keep `~/.ssh`, cloud credentials, and unrelated directories invisible.
  - **Non-Root Execution:** Run containers with restricted user IDs (`--user UID:GID`), never as `root`.
  - **Read-Only Root Filesystem:** Mount the container root filesystem as `--read-only`, allowing writes strictly inside `/workspace`.
- **Human-in-the-Loop Gates:** Require human review (e.g., Pull Requests) before merging changes or executing production deployments.

## 4. Governance, Audit & Compliance (ISO 27001 / revDSG)
- **Immutable Model Artifacts:** Version `Modelfiles`, context sizes, and quantization tags in Git (Infrastructure-as-Code); prohibit mutable `:latest` tags in production.
- **Verified Open-Weight Provenance:** Approve only audited open-weight models with clear commercial/enterprise licenses (Apache 2.0, MIT).
- **Audit Logging & Privacy:** Log API gateway metadata (who queried which model and when) for compliance audits while avoiding persistent plaintext storage of sensitive prompt payloads.
- **Observability:** Monitor GPU utilization, VRAM pressure, and token latency via **Prometheus** and **Grafana** (NVIDIA DCGM Exporter).
