# Implementation Plan: Personal Brain HUD (Stealth Copilot)

Building an open-source, stealth desktop HUD inspired by Cue/Cluely, engineered specifically for Windows, but powered by your local Antigravity brain and curated personal memory bank.

## Goal Description
Standard tools like Cue, Cluely, and interview copilots rely on a stateless prompt loop: they grab screen pixels and microphone audio, send them to a frontier LLM, and output textbook answers. When asked about real work experience, architecture trade-offs, or past project decisions, they hallucinate generic answers that sound robotic.

Our objective is to engineer a lightweight, screen-share-invisible Windows desktop HUD ("Brain HUD") that pairs live meeting audio and screen context with a two-tier memory engine:
1. **Dynamic Antigravity Brain Reader**: Reads recent project transcripts, task states, architecture decisions, and scratchpads directly from your active Antigravity workspace and brain directory (`.gemini/antigravity-cli/brain/`).
2. **Curated Memory Bank**: Curated markdown playbooks (your actual resume stories, production battle scars, metrics, coding preferences, and technical elevator pitches).
3. **Ultra-Low Latency Injection**: A local semantic vector cache and question classifier that injects only the top-2 most relevant memory anchors into the prompt within 1.5 seconds, giving punchy, authentic speaking notes rather than readable essays.

```
+-------------------------------------------------------------------------------+
|                             WINDOWS DESKTOP                                  |
|                                                                               |
|   +-----------------------+              +--------------------------------+   |
|   |  Zoom / Teams / Meet  |              |    Floating Brain HUD (Stealth)|   |
|   |  (Meeting Audio / Mic)|              |    SetWindowDisplayAffinity    |   |
|   +-----------+-----------+              |    (Excluded from screen share)|   |
|               |                          +---------------+----------------+   |
|               v (WASAPI Loopback)                        ^                    |
|   +-----------+-----------+                              | (Fast Tokens)      |
|   |  Dual Audio Capture   |                              |                    |
|   |  (Mic + Speaker Out)  |                              |                    |
|   +-----------+-----------+                              |                    |
+---------------|------------------------------------------|--------------------+
                |                                          |
                v                                          |
   +-------------------------------------------------------+--------------------+
   |                     LOCAL PYTHON / TAURI ENGINE                            |
   |                                                                            |
   |  [1. Fast STT]                                                             |
   |  Groq Whisper API / Local whisper.cpp (250ms)                              |
   |                                                                            |
   |  [2. Question Detection & Intent Filter]                                   |
   |  Bypasses small talk; triggers only on relevant queries                    |
   |                                                                            |
   |  [3. Hybrid Memory Retrieval (<25ms)]                                      |
   |  +-----------------------------------+----------------------------------+  |
   |  | Antigravity Brain Reader          | Curated Memory Bank              |  |
   |  | - Recent session transcripts      | - Battle-tested project stories  |  |
   |  | - Architecture docs & tasks       | - Framework & design decisions   |  |
   |  +-----------------------------------+----------------------------------+  |
   |                                                                            |
   |  [4. Compact Context Prompt Assembly (~800 tokens max)]                   |
   |                                                                            |
   |  [5. Streaming Inference Engine]                                           |
   |  Gemini 2.5 Flash / Groq Llama 3.3 (TTFT < 350ms)                          |
   +----------------------------------------------------------------------------+
```

---

## User Review Required

> [!IMPORTANT]
> **Windows Stealth Limitations vs Proctoring Platforms**:
> On Windows, calling `SetWindowDisplayAffinity(hwnd, WDA_EXCLUDEFROMCAPTURE)` successfully hides the window from normal screen sharing (Zoom, Microsoft Teams, Google Meet, Discord, and OBS window capture). However, high-stakes proctoring platforms (e.g. HackerRank proctor, Proctorio, ProctorU) use full Desktop Duplication APIs or kernel level hooks that can detect or display all desktop surfaces. This system is designed for live meetings, client interviews, and pair-programming, not proctored exams.

> [!WARNING]
> **Stack Decision (Python GUI vs Tauri v2 vs Electron)**:
> - **Cue's Stack**: Electron + Node.js. Electron is cross-platform, but on Windows it eats 200MB+ of RAM and requires native node-gyp modules for WASAPI audio loopback.
> - **Recommended Alternative (Python + PyQt6 / PySide6)**: Fastest path to a working prototype. Direct access to `sounddevice` (WASAPI loopback), local SQLite vector search, and `win32gui` display affinity flags in less than 500 lines of clean code.
> - **Production Alternative (Tauri v2 + Rust)**: Tiny binary, less than 25MB RAM, native Windows Webview2, but higher build complexity.

---

## Open Questions

