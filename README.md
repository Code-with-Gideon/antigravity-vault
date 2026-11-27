# Antigravity Brain Vault

Private backup and disaster-recovery vault for your Antigravity and Claude rules, custom skills, third-party skill lockfiles, sanitized config templates, and curated Markdown memory.

## Why This Vault Exists
Backing up `C:\Users\HP\.gemini` directly fails for three real reasons:
1. **GitHub 100 MB file limit:** Third-party skills like `gstack` contain git packfiles over 100 MB, and `.gemini\bin` contains 230+ MB of re-downloadable binaries.
2. **Broken nested Git repos:** Wrapping a parent repo around nested `.git` skill folders produces empty gitlinks on a fresh clone.
3. **Credential leaks:** `oauth_creds.json`, `.env`, and MCP API keys must never leave your local machine.

Instead, this vault keeps your original work small (~6-8 MB), records third-party Git skills in `upstream-skills.lock.json` (plus any local edits in `patches/`), strips secrets from config templates, and blocks every commit through an automated secret scanner.

## Vault Layout

| Folder / File | Purpose |
| :--- | :--- |
| `rules/GEMINI.md` | Mirror of `C:\Users\HP\GEMINI.md` |
| `skills/gemini-config/` | Custom non-git skills from `~/.gemini/config/skills/` |
| `skills/agents/` | Custom non-git skills from `~/.agents/skills/` plus `.skill-lock.json` |
| `skills/claude/` | Custom skills from `~/.claude/skills/` |
| `upstream-skills.lock.json` | Exact GitHub remote URLs and pinned commit SHAs for third-party skills |
| `patches/` | Saved `.patch` diffs and untracked overlay files for locally modified upstream skills |
| `config-templates/` | Sanitized JSON templates (`mcp_config.template.json`, `gemini-config.template.json`, Claude settings) |
| `memory/` | Curated Markdown plans and artifacts (zero `.system_generated` logs or SQLite files) |
| `MEMORY_INDEX.md` | Human-curated permanent studio brain and setup checklist |
| `scripts/sync-vault.ps1` | Automated staging, secret scanning, commit, rebase, push, conflict fallback, and alerts |
| `scripts/test-secret-scan.ps1` | Fail-closed secret scanner run on staged diffs before every commit |
| `scripts/restore-vault.ps1` | One-command disaster recovery script for a brand-new Windows machine |
| `scripts/install-schedule.ps1` | Registers the twice-daily Windows Scheduled Task (1:00 PM and 10:00 PM + wake catch-up) |
| `logs/` | Gitignored local rotating logs (90-day retention) and `LAST_SYNC_STATUS.txt` |

## First-Time GitHub Connection (Keep Repo PRIVATE)

1. Create a new **PRIVATE** repository on GitHub under `Code-with-Gideon` (for example, `antigravity-vault`). Do not add a README or license on GitHub.
2. Connect the remote and run the first full sync from PowerShell:
   ```powershell
   cd C:\Users\HP\antigravity-vault
   git remote add origin https://github.com/Code-with-Gideon/antigravity-vault.git
   .\scripts\sync-vault.ps1
   ```
3. Register the twice-daily automatic schedule (1:00 PM and 10:00 PM, with catch-up when the laptop wakes):
   ```powershell
   .\scripts\install-schedule.ps1
   ```

## Daily Operations & Error Handling

- **Check last sync health anytime:**
  ```powershell
  Get-Content C:\Users\HP\antigravity-vault\logs\LAST_SYNC_STATUS.txt
  ```
- **Force an immediate manual backup:**
  ```powershell
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Users\HP\antigravity-vault\scripts\sync-vault.ps1
  ```
- **Dry-run local sync without pushing:**
  ```powershell
  .\scripts\sync-vault.ps1 -NoPush
  ```
- **What happens automatically on failures:**
  - **Secret detected:** Commit is aborted, all staged files are unstaged, the offending file and rule are logged (never the secret value), and a Windows notification alerts you.
  - **No internet:** Snapshot commits locally and automatically pushes on the next online run.
  - **Multi-device merge conflict:** Rebase aborts cleanly, your local state is pushed to a fallback branch `backup/<COMPUTERNAME>-<TIMESTAMP>`, and a Windows notification alerts you so zero work is lost.
  - **Laptop asleep at scheduled time:** Windows Task Scheduler runs the missed job automatically on wake (`StartWhenAvailable`).

## Disaster Recovery on a New Machine

1. Install Git for Windows and clone your private vault:
   ```powershell
   git clone https://github.com/Code-with-Gideon/antigravity-vault.git C:\Users\HP\antigravity-vault
   ```
2. Preview the restore first (optional dry run):
   ```powershell
   cd C:\Users\HP\antigravity-vault
   .\scripts\restore-vault.ps1 -DryRun
   ```
3. Execute full restore:
   ```powershell
   .\scripts\restore-vault.ps1
   ```
4. Sign in to Antigravity/Google OAuth and fill in any `${REDACTED_...}` API keys listed in `config-templates/mcp_config.template.json`.
