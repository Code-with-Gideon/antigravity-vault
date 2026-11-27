# Plan: Personal Claude Chat GUI

## Context

User wants a desktop GUI for chatting with Claude instead of using the Claude
Code CLI in a terminal — a small, single-user app with better UX than typing
prompts at a shell.

Scope confirmed with the user:
- Stack: Python + tkinter (single file, no extra GUI install)
- Backend: Anthropic SDK calling the API directly (not the `claude` CLI)
- Auth: `ANTHROPIC_API_KEY` env var
- Features: streaming responses, model picker, system prompt, save/load chats,
  dark theme, Ctrl+Enter to send

The script `C:\Users\HP\claude_gui.py` was already written to disk before plan
mode activated. The remaining work is **getting it to run**, because the
verification step revealed Python is not installed (the `python` command
triggers the Microsoft Store stub).

## Critical files

- `C:\Users\HP\claude_gui.py` — the GUI app (already written, ~230 lines)

## What the script contains

- `ClaudeGUI` class wrapping a `tk.Tk` root window
- Top bar: model dropdown (`claude-opus-4-7`, `claude-sonnet-4-6`,
  `claude-haiku-4-5-20251001`), New / Save / Load buttons
- System-prompt entry row
- Scrollable chat display (`tk.Text`, disabled-for-editing, tagged styling for
  `user_label` / `assist_label` / `body` / `error`)
- Multi-line input box, Send button, `<Control-Return>` binding
- Streaming via `client.messages.stream(...)`, run on a worker thread, results
  piped back through `queue.Queue` and drained by `root.after(30, ...)` so the
  UI thread never blocks
- Save/load conversation as JSON (`model`, `system`, `messages`)
- Dark Catppuccin-ish palette

## Prerequisites that need to be resolved before it runs

1. **Install Python 3.10+.** The `python` command currently launches the
   Microsoft Store stub. Recommended: install from
   <https://www.python.org/downloads/windows/> and tick "Add Python to PATH",
   OR run `winget install Python.Python.3.12` in an elevated PowerShell.
2. **Install the SDK:** `pip install anthropic`
3. **Set the API key** in the shell session that will launch the GUI:
   - bash:        `export ANTHROPIC_API_KEY=sk-ant-...`
   - PowerShell:  `$env:ANTHROPIC_API_KEY = "sk-ant-..."`
   - Persist on Windows: `setx ANTHROPIC_API_KEY "sk-ant-..."` (new shells only)

## How to run

```
python C:\Users\HP\claude_gui.py
```

Or double-click the file once `.py` is associated with Python.

## Verification

End-to-end smoke test once Python + SDK + key are in place:
1. Launch the script — a 900x720 dark window titled "Claude Chat" should open
   with model picker defaulting to `claude-opus-4-7`, status bar reading "Ready".
2. Type "hello" in the bottom box, press Ctrl+Enter. Expect token-by-token
   streaming under a green "Claude" label, status bar showing
   "Streaming from claude-opus-4-7…", then returning to "Ready".
3. Send a follow-up referencing the prior message to confirm history is
   threaded through (`self.messages` accumulates both roles).
4. Switch the model dropdown to `claude-sonnet-4-6`, send another message —
   the next API call should use the new model.
5. Click **Save** → write a JSON file. Click **New** → confirm the chat
   clears. Click **Load** → pick the saved file → confirm both roles render
   with correct labels and the model/system fields restore.
6. Unset the API key and relaunch — expect the "API key missing" messagebox
   on startup rather than a silent crash.

## Out of scope (deferred)

- Markdown / code-block rendering (tkinter's `Text` widget would need a
  custom renderer; switch to an HTML+JS local app if this matters)
- File attachments / vision input
- Tool use / agentic loop
- Token / cost counter
