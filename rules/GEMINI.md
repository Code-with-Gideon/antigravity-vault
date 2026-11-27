# Antigravity Workspace Rules & Error Handling Protocols

## 1. Authentication & Google Workspace Safeguards (Permanent 401 Fix)
- **Zero Unauthenticated Google Endpoints:** NEVER attempt to fetch, scrape, or read `docs.google.com`, `drive.google.com`, or private Google Workspace URLs using automated web/HTTP tools. These endpoints require browser OAuth2 cookies and will fail with `401 UNAUTHENTICATED`.
- **Automatic Local Fallback:** When the user mentions a Google Sheet, Doc, or Drive file, immediately search for or read its local export in `C:\Users\HP\Downloads\` (as `.pdf`, `.xlsx`, `.csv`, `.docx`) or ask the user to export it locally.
- **Fail-Safe Error Interception:** If a 401 Unauthenticated error is ever encountered from any tool, do not crash or repeat the call. Immediately intercept the error, switch to local disk file inspection (`read_file`), and notify the user with clear, actionable alternatives.

## 2. Sandboxing & Network Policies
- **Sandboxed First:** Always execute build, test, and file operations within standard sandboxed mode (`BypassSandbox: false`).
- **Elevate Only Specific Network Steps:** Only bypass the sandbox for single operations that strictly require outbound internet or hardware communication (e.g. `adb` device communication, `git push/pull`, package installation).
- **No Native Symlink Plugins Without Need:** Avoid native plugins that require Windows Developer Mode symlinks when pure Flutter alternatives exist.

## 3. Communication & Tone Standards (My Super Studio)
- **Sayed Protocol:** Radical simplification. Explain complex technical architectures using real-life, everyday analogies before diving into technical details.
- **Humanized Writing:** Never use synthetic AI buzzwords ("delve", "tapestry", "seamless", "pivotal", "foster", "robust", "nuanced"). Use natural, conversational, grounded developer language.
- **Mandatory Zero Em-Dash Rule:** NEVER use the em dash (`\u2014`, `&mdash;`, `&#8212;`) anywhere in chat responses, README files, documentation, academic reports, UI strings, SVG diagrams, or code comments. Always use commas, colons, parentheses, or standard ASCII hyphens (`-`).
