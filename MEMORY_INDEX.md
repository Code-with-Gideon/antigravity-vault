# Antigravity Studio Memory Index

This file is your permanent, portable studio brain. Keep high-value decisions, active projects, preferences, and setup notes here so any new machine or agent session picks up immediately without digging through old chat logs.

## Owner & Workspace Profile
- **GitHub Handle:** `Code-with-Gideon`
- **Primary OS:** Windows (PowerShell 5.1, Git 2.53+)
- **Core Workspace Root:** `C:\Users\HP`
- **Primary Rules File:** `rules/GEMINI.md` (mirrored from `C:\Users\HP\GEMINI.md`)

## Core Studio Standards (Quick Summary)
- **My Super Studio Protocol:** Combines evidence-based product design (`senior-designer`), pragmatic backend napkin math (Arjay Protocol), simple everyday explanations before technical depth (Sayed Protocol), direct unfiltered feedback (Brutal Advisor Protocol), and executive `.docx`/`.pdf` output (`markdown-doc-studio`).
- **Writing Constraints:** Strictly zero em dashes anywhere in prose, docs, UI strings, or code comments. Grounded human engineering tone without synthetic AI filler words.
- **Google Auth Guardrail:** Never fetch private Google Drive, Docs, or Sheets URLs via automated HTTP tools; always read local exports from `Downloads`.

## Active Skill Inventory Strategy
- **Custom / Local Skills (stored directly in `skills/`):**
  - Antigravity global skills: `my-super-studio`, `ship-it`, `academic`, `media-scraper`, `markdown-doc-studio`, `senior-fullstack-designer`, `research-en`, `research-zh`, `research-codex-en`, `research-codex-zh`.
  - Agent workspace skills: `banner-design`, `brand`, `design`, `design-system`, `frontend-design`, `gsap-*`, `markdown-doc-studio`, `slides`, `ui-styling`.
- **Third-Party Upstream Git Skills (tracked via `upstream-skills.lock.json` + local overlays in `patches/`):**
  - `gstack`, `markitdown`, `claudedesignskills`, `Deep-Research-skills`, `ponytail`, `humanizer-skill`, `awesome-agent-skills`, `senior-designer-skill`, `ui-ux-pro-max`, and Claude `humanizer` (`blader/humanizer`).

## Local Secrets Checklist (Re-Enter Manually on a New Device)
Secrets are intentionally never backed up to GitHub. When setting up a fresh laptop, re-authenticate or re-enter these locally:
1. Google OAuth login (`antigravity` / Gemini CLI sign-in creates `~/.gemini/oauth_creds.json` automatically).
2. GitHub Git Credential Manager sign-in (`git push` / `git pull` prompts once on Windows).
3. MCP server API keys listed as `${REDACTED_...}` placeholders in `config-templates/mcp_config.template.json`.
4. Any project-specific `.env` files inside individual repositories.

## Decisions & Project Log
- **2026-11-27:** Created `antigravity-vault` as a private, allowlist-based backup vault with fail-closed secret scanning, upstream skill lockfile + local patch capture, Windows Task Scheduler automation (1:00 PM and 10:00 PM daily with wake catch-up), and 1-command disaster recovery (`scripts/restore-vault.ps1`).