> [!CAUTION]
> 1. **Primary Use Case**: Are you targeting live technical interviews, client consulting calls, daily standups, or pair programming debugging? The response UI layout depends heavily on this (bullet cue cards vs syntax snippets).
> 2. **AI Provider & Latency Budget**: Do you prefer cloud speed (Groq Whisper + Gemini 2.5 Flash / Groq Llama 3.3 for sub-1 second responses) or 100% offline local models (whisper.cpp + Ollama, which requires a capable GPU and has 2-4 second latency)?
> 3. **Memory Selection Strategy**: Should the HUD auto-sync with the latest Antigravity brain transcripts in real time, or do you want a curated folder of markdown memory files (e.g. `memory/projects.md`, `memory/resume.md`) that you toggle on and off?

---

## Proposed Architecture & Components

### Component 1: The Stealth Window Overlay (`app/overlay.py`)
- Frameless, semi-transparent, always-on-top window with custom CSS styling.
- Native Windows integration via `ctypes` calling `user32.SetWindowDisplayAffinity`:
  ```python
  import ctypes
  WDA_EXCLUDEFROMCAPTURE = 0x00000011
  hwnd = int(window.winId())
  ctypes.windll.user32.SetWindowDisplayAffinity(hwnd, WDA_EXCLUDEFROMCAPTURE)
  ```
- Global hotkey listener (e.g. `Ctrl+Alt+H` to toggle visibility, `Ctrl+Alt+Space` to trigger manual screen snap).
- Draggable header, adjustable opacity slider, and click-through toggle mode.

### Component 2: Dual Audio Pipeline on Windows (`app/audio_capture.py`)
- Standard microphone capture (your voice).
- Windows WASAPI loopback capture (the interviewer's voice from your speakers / headphones) using Python `sounddevice` or `PyAudioWPatch`.
- Voice Activity Detection (VAD) via `webrtcvad` or `silero-vad` to avoid streaming silence or speaker echo into the transcription pipe.
- Audio transcription via Groq Whisper API (150ms latency) or local `faster-whisper`.

### Component 3: Antigravity Brain Reader & Curated Memory Engine (`app/brain_engine.py`)
- **Brain Ingestion**:
  - Scans `C:\Users\HP\.gemini\antigravity-cli\brain\` for session transcripts and artifacts.
  - Extracts key decisions, active tasks, and context summaries.
- **Memory Store**:
  - Local SQLite database using `sqlite-vec` or FAISS / ChromaDB for embedding storage.
  - Generates embeddings for user memory markdown playbooks using local small models (`all-MiniLM-L6-v2`) or Google Gemini text-embedding-004.
- **Context Blender**:
  - When a question is detected from the meeting audio, it retrieves the top-2 memory anchors (max 300 tokens).
  - Merges with the last 20 seconds of meeting dialogue.
  - Prompt strictly forces short, bulleted speaking cues: "Do not write paragraphs. Give me 3 punchy bullet points and specific metrics I can say out loud immediately."

### Component 4: Screen Context Trigger (`app/vision_capture.py`)
- Screen grab using `mss` or Windows Desktop Duplication.
- On-demand optical recognition or multimodal input to Gemini Flash when a coding challenge or slide deck is on screen.

---

## Technical Feasibility & Napkin Math (The Arjay Protocol)

| Pipeline Stage | Mechanism | Token / Resource Cost | Latency (P90) |
| :--- | :--- | :--- | :--- |
| Audio Capture & VAD | WASAPI Loopback + Silero VAD | Negligible CPU (<2%) | 50ms buffer |
| Speech-to-Text | Groq Whisper / Deepgram | ~$0.0001 per minute | 200 - 350ms |
| Memory Retrieval | SQLite vector search | 0MB cloud, 15MB RAM | 12 - 25ms |
| Prompt Construction | Transcripts (200t) + Memory (300t) + System (200t) | ~700 tokens total | 5ms |
| Inference Generation | Gemini 2.5 Flash / Llama-3.3-70B | Fast streaming | 300 - 500ms TTFT |
| **Total Turnaround** | **From speech end to first bullet point on screen** | **Ultra cheap** | **~1.1s - 1.5s** |

---

## Verification Plan

### Automated Tests
- Audio capture unit test: verify both default microphone and WASAPI loopback stream simultaneously without crashing.
- Memory retrieval test: query the brain index with sample interview questions (e.g. "Tell me about a time you optimized a slow database") and verify top matches return the correct project cards.
- Display affinity test: verify `SetWindowDisplayAffinity` returns status code 1 (success) on Windows 10/11.

### Manual Verification
1. Launch the HUD overlay, open OBS Studio or a test Zoom call, and start a screen share of the entire desktop.
2. Confirm the HUD is visible on your physical monitor but completely transparent/blacked out on the screen share stream.
3. Play a YouTube technical interview question through the speakers; verify the HUD transcribes the audio, pulls relevant notes from your personal memory bank, and displays bulleted cues.
