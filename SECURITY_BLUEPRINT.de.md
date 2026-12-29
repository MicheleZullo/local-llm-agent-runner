# Security- & Architektur-Blueprint: Betrieb lokaler KI-Modelle & Coding-Agenten im Unternehmen

**Zielsetzung:** Datenschutzkonformer, audit-sicherer Betrieb von lokalen Open-Weight-Sprachmodellen (z. B. Ollama, vLLM) und terminalbasierten KI-Agenten (z. B. OpenCode) innerhalb einer Unternehmensinfrastruktur unter Einhaltung des Schweizer Datenschutzgesetzes (revDSG) und ISO/IEC 27001.

---

## 1. Datenabfluss-Prävention (Data Leakage Prevention)
- **Cloud-Sharing & Telemetrie deaktivieren:** Sämtliche externen Sharing-Funktionen (z. B. `"share": "disabled"` in `opencode.json`) sowie Telemetrie-Endpunkte müssen per zentraler Konfigurationsvorgabe deaktiviert werden, damit weder Sitzungsdaten noch Code-Ausschnitte externe Server erreichen.
- **Striktes Provider-Whitelisting:** In den Agenten-Konfigurationen dürfen ausschliesslich interne Inference-Endpunkte (z. B. `http://llm-gateway.internal`) hinterlegt sein. Cloud-API-Keys (OpenAI, Anthropic etc.) sind über Netzwerk-Policies zu blockieren.
- **Egress-Firewalling:** Server und Container, auf denen KI-Agenten laufen, erhalten keinen unkontrollierten ausgehenden Internetzugang (Default-Deny für ausgehenden Traffic, Ausnahmen nur für interne Paket-Spiegel/Repositories).

## 2. Netzwerk-Segmentierung & API-Absicherung
- **Keine offene Binding-Adresse (`0.0.0.0` verboten):** Inference-Engines wie Ollama (Port `11434`) horchen standardmässig ohne Authentifizierung. Sie dürfen ausschliesslich an `127.0.0.1` oder ein isoliertes internes Backend-VLAN gebunden werden.
- **Reverse Proxy & API-Gateway:** Der Zugriff für Mitarbeiter und Agenten erfolgt ausschliesslich über ein vorgeschaltetes API-Gateway (z. B. **LiteLLM**, **Nginx** oder **Traefik**) mit:
  - **TLS-Verschlüsselung (HTTPS)** für sämtlichen internen Traffic.
  - **Authentifizierung & Autorisierung** via SSO / LDAP / OIDC oder benutzerbezogenen API-Tokens.
  - **Rate-Limiting**, um Ressourcen-Engpässe auf der GPU-Infrastruktur durch Endlosschleifen zu verhindern.

## 3. Sandbox-Isolation für KI-Agenten (Least Privilege)
Da KI-Agenten Shell-Befehle ausführen können, werden sie niemals direkt auf dem Host-System mit vollen Benutzerrechten gestartet, sondern in ephemeren (`--rm`) Containern:
- **Minimaler Bind-Mount:** Es wird ausschliesslich das jeweilige Arbeitsverzeichnis (`-v /pfad/projekt:/workspace`) eingebunden. Persönliche Home-Verzeichnisse, SSH-Schlüssel (`~/.ssh`), Cloud-Credentials und Systemordner bleiben unsichtbar.
- **Non-Root-Ausführung:** Container laufen mit eingeschränkten Benutzerrechten (`--user UID:GID`), niemals als `root`.
- **Read-Only Root-Filesystem:** Das Basis-Dateisystem des Containers wird schreibgeschützt (`--read-only`) gemountet; Schreibrechte bestehen nur im `/workspace`.
- **Human-in-the-Loop-Freigaben:** Kritische Aktionen (z. B. `git push`, Löschen von Dateien, Produktions-Deployments) erfordern eine explizite menschliche Bestätigung oder laufen über reguläre Pull-Request-Reviews.

## 4. Governance, Audit & Compliance (ISO 27001 / revDSG)
- **Reproduzierbare Modell-Artefakte:** Modell-Versionen und Parameter (`Modelfiles`, Kontextgrössen, Quantisierung) werden als Code (Infrastructure-as-Code) im internen Git-Repository verwaltet; dynamische `:latest`-Tags sind in Produktion untersagt.
- **Geprüfte Modell-Herkunft:** Es werden nur Open-Weight-Modelle aus vertrauenswürdigen Quellen eingesetzt, deren Lizenzbedingungen (z. B. Apache 2.0, MIT) und Sicherheitsbewertungen freigegeben sind.
- **Logging & Datenschutz:** Zugriffs-Logs am API-Gateway (Wer hat wann welches Modell genutzt?) werden für Audits protokolliert, während sensible Prompt-Inhalte gemäss Datenschutzrichtlinien nicht dauerhaft im Klartext gespeichert werden.
- **Observability & Kapazitätssteuerung:** GPU-Auslastung, VRAM-Belegung und Latenz werden kontinuierlich über Prometheus/Grafana (z. B. NVIDIA DCGM-Exporter) überwacht.
