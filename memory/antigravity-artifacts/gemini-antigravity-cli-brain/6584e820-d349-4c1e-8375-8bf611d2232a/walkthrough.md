# Markdown to PDF Studio & Summative Brief Check

## 1. Assignment Brief Verification (`Programming_C_Summative.pdf`)

Inspected pages 1 to 3 and 23 to 30 of [Programming_C_Summative.pdf](file:///C:/Users/HP/Downloads/Programming_C_Summative.pdf):

- **What changed:** Only the submission window dates on Page 1 were updated (`Due Nov 27 by 11:59pm`, `Available Nov 17 at 12am - Nov 28 at 11:59pm`, `New Attempt`).
- **What stayed identical:** All 6 assessment learning outcomes, submission instructions, requirements for Projects 1 to 5, and the 30-point rubric are unchanged.

---

## 2. Local Markdown to PDF Studio

Built as a standalone local web studio at [Markdown_To_PDF_Studio](file:///C:/Users/HP/Markdown_To_PDF_Studio) using Chrome/Edge headless vector printing (`--print-to-pdf`), with no paywalls, locked Custom CSS, or export branding.

![Markdown to PDF Studio Desktop Preview](C:/Users/HP/.gemini/antigravity-cli/brain/6584e820-d349-4c1e-8375-8bf611d2232a/studio_preview_desktop.png)

### Key Implemented Features & Files

- **Server & Vector PDF Engine ([server.js](file:///C:/Users/HP/Markdown_To_PDF_Studio/server.js)):** Serves the local app on `http://127.0.0.1:4173`, exposes `/vendor/marked.umd.js` (`marked@15.0.12`), `/api/health`, and `POST /api/export-pdf` backed by `chrome.exe` / `msedge.exe` `--headless=new --print-to-pdf`.
- **Clean General-Purpose Editor & Toolbar ([index.html](file:///C:/Users/HP/Markdown_To_PDF_Studio/public/index.html), [app.js](file:///C:/Users/HP/Markdown_To_PDF_Studio/public/app.js)):** Opens with a general starter report instead of auto-loading personal files. Includes prominent **Upload .md** (plus drag-and-drop with UTF-8, UTF-16 LE BOM, and UTF-16 BE BOM decoding), **Copy Markdown**, **Save .md**, **Clear** (with Undo toast), **Exact PDF Preview**, formatting shortcuts, and resizable 3-pane layout.
- **Linter & Beautifier ([linter.js](file:///C:/Users/HP/Markdown_To_PDF_Studio/public/linter.js)):** Flags heading level jumps and formatting issues, jumps to line on click, and offers **Fix** and **Beautify** while leaving fenced code blocks untouched.
- **Typefaces, Palettes & Custom CSS ([themes.js](file:///C:/Users/HP/Markdown_To_PDF_Studio/public/themes.js), [styles.css](file:///C:/Users/HP/Markdown_To_PDF_Studio/public/styles.css)):** Filterable `All / Sans / Serif / Mono` typefaces (`Outfit`, `Poppins`, `Work Sans`, `Plus Jakarta Sans`, `Montserrat`, `Lato`, `DM Sans`, `Source Serif 4`, `Merriweather`, `Lora`, `Playfair Display`, `JetBrains Mono`, `IBM Plex Mono`), 10 calibrated 3-dot color palettes, Fine-tune styles drawer, and unlocked live Custom CSS applied to both preview and exported PDF.
- **Windows Launcher ([start-studio.bat](file:///C:/Users/HP/Markdown_To_PDF_Studio/start-studio.bat)):** Double-click launcher to open the studio in a browser.

---

## 3. Issues Caught & Fixed During Verification

1. **Startup Render Blocking:** Google Fonts CSS in `<head>` delayed `<script>` initialization until external font CSS finished fetching. Switching it to non-blocking load (`media="print" onload="this.media='all'"`) renders the editor, preview, typefaces, and color palettes immediately while all 13 font families stream in.
2. **UTF-16 LE `.md` File Uploads:** Discovered that [Summative_Submission_Doc.md](file:///C:/Users/HP/Downloads/Summative_Submission_Doc.md) starts with a UTF-16 LE BOM (`ff fe`). Updated `loadFileIntoEditor` (`decodeMarkdownBuffer`) in [app.js](file:///C:/Users/HP/Markdown_To_PDF_Studio/public/app.js) to read raw bytes and decode UTF-16 LE, UTF-16 BE, and UTF-8 BOM cleanly on upload.
3. **PDF Code Block Wrapping & Page Breaks:** Added print-safe `<pre>` wrapping (`overflow: visible`, `white-space: pre-wrap`, `overflow-wrap: anywhere`) and caption pairing rules in [server.js](file:///C:/Users/HP/Markdown_To_PDF_Studio/server.js), eliminating horizontal scrollbar tracks, right-clipped terminal output, and mid-caption page splits.
4. **Responsive Narrow-Screen Header:** Fixed `@media (max-width: 1080px)` rules in [styles.css](file:///C:/Users/HP/Markdown_To_PDF_Studio/public/styles.css) so the header actions wrap cleanly with zero horizontal overflow at `390px` width.

---

## 4. Verification Summary

| Check | Command / Target | Observed Result |
| :--- | :--- | :--- |
| Linter, beautifier & CSS scoping | `node tests/test_linter.js` | `[PASS] Markdown linter, beautifier, and theme scoping tests passed.` |
| Studio hygiene check | Automated workspace scan | `HYGIENE_PASS: 0 em-dashes, 0 banned buzzwords across studio files.` |
| Server health & assets | `GET /`, `/vendor/marked.umd.js`, `/api/health` | `200 OK`, `{"ok":true,"browser":"chrome.exe","markedReady":true}` |
| Vector PDF generation | `POST /api/export-pdf` on summative doc | `200 OK`, `%PDF` header, `2,246,882` bytes |
| Headless UI audit (`1440x900` & `390x844`) | Chrome DevTools Protocol check | `Console events: []`, `Runtime exceptions: []`, all 13 fonts loaded, zero overflow |
