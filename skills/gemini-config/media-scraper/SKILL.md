---
name: media-scraper
description: Unified media and internet scraping skill powered by Agent-Reach (Panniantong/agent-reach), yt-dlp, Jina Reader, and oEmbed APIs. Use whenever the user shares links to TikTok, YouTube, Instagram, Twitter/X, Reddit, GitHub, or web pages to extract metadata, creators, transcripts, UI references, or page content without paid API keys.
---

# Media Scraper & Agent-Reach Skill (`media-scraper`)

When this skill is activated (or invoked via `/my-super-studio` or `frontend-design`), use the **Agent-Reach (`Panniantong/agent-reach`)** ecosystem and lightweight open-source CLI patterns to inspect any social media, video, or web link shared by the user.

## 1. Execution & Sandbox Rules
- **Network Requirement:** Terminal commands that fetch live URLs (`curl.exe`, `yt-dlp`, `agent-reach`) require network access. If a command fails in the offline sandbox, immediately run the minimal network fetch command with `BypassSandbox: true`.
- **Clean Workspace:** Never dump temporary downloaded videos or scraper caches into the user's project directory. Store any temporary files in `$env:TEMP` or `~/.agent-reach/`.

## 2. Platform-Specific Extraction Recipes

### TikTok (`vm.tiktok.com` / `tiktok.com`)
1. **Resolve Short Links (`vm.tiktok.com` / `vt.tiktok.com`):**
   ```powershell
   curl.exe -ILs -o NUL -w "%{url_effective}" "https://vm.tiktok.com/SHORT_CODE/"
   ```
   This reveals the full canonical URL containing `@creator_handle` and `video/VIDEO_ID`.
2. **Fetch Public oEmbed Metadata (Creator, Title, Thumbnail, Dimensions):**
   ```powershell
   curl.exe -s "https://www.tiktok.com/oembed?url=CANONICAL_TIKTOK_URL"
   ```
3. **Full Video Metadata / Frame Inspection via `yt-dlp`:**
   ```powershell
   yt-dlp --dump-json "CANONICAL_TIKTOK_URL"
   ```

### YouTube (`youtube.com` / `youtu.be`)
- **Metadata & Subtitles/Transcripts:**
  ```powershell
  yt-dlp --dump-json "URL"
  yt-dlp --skip-download --write-auto-sub --sub-lang en -o "$env:TEMP/%(id)s" "URL"
  ```

### Any Web Page / Documentation / Blog (`https://...`)
- **Clean Markdown Extraction via Jina Reader (`r.jina.ai`):**
  ```powershell
  curl.exe -Ls "https://r.jina.ai/TARGET_URL"
  ```

### Reddit / Twitter (X) / Instagram / GitHub
- **Reddit JSON Trick:** Append `.json` to any Reddit thread URL and fetch with `curl.exe -A "Mozilla/5.0" -Ls "URL.json"`.
- **GitHub:** Use `gh` CLI or `curl.exe -Ls "https://r.jina.ai/GITHUB_URL"`.
- **Agent-Reach CLI Diagnostics & Channels:**
  If the `agent-reach` venv is installed at `$env:USERPROFILE\.agent-reach-venv`:
  ```powershell
  & "$env:USERPROFILE\.agent-reach-venv\Scripts\agent-reach.exe" doctor
  ```

## 3. UI & Design Reference Workflow
When the user provides a video or post showcasing a UI/animation (e.g., `@dailyflutterui` on TikTok, Dribbble, Reels):
1. Resolve the canonical link and identify the creator handle and description.
2. Break down the visual choreography (layout structure, physics curves, custom clippers/painters, staggered transitions).
3. Translate the reference into clean, production-grade code tailored to the user's domain.
