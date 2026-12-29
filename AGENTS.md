# Agent Safety & Workflow Rules

- Edit ONLY files inside the target source directory (never modify test runners, verifiers, or CI scripts).
- Never create duplicate files with different letter casing (respect Linux case-sensitive filesystems).
- Keep changes minimal, preserve existing class/namespace signatures, and verify builds after every edit.
- Stop and allow the outer loop to reset cleanly if no progress is made within 5–6 attempts.
