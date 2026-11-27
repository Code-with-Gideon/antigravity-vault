/**
 * Markdown Document Studio (md-doc-studio)
 * Enterprise-grade Markdown to Word (.docx) and PDF/HTML publisher.
 * Inspired by markdowntoword.io and markdowntopdf.com - zero subscriptions, zero paywalls.
 */

const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

// --- THEMES & COLOR PALETTES ---
const THEMES = {
  executive: {
    name: 'Executive Modern',
    primary: '#1E3A8A',    // Royal Corporate Navy
    primaryDark: '#0F172A',// Slate 900
    accent: '#2563EB',     // Blue 600
    text: '#1E293B',       // Slate 800
    textMuted: '#64748B',  // Slate 500
    border: '#E2E8F0',     // Slate 200
    borderDark: '#CBD5E1', // Slate 300
    bgHeader: '#0F172A',   // Navy Dark for Table Header
    bgHeaderTxt: '#FFFFFF',
    bgZebra: '#F8FAFC',    // Subtle alternate row
    bgCode: '#F1F5F9',     // Slate 100
    fontBody: '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif',
    fontHead: '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif',
    fontCode: '"Cascadia Code", "Fira Code", Consolas, Monaco, monospace',
    wordFont: 'Calibri',
    wordHeadColor: '1E3A8A',
    wordTextColor: '0F172A'
  },
  technical: {
    name: 'Technical Grid',
    primary: '#0284C7',    // Sky 600
    primaryDark: '#0F172A',// Slate 900
    accent: '#38BDF8',     // Cyan 400
    text: '#0F172A',
    textMuted: '#475569',
    border: '#CBD5E1',
    borderDark: '#94A3B8',
    bgHeader: '#1E293B',
    bgHeaderTxt: '#38BDF8',
    bgZebra: '#F8FAFC',
    bgCode: '#0F172A',
    bgCodeTxt: '#F8FAFC',
    fontBody: '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif',
    fontHead: '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif',
    fontCode: '"JetBrains Mono", "Cascadia Code", Consolas, monospace',
    wordFont: 'Consolas',
    wordHeadColor: '0284C7',
    wordTextColor: '0F172A'
  },
  scholar: {
    name: 'Scholar Editorial',
    primary: '#881337',    // Burgundy / Oxblood
    primaryDark: '#1C1917',// Warm Black
    accent: '#BE123C',
    text: '#292524',
    textMuted: '#78716C',
    border: '#E7E5E4',
    borderDark: '#D6D3D1',
    bgHeader: '#292524',
    bgHeaderTxt: '#FAFAF9',
    bgZebra: '#FAF8F5',
    bgCode: '#F5F5F4',
    fontBody: 'Charter, "Bitstream Charter", "Sitka Text", Cambria, Georgia, serif',
    fontHead: 'Charter, "Sitka Heading", Georgia, serif',
    fontCode: 'Consolas, "Courier New", monospace',
    wordFont: 'Georgia',
    wordHeadColor: '881337',
    wordTextColor: '1C1917'
  },
  minimal: {
    name: 'Swiss Minimalist',
    primary: '#000000',
    primaryDark: '#000000',
    accent: '#404040',
    text: '#171717',
    textMuted: '#737373',
    border: '#E5E5E5',
    borderDark: '#D4D4D4',
    bgHeader: '#000000',
    bgHeaderTxt: '#FFFFFF',
    bgZebra: '#FAFAFA',
    bgCode: '#F5F5F5',
    fontBody: '-apple-system, BlinkMacSystemFont, "Helvetica Neue", Arial, sans-serif',
    fontHead: '-apple-system, BlinkMacSystemFont, "Helvetica Neue", Arial, sans-serif',
    fontCode: 'Consolas, monospace',
    wordFont: 'Arial',
    wordHeadColor: '000000',
    wordTextColor: '171717'
  }
};

const CALLOUT_TYPES = {
  NOTE: { border: '#2563EB', bg: '#EFF6FF', text: '#1E40AF', wordColor: '2563EB', wordBg: 'EFF6FF', title: 'NOTE' },
  TIP: { border: '#10B981', bg: '#ECFDF5', text: '#065F46', wordColor: '10B981', wordBg: 'ECFDF5', title: 'TIP' },
  IMPORTANT: { border: '#8B5CF6', bg: '#F5F3FF', text: '#5B21B6', wordColor: '8B5CF6', wordBg: 'F5F3FF', title: 'IMPORTANT' },
  WARNING: { border: '#F59E0B', bg: '#FFFBEB', text: '#92400E', wordColor: 'F59E0B', wordBg: 'FFFBEB', title: 'WARNING' },
  CAUTION: { border: '#EF4444', bg: '#FEF2F2', text: '#991B1B', wordColor: 'EF4444', wordBg: 'FEF2F2', title: 'CAUTION' }
};

// --- MARKDOWN PARSER ---
function parseMarkdown(content) {
  const lines = content.replace(/\r\n/g, '\n').split('\n');
  let meta = {
    title: 'Executive Report',
    subtitle: '',
    author: '',
    date: new Date().toLocaleDateString('en-US', { year: 'numeric', month: 'long', day: 'numeric' }),
    version: '1.0',
    theme: 'executive',
    cover: false,
    headerLeft: '',
    footerLeft: 'Confidential & Proprietary'
  };

  let startIndex = 0;
  if (lines[0] && lines[0].trim() === '---') {
    let endIndex = -1;
    for (let i = 1; i < lines.length; i++) {
      if (lines[i].trim() === '---') {
        endIndex = i;
        break;
      }
    }
    if (endIndex !== -1) {
      for (let i = 1; i < endIndex; i++) {
        const line = lines[i];
        const colonIdx = line.indexOf(':');
        if (colonIdx !== -1) {
          const key = line.slice(0, colonIdx).trim().toLowerCase();
          const val = line.slice(colonIdx + 1).trim().replace(/^['"]|['"]$/g, '');
          if (key === 'cover') meta.cover = (val === 'true' || val === 'yes');
          else meta[key] = val;
        }
      }
      startIndex = endIndex + 1;
    }
  }

  const tokens = [];
  let inCodeBlock = false;
  let codeLang = '';
  let codeBuffer = [];

  let inTable = false;
  let tableHeader = [];
  let tableAligns = [];
  let tableRows = [];

  let inList = false;
  let listItems = [];
  let listType = 'ul';

  let inCallout = false;
  let calloutType = 'NOTE';
  let calloutBuffer = [];

  function flushTable() {
    if (inTable) {
      tokens.push({
        type: 'table',
        headers: tableHeader,
        aligns: tableAligns,
        rows: tableRows
      });
      inTable = false;
      tableHeader = [];
      tableAligns = [];
      tableRows = [];
    }
  }

  function flushList() {
    if (inList) {
      tokens.push({
        type: 'list',
        listType: listType,
        items: listItems
      });
      inList = false;
      listItems = [];
    }
  }

  function flushCallout() {
    if (inCallout) {
      tokens.push({
        type: 'callout',
        calloutType: calloutType,
        content: calloutBuffer.join('\n')
      });
      inCallout = false;
      calloutBuffer = [];
    }
  }

  for (let i = startIndex; i < lines.length; i++) {
    const rawLine = lines[i];
    const trimmed = rawLine.trim();

    // Code block toggle
    if (trimmed.startsWith('```')) {
      if (inCodeBlock) {
        tokens.push({
          type: 'code',
          lang: codeLang,
          code: codeBuffer.join('\n')
        });
        inCodeBlock = false;
        codeBuffer = [];
        codeLang = '';
      } else {
        flushTable();
        flushList();
        flushCallout();
        inCodeBlock = true;
        codeLang = trimmed.slice(3).trim();
      }
      continue;
    }

    if (inCodeBlock) {
      codeBuffer.push(rawLine);
      continue;
    }

    // Callout Admonition: > [!NOTE] or > [!TIP] etc.
    const calloutMatch = trimmed.match(/^>\s*\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]/i);
    if (calloutMatch) {
      flushTable();
      flushList();
      flushCallout();
      inCallout = true;
      calloutType = calloutMatch[1].toUpperCase();
      continue;
    }

    if (inCallout) {
      if (trimmed.startsWith('>')) {
        calloutBuffer.push(trimmed.replace(/^>\s?/, ''));
        continue;
      } else if (trimmed === '') {
        calloutBuffer.push('');
        continue;
      } else {
        flushCallout();
      }
    }

    // Standard Blockquote (if not callout)
    if (trimmed.startsWith('>')) {
      flushTable();
      flushList();
      tokens.push({
        type: 'blockquote',
        text: trimmed.replace(/^>\s?/, '')
      });
      continue;
    }

    // Horizontal Rule
    if (/^(\*\*\*|---|___)$/.test(trimmed)) {
      flushTable();
      flushList();
      tokens.push({ type: 'hr' });
      continue;
    }

    // Headings
    const headingMatch = trimmed.match(/^(#{1,6})\s+(.+)$/);
    if (headingMatch) {
      flushTable();
      flushList();
      const level = headingMatch[1].length;
      const text = headingMatch[2].trim();
      tokens.push({ type: 'heading', level, text });
      if (level === 1 && meta.title === 'Executive Report') {
        meta.title = text;
      }
      continue;
    }

    // Table Row: starts and ends with |
    if (trimmed.startsWith('|') && trimmed.endsWith('|')) {
      flushList();
      const cells = trimmed.slice(1, -1).split('|').map(c => c.trim());
      // Check if delimiter row
      const isDelimiter = cells.every(c => /^:?-+:?$/.test(c));
      if (isDelimiter && !inTable && tableHeader.length > 0) {
        inTable = true;
        tableAligns = cells.map(c => {
          if (c.startsWith(':') && c.endsWith(':')) return 'center';
          if (c.endsWith(':')) return 'right';
          return 'left';
        });
        continue;
      } else if (!inTable && tableHeader.length === 0) {
        tableHeader = cells;
        continue;
      } else if (inTable) {
        tableRows.push(cells);
        continue;
      }
    } else {
      flushTable();
    }

    // Lists (Task lists & normal lists)
    const ulMatch = trimmed.match(/^[-*+]\s+(.+)$/);
    const olMatch = trimmed.match(/^(\d+)\.\s+(.+)$/);
    if (ulMatch) {
      flushTable();
      if (!inList || listType !== 'ul') {
        flushList();
        inList = true;
        listType = 'ul';
      }
      listItems.push(ulMatch[1]);
      continue;
    } else if (olMatch) {
      flushTable();
      if (!inList || listType !== 'ol') {
        flushList();
        inList = true;
        listType = 'ol';
      }
      listItems.push(olMatch[2]);
      continue;
    } else {
      flushList();
    }

    // Paragraph
    if (trimmed.length > 0) {
      tokens.push({ type: 'paragraph', text: trimmed });
    }
  }

  flushTable();
  flushList();
  flushCallout();

  if (!meta.headerLeft) meta.headerLeft = meta.title;

  return { meta, tokens };
}

// --- ESCAPING & FORMATTING HELPERS ---
function inlineToHtml(str) {
  if (!str) return '';

  const trimmed = str.trim();

  // Check if string is an HTML image anchor: <a href="..."><img src="..." alt="..." ...></a>
  const htmlAnchorMatch = trimmed.match(/^<a\s+href="([^"]+)"[^>]*>\s*<img\s+src="([^"]+)"\s+alt="([^"]*)"[^>]*>\s*<\/a>$/i);
  if (htmlAnchorMatch) {
    const linkUrl = htmlAnchorMatch[1];
    const imgUrl = htmlAnchorMatch[2];
    const caption = htmlAnchorMatch[3] || '';
    return `<figure class="doc-image"><a href="${linkUrl}" target="_blank"><img src="${imgUrl}" alt="${caption}" border="0"/></a>${caption ? `<figcaption>${caption}</figcaption>` : ''}</figure>`;
  }

  // Check if string is a linked markdown image: [![caption](imgUrl)](linkUrl)
  const linkedMdMatch = trimmed.match(/^\[!\[([^\]]*)\]\(([^)]+)\)\]\(([^)]+)\)$/);
  if (linkedMdMatch) {
    const caption = linkedMdMatch[1];
    const imgUrl = linkedMdMatch[2];
    const linkUrl = linkedMdMatch[3];
    return `<figure class="doc-image"><a href="${linkUrl}" target="_blank"><img src="${imgUrl}" alt="${caption}"/></a>${caption ? `<figcaption>${caption}</figcaption>` : ''}</figure>`;
  }

  // Check if string is a standalone markdown image: ![caption](imgUrl)
  const standaloneMdMatch = trimmed.match(/^!\[([^\]]*)\]\(([^)]+)\)$/);
  if (standaloneMdMatch) {
    const caption = standaloneMdMatch[1];
    const imgUrl = standaloneMdMatch[2];
    return `<figure class="doc-image"><img src="${imgUrl}" alt="${caption}"/><figcaption>${caption}</figcaption></figure>`;
  }

  return str
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/^\[x\]\s*/i, '<span class="task-box checked">☑</span> ')
    .replace(/^\[\s\]\s*/i, '<span class="task-box">☐</span> ')
    .replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>')
    .replace(/\*(.+?)\*/g, '<em>$1</em>')
    .replace(/`([^`]+)`/g, '<code>$1</code>')
    .replace(/!\[([^\]]*)\]\(([^)]+)\)/g, '<figure class="doc-image"><img src="$2" alt="$1"/><figcaption>$1</figcaption></figure>')
    .replace(/\[([^\]]+)\]\(([^)]+)\)/g, '<a href="$2" target="_blank">$1</a>');
}

function escapeXml(str) {
  if (!str) return '';
  return str
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&apos;');
}

function escapeCssString(str) {
  if (!str) return '';
  return str.replace(/\\/g, '\\\\').replace(/"/g, '\\"');
}

// --- HTML / PDF RENDERER (MarkdowntoPDF style) ---
function renderHtmlDoc(meta, tokens, themeName = 'executive') {
  const theme = THEMES[themeName] || THEMES.executive;
  let bodyHtml = '';

  // Cover Page
  if (meta.cover) {
    bodyHtml += `
    <div class="cover-page">
      <div class="cover-accent-bar"></div>
      <div class="cover-badge">${escapeXml(meta.version ? 'VERSION ' + meta.version : 'EXECUTIVE BRIEF')}</div>
      <h1 class="cover-title">${escapeXml(meta.title)}</h1>
      ${meta.subtitle ? `<div class="cover-subtitle">${escapeXml(meta.subtitle)}</div>` : ''}
      <div class="cover-footer">
        ${meta.author ? `<div class="cover-meta-item"><strong>PREPARED BY</strong><span>${escapeXml(meta.author)}</span></div>` : ''}
        ${meta.date ? `<div class="cover-meta-item"><strong>DATE</strong><span>${escapeXml(meta.date)}</span></div>` : ''}
      </div>
    </div>
    <div class="page-break"></div>
    `;
  }

  // Document Body
  bodyHtml += '<div class="document-content">';

  for (const token of tokens) {
    switch (token.type) {
      case 'heading': {
        const cls = `heading-h${token.level}`;
        bodyHtml += `<h${token.level} class="${cls}">${inlineToHtml(token.text)}</h${token.level}>\n`;
        break;
      }
      case 'paragraph': {
        const rendered = inlineToHtml(token.text);
        if (rendered.startsWith('<figure')) {
          bodyHtml += `${rendered}\n`;
        } else {
          bodyHtml += `<p>${rendered}</p>\n`;
        }
        break;
      }
      case 'blockquote': {
        bodyHtml += `<blockquote><p>${inlineToHtml(token.text)}</p></blockquote>\n`;
        break;
      }
      case 'callout': {
        const cConfig = CALLOUT_TYPES[token.calloutType] || CALLOUT_TYPES.NOTE;
        bodyHtml += `
        <div class="callout callout-${token.calloutType.toLowerCase()}">
          <div class="callout-header">
            <span class="callout-icon">${getCalloutSvg(token.calloutType)}</span>
            <span class="callout-title">${cConfig.title}</span>
          </div>
          <div class="callout-body">
            ${token.content.split('\n').map(p => p.trim() ? `<p>${inlineToHtml(p)}</p>` : '').join('')}
          </div>
        </div>\n`;
        break;
      }
      case 'code': {
        bodyHtml += `
        <div class="code-container">
          ${token.lang ? `<div class="code-lang-badge">${escapeXml(token.lang.toUpperCase())}</div>` : ''}
          <pre><code>${escapeXml(token.code)}</code></pre>
        </div>\n`;
        break;
      }
      case 'list': {
        const tag = token.listType;
        bodyHtml += `<${tag}>\n`;
        for (const itm of token.items) {
          bodyHtml += `  <li>${inlineToHtml(itm)}</li>\n`;
        }
        bodyHtml += `</${tag}>\n`;
        break;
      }
      case 'table': {
        bodyHtml += '<div class="table-wrapper"><table>\n<thead><tr>\n';
        token.headers.forEach((h, idx) => {
          const align = token.aligns[idx] || 'left';
          bodyHtml += `  <th style="text-align: ${align}">${inlineToHtml(h)}</th>\n`;
        });
        bodyHtml += '</tr></thead>\n<tbody>\n';
        token.rows.forEach(row => {
          bodyHtml += '<tr>\n';
          row.forEach((cell, idx) => {
            const align = token.aligns[idx] || 'left';
            bodyHtml += `  <td style="text-align: ${align}">${inlineToHtml(cell)}</td>\n`;
          });
          bodyHtml += '</tr>\n';
        });
        bodyHtml += '</tbody></table></div>\n';
        break;
      }
      case 'hr': {
        bodyHtml += '<hr class="doc-divider"/>\n';
        break;
      }
    }
  }

  bodyHtml += '</div>';

  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>${escapeXml(meta.title)}</title>
  <style>
    /* PAGE & LAYOUT SETUP */
    @page {
      size: A4;
      margin: 20mm 18mm 22mm 18mm;
      @top-left {
        content: "${escapeCssString(meta.headerLeft)}";
        font-family: ${theme.fontBody};
        font-size: 8pt;
        color: ${theme.textMuted};
        border-bottom: 0.5pt solid ${theme.border};
        padding-bottom: 4mm;
      }
      @top-right {
        content: "${escapeCssString(meta.date)}";
        font-family: ${theme.fontBody};
        font-size: 8pt;
        color: ${theme.textMuted};
        border-bottom: 0.5pt solid ${theme.border};
        padding-bottom: 4mm;
      }
      @bottom-left {
        content: "${escapeCssString(meta.footerLeft)}";
        font-family: ${theme.fontBody};
        font-size: 8pt;
        color: ${theme.textMuted};
        border-top: 0.5pt solid ${theme.border};
        padding-top: 4mm;
      }
      @bottom-right {
        content: "Page " counter(page) " of " counter(pages);
        font-family: ${theme.fontBody};
        font-size: 8pt;
        font-weight: 600;
        color: ${theme.textMuted};
        border-top: 0.5pt solid ${theme.border};
        padding-top: 4mm;
      }
    }

    * { box-sizing: border-box; }
    body {
      font-family: ${theme.fontBody};
      color: ${theme.text};
      line-height: 1.65;
      font-size: 10.5pt;
      margin: 0;
      padding: 0;
      background: #FFFFFF;
      -webkit-font-smoothing: antialiased;
    }

    /* SCREEN CONTAINER PREVIEW */
    @media screen {
      body {
        background: #F1F5F9;
        padding: 40px 20px;
        display: flex;
        justify-content: center;
      }
      .page-canvas {
        background: #FFFFFF;
        width: 210mm;
        min-height: 297mm;
        padding: 24mm 22mm;
        box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1), 0 8px 10px -6px rgba(0, 0, 0, 0.1);
        border-radius: 6px;
        position: relative;
      }
      .screen-header-bar {
        display: flex;
        justify-content: space-between;
        border-bottom: 1px solid ${theme.border};
        padding-bottom: 8px;
        margin-bottom: 24px;
        font-size: 8.5pt;
        color: ${theme.textMuted};
        text-transform: uppercase;
        letter-spacing: 0.05em;
      }
      .screen-footer-bar {
        display: flex;
        justify-content: space-between;
        border-top: 1px solid ${theme.border};
        padding-top: 8px;
        margin-top: 36px;
        font-size: 8.5pt;
        color: ${theme.textMuted};
      }
      .print-btn-bar {
        position: fixed;
        bottom: 24px;
        right: 24px;
        z-index: 1000;
      }
      .print-btn {
        background: ${theme.primary};
        color: #FFFFFF;
        border: none;
        padding: 12px 24px;
        font-size: 14px;
        font-weight: 600;
        border-radius: 8px;
        cursor: pointer;
        box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        transition: transform 0.1s ease;
      }
      .print-btn:hover {
        opacity: 0.95;
        transform: translateY(-1px);
      }
    }

    /* TYPOGRAPHY */
    h1, h2, h3, h4, h5, h6 {
      font-family: ${theme.fontHead};
      color: ${theme.primaryDark};
      font-weight: 700;
      margin-top: 1.6em;
      margin-bottom: 0.6em;
      line-height: 1.25;
      page-break-after: avoid;
      break-after: avoid;
    }
    h1 {
      font-size: 22pt;
      color: ${theme.primary};
      border-bottom: 2px solid ${theme.primary};
      padding-bottom: 6px;
      margin-top: 0;
    }
    h2 {
      font-size: 15pt;
      border-bottom: 1px solid ${theme.border};
      padding-bottom: 4px;
      margin-top: 1.8em;
    }
    h3 { font-size: 12.5pt; }
    h4 { font-size: 11pt; color: ${theme.textMuted}; text-transform: uppercase; letter-spacing: 0.05em; }

    p {
      margin-top: 0;
      margin-bottom: 1em;
      text-align: justify;
    }

    strong { font-weight: 700; color: ${theme.primaryDark}; }
    em { font-style: italic; }

    a {
      color: ${theme.primary};
      text-decoration: underline;
      text-underline-offset: 2px;
    }

    /* LISTS */
    ul, ol {
      margin-top: 0;
      margin-bottom: 1.2em;
      padding-left: 24px;
    }
    li {
      margin-bottom: 0.4em;
      line-height: 1.6;
    }

    /* TABLES (Publication Grade) */
    .table-wrapper {
      margin: 1.4em 0;
      page-break-inside: avoid;
      break-inside: avoid;
      width: 100%;
      overflow-x: auto;
    }
    table {
      width: 100%;
      border-collapse: collapse;
      font-size: 9.5pt;
      line-height: 1.5;
    }
    th {
      background-color: ${theme.bgHeader};
      color: ${theme.bgHeaderTxt};
      font-weight: 700;
      text-align: left;
      padding: 10px 14px;
      font-size: 9pt;
      letter-spacing: 0.03em;
      text-transform: uppercase;
      border: 1px solid ${theme.border};
    }
    td {
      padding: 9px 14px;
      border: 1px solid ${theme.border};
      color: ${theme.text};
    }
    tbody tr:nth-child(even) {
      background-color: ${theme.bgZebra};
    }

    /* CALLOUT ADMONITIONS (MarkdowntoPDF style) */
    .callout {
      margin: 1.4em 0;
      padding: 14px 18px;
      border-radius: 6px;
      page-break-inside: avoid;
      break-inside: avoid;
      border-left: 4px solid;
    }
    .callout-header {
      display: flex;
      align-items: center;
      gap: 8px;
      margin-bottom: 6px;
      font-weight: 700;
      font-size: 9pt;
      letter-spacing: 0.05em;
    }
    .callout-icon { display: flex; align-items: center; }
    .callout-icon svg { width: 16px; height: 16px; }
    .callout-body p { margin-bottom: 0.4em; }
    .callout-body p:last-child { margin-bottom: 0; }

    .callout-note {
      border-color: ${CALLOUT_TYPES.NOTE.border};
      background-color: ${CALLOUT_TYPES.NOTE.bg};
      color: ${CALLOUT_TYPES.NOTE.text};
    }
    .callout-tip {
      border-color: ${CALLOUT_TYPES.TIP.border};
      background-color: ${CALLOUT_TYPES.TIP.bg};
      color: ${CALLOUT_TYPES.TIP.text};
    }
    .callout-important {
      border-color: ${CALLOUT_TYPES.IMPORTANT.border};
      background-color: ${CALLOUT_TYPES.IMPORTANT.bg};
      color: ${CALLOUT_TYPES.IMPORTANT.text};
    }
    .callout-warning {
      border-color: ${CALLOUT_TYPES.WARNING.border};
      background-color: ${CALLOUT_TYPES.WARNING.bg};
      color: ${CALLOUT_TYPES.WARNING.text};
    }
    .callout-caution {
      border-color: ${CALLOUT_TYPES.CAUTION.border};
      background-color: ${CALLOUT_TYPES.CAUTION.bg};
      color: ${CALLOUT_TYPES.CAUTION.text};
    }

    /* CODE BLOCKS */
    code {
      font-family: ${theme.fontCode};
      font-size: 8.5pt;
      background: ${theme.bgCode};
      padding: 2px 5px;
      border-radius: 4px;
      border: 1px solid ${theme.border};
      color: ${theme.primaryDark};
    }
    .code-container {
      margin: 1.4em 0;
      position: relative;
      border-radius: 6px;
      border: 1px solid ${theme.border};
      background: ${theme.bgCode};
      page-break-inside: avoid;
      break-inside: avoid;
    }
    .code-lang-badge {
      position: absolute;
      top: 6px;
      right: 10px;
      font-size: 7.5pt;
      font-weight: 700;
      color: ${theme.textMuted};
      letter-spacing: 0.05em;
    }
    pre {
      margin: 0;
      padding: 14px 18px;
      overflow-x: auto;
    }
    pre code {
      background: transparent;
      padding: 0;
      border: none;
      font-size: 8.5pt;
      line-height: 1.5;
    }

    /* BLOCKQUOTE */
    blockquote {
      margin: 1.4em 0;
      padding: 10px 18px;
      border-left: 3px solid ${theme.primary};
      background: ${theme.bgZebra};
      color: ${theme.textMuted};
      font-style: italic;
    }

    /* DIVIDER */
    hr.doc-divider {
      border: 0;
      height: 1px;
      background: ${theme.border};
      margin: 2em 0;
    }

    /* COVER PAGE */
    .cover-page {
      min-height: 230mm;
      display: flex;
      flex-direction: column;
      justify-content: center;
      position: relative;
      padding: 40mm 10mm;
    }
    .cover-accent-bar {
      width: 60px;
      height: 6px;
      background: ${theme.primary};
      margin-bottom: 24px;
      border-radius: 3px;
    }
    .cover-badge {
      font-size: 9pt;
      font-weight: 700;
      letter-spacing: 0.1em;
      color: ${theme.textMuted};
      margin-bottom: 16px;
    }
    .cover-title {
      font-size: 32pt;
      line-height: 1.15;
      color: ${theme.primaryDark};
      border: none;
      padding: 0;
      margin-bottom: 12px;
    }
    .cover-subtitle {
      font-size: 16pt;
      color: ${theme.textMuted};
      margin-bottom: 48px;
      line-height: 1.4;
      font-weight: 400;
    }
    .cover-footer {
      display: flex;
      gap: 40px;
      border-top: 1px solid ${theme.border};
      padding-top: 24px;
      margin-top: auto;
    }
    .cover-meta-item {
      display: flex;
      flex-direction: column;
      gap: 4px;
      font-size: 9pt;
    }
    .cover-meta-item strong {
      font-size: 7.5pt;
      color: ${theme.textMuted};
      letter-spacing: 0.08em;
    }

    .page-break {
      page-break-before: always;
      break-before: page;
    }
  </style>
</head>
<body>
  <div class="print-btn-bar">
    <button class="print-btn" onclick="window.print()">Export / Print PDF</button>
  </div>
  <div class="page-canvas">
    <div class="screen-header-bar">
      <span>${escapeXml(meta.headerLeft)}</span>
      <span>${escapeXml(meta.date)}</span>
    </div>

    ${bodyHtml}

    <div class="screen-footer-bar">
      <span>${escapeXml(meta.footerLeft)}</span>
      <span>Studio-grade rendering</span>
    </div>
  </div>
</body>
</html>`;
}

function getCalloutSvg(type) {
  switch (type) {
    case 'TIP':
      return `<svg viewBox="0 0 24 24" fill="none" stroke="${CALLOUT_TYPES.TIP.border}" stroke-width="2"><path d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>`;
    case 'IMPORTANT':
      return `<svg viewBox="0 0 24 24" fill="none" stroke="${CALLOUT_TYPES.IMPORTANT.border}" stroke-width="2"><path d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>`;
    case 'WARNING':
      return `<svg viewBox="0 0 24 24" fill="none" stroke="${CALLOUT_TYPES.WARNING.border}" stroke-width="2"><path d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"/></svg>`;
    case 'CAUTION':
      return `<svg viewBox="0 0 24 24" fill="none" stroke="${CALLOUT_TYPES.CAUTION.border}" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg>`;
    default:
      return `<svg viewBox="0 0 24 24" fill="none" stroke="${CALLOUT_TYPES.NOTE.border}" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="16" x2="12" y2="12"/><line x1="12" y1="8" x2="12.01" y2="8"/></svg>`;
  }
}

// --- OPENXML DOCX GENERATOR (MarkdowntoWord style) ---
function buildDocxFiles(meta, tokens, themeName = 'executive') {
  const theme = THEMES[themeName] || THEMES.executive;
  const wordFont = theme.wordFont || 'Calibri';
  const headColor = theme.wordHeadColor || '1E3A8A';
  const textColor = theme.wordTextColor || '0F172A';

  // Styles XML
  const stylesXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:docDefaults>
    <w:rPrDefault>
      <w:rPr>
        <w:rFonts w:ascii="${wordFont}" w:hAnsi="${wordFont}" w:cs="${wordFont}"/>
        <w:sz w:val="22"/>
        <w:color w:val="${textColor}"/>
      </w:rPr>
    </w:rPrDefault>
    <w:pPrDefault>
      <w:pPr>
        <w:spacing w:line="276" w:lineRule="auto" w:after="160"/>
      </w:pPr>
    </w:pPrDefault>
  </w:docDefaults>

  <w:style w:type="paragraph" w:styleId="Normal" w:default="1">
    <w:name w:val="Normal"/>
  </w:style>

  <w:style w:type="paragraph" w:styleId="Heading1">
    <w:name w:val="heading 1"/>
    <w:pPr>
      <w:keepNext/>
      <w:spacing w:before="360" w:after="160"/>
      <w:pBdr>
        <w:bottom w:val="single" w:sz="12" w:space="4" w:color="${headColor}"/>
      </w:pBdr>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="${wordFont}" w:hAnsi="${wordFont}"/>
      <w:b/>
      <w:sz w:val="36"/>
      <w:color w:val="${headColor}"/>
    </w:rPr>
  </w:style>

  <w:style w:type="paragraph" w:styleId="Heading2">
    <w:name w:val="heading 2"/>
    <w:pPr>
      <w:keepNext/>
      <w:spacing w:before="280" w:after="120"/>
      <w:pBdr>
        <w:bottom w:val="single" w:sz="4" w:space="3" w:color="CBD5E1"/>
      </w:pBdr>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="${wordFont}" w:hAnsi="${wordFont}"/>
      <w:b/>
      <w:sz w:val="28"/>
      <w:color w:val="${textColor}"/>
    </w:rPr>
  </w:style>

  <w:style w:type="paragraph" w:styleId="Heading3">
    <w:name w:val="heading 3"/>
    <w:pPr>
      <w:keepNext/>
      <w:spacing w:before="200" w:after="80"/>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="${wordFont}" w:hAnsi="${wordFont}"/>
      <w:b/>
      <w:sz w:val="24"/>
      <w:color w:val="334155"/>
    </w:rPr>
  </w:style>

  <w:style w:type="paragraph" w:styleId="CoverTitle">
    <w:name w:val="Cover Title"/>
    <w:pPr>
      <w:spacing w:before="720" w:after="240"/>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="${wordFont}" w:hAnsi="${wordFont}"/>
      <w:b/>
      <w:sz w:val="56"/>
      <w:color w:val="${textColor}"/>
    </w:rPr>
  </w:style>

  <w:style w:type="paragraph" w:styleId="CoverSubtitle">
    <w:name w:val="Cover Subtitle"/>
    <w:pPr>
      <w:spacing w:before="0" w:after="600"/>
    </w:pPr>
    <w:rPr>
      <w:sz w:val="30"/>
      <w:color w:val="64748B"/>
    </w:rPr>
  </w:style>

  <w:style w:type="paragraph" w:styleId="CodeBlock">
    <w:name w:val="Code Block"/>
    <w:pPr>
      <w:spacing w:before="120" w:after="120" w:line="240" w:lineRule="auto"/>
      <w:shd w:val="clear" w:color="auto" w:fill="F1F5F9"/>
      <w:pBdr>
        <w:left w:val="single" w:sz="18" w:space="8" w:color="CBD5E1"/>
      </w:pBdr>
      <w:ind w:left="240" w:right="240"/>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="Consolas" w:hAnsi="Consolas"/>
      <w:sz w:val="19"/>
      <w:color w:val="0F172A"/>
    </w:rPr>
  </w:style>
</w:styles>`;

  // Document XML body construction
  let bodyXml = '';

  // Cover Page
  if (meta.cover) {
    bodyXml += `
    <w:p><w:pPr><w:spacing w:before="1440"/></w:pPr></w:p>
    <w:p>
      <w:pPr><w:pStyle w:val="CoverTitle"/></w:pPr>
      <w:r><w:t>${escapeXml(meta.title)}</w:t></w:r>
    </w:p>
    ${meta.subtitle ? `
    <w:p>
      <w:pPr><w:pStyle w:val="CoverSubtitle"/></w:pPr>
      <w:r><w:t>${escapeXml(meta.subtitle)}</w:t></w:r>
    </w:p>` : ''}
    <w:p><w:pPr><w:spacing w:before="2400"/></w:pPr></w:p>
    <w:p>
      <w:r><w:rPr><w:b/><w:sz w:val="20"/><w:color w:val="64748B"/></w:rPr><w:t>PREPARED BY: </w:t></w:r>
      <w:r><w:rPr><w:b/><w:sz w:val="20"/></w:rPr><w:t>${escapeXml(meta.author || 'Super Studio')}</w:t></w:r>
    </w:p>
    <w:p>
      <w:r><w:rPr><w:b/><w:sz w:val="20"/><w:color w:val="64748B"/></w:rPr><w:t>DATE: </w:t></w:r>
      <w:r><w:rPr><w:sz w:val="20"/></w:rPr><w:t>${escapeXml(meta.date)}</w:t></w:r>
    </w:p>
    <w:p>
      <w:r><w:rPr><w:b/><w:sz w:val="20"/><w:color w:val="64748B"/></w:rPr><w:t>VERSION: </w:t></w:r>
      <w:r><w:rPr><w:sz w:val="20"/></w:rPr><w:t>${escapeXml(meta.version)}</w:t></w:r>
    </w:p>
    <w:p><w:r><w:br w:type="page"/></w:r></w:p>
    `;
  }

  // Iterate tokens
  for (const token of tokens) {
    switch (token.type) {
      case 'heading': {
        const styleId = token.level === 1 ? 'Heading1' : (token.level === 2 ? 'Heading2' : 'Heading3');
        bodyXml += `
        <w:p>
          <w:pPr><w:pStyle w:val="${styleId}"/></w:pPr>
          ${inlineToWordRuns(token.text)}
        </w:p>`;
        break;
      }
      case 'paragraph': {
        bodyXml += `
        <w:p>
          ${inlineToWordRuns(token.text)}
        </w:p>`;
        break;
      }
      case 'blockquote': {
        bodyXml += `
        <w:p>
          <w:pPr>
            <w:pBdr><w:left w:val="single" w:sz="18" w:space="10" w:color="${headColor}"/></w:pBdr>
            <w:shd w:val="clear" w:color="auto" w:fill="F8FAFC"/>
            <w:ind w:left="280"/>
          </w:pPr>
          <w:r><w:rPr><w:i/><w:color w:val="475569"/></w:rPr><w:t>${escapeXml(token.text)}</w:t></w:r>
        </w:p>`;
        break;
      }
      case 'callout': {
        const cConfig = CALLOUT_TYPES[token.calloutType] || CALLOUT_TYPES.NOTE;
        bodyXml += `
        <w:p>
          <w:pPr>
            <w:pBdr><w:left w:val="single" w:sz="24" w:space="12" w:color="${cConfig.wordColor}"/></w:pBdr>
            <w:shd w:val="clear" w:color="auto" w:fill="${cConfig.wordBg}"/>
            <w:ind w:left="280" w:right="280"/>
            <w:spacing w:before="160" w:after="80"/>
          </w:pPr>
          <w:r><w:rPr><w:b/><w:sz w:val="20"/><w:color w:val="${cConfig.wordColor}"/></w:rPr><w:t>[${escapeXml(cConfig.title)}]</w:t></w:r>
        </w:p>`;
        for (const line of token.content.split('\n')) {
          if (!line.trim()) continue;
          bodyXml += `
          <w:p>
            <w:pPr>
              <w:pBdr><w:left w:val="single" w:sz="24" w:space="12" w:color="${cConfig.wordColor}"/></w:pBdr>
              <w:shd w:val="clear" w:color="auto" w:fill="${cConfig.wordBg}"/>
              <w:ind w:left="280" w:right="280"/>
              <w:spacing w:before="0" w:after="80"/>
            </w:pPr>
            ${inlineToWordRuns(line)}
          </w:p>`;
        }
        break;
      }
      case 'code': {
        for (const line of token.code.split('\n')) {
          bodyXml += `
          <w:p>
            <w:pPr><w:pStyle w:val="CodeBlock"/></w:pPr>
            <w:r><w:t xml:space="preserve">${escapeXml(line || ' ')}</w:t></w:r>
          </w:p>`;
        }
        break;
      }
      case 'list': {
        for (const item of token.items) {
          bodyXml += `
          <w:p>
            <w:pPr>
              <w:ind w:left="480" w:hanging="240"/>
            </w:pPr>
            <w:r><w:rPr><w:b/><w:color w:val="${headColor}"/></w:rPr><w:t xml:space="preserve">•  </w:t></w:r>
            ${inlineToWordRuns(item)}
          </w:p>`;
        }
        break;
      }
      case 'table': {
        bodyXml += `
        <w:tbl>
          <w:tblPr>
            <w:tblW w:w="9360" w:type="dxa"/>
            <w:tblBorders>
              <w:top w:val="single" w:sz="6" w:space="0" w:color="CBD5E1"/>
              <w:left w:val="single" w:sz="6" w:space="0" w:color="CBD5E1"/>
              <w:bottom w:val="single" w:sz="6" w:space="0" w:color="CBD5E1"/>
              <w:right w:val="single" w:sz="6" w:space="0" w:color="CBD5E1"/>
              <w:insideH w:val="single" w:sz="4" w:space="0" w:color="E2E8F0"/>
              <w:insideV w:val="single" w:sz="4" w:space="0" w:color="E2E8F0"/>
            </w:tblBorders>
            <w:tblCellMar>
              <w:top w:w="120" w:type="dxa"/>
              <w:left w:w="160" w:type="dxa"/>
              <w:bottom w:w="120" w:type="dxa"/>
              <w:right w:w="160" w:type="dxa"/>
            </w:tblCellMar>
          </w:tblPr>
          <w:tr>
            <w:trPr><w:tblHeader/></w:trPr>
            ${token.headers.map((h, idx) => {
              const align = token.aligns[idx] || 'left';
              const jc = align === 'center' ? 'center' : (align === 'right' ? 'right' : 'left');
              return `
            <w:tc>
              <w:tcPr>
                <w:shd w:val="clear" w:color="auto" w:fill="0F172A"/>
              </w:tcPr>
              <w:p>
                <w:pPr><w:jc w:val="${jc}"/></w:pPr>
                <w:r><w:rPr><w:b/><w:sz w:val="19"/><w:color w:val="FFFFFF"/></w:rPr><w:t>${escapeXml(h)}</w:t></w:r>
              </w:p>
            </w:tc>`;
            }).join('')}
          </w:tr>
          ${token.rows.map((row, rIdx) => `
          <w:tr>
            ${row.map((cell, idx) => {
              const align = token.aligns[idx] || 'left';
              const jc = align === 'center' ? 'center' : (align === 'right' ? 'right' : 'left');
              return `
            <w:tc>
              <w:tcPr>
                ${rIdx % 2 === 1 ? '<w:shd w:val="clear" w:color="auto" w:fill="F8FAFC"/>' : ''}
              </w:tcPr>
              <w:p>
                <w:pPr><w:jc w:val="${jc}"/></w:pPr>
                ${inlineToWordRuns(cell)}
              </w:p>
            </w:tc>`;
            }).join('')}
          </w:tr>`).join('')}
        </w:tbl>
        <w:p><w:pPr><w:spacing w:after="200"/></w:pPr></w:p>`;
        break;
      }
      case 'hr': {
        bodyXml += `
        <w:p>
          <w:pPr>
            <w:pBdr><w:bottom w:val="single" w:sz="8" w:space="1" w:color="E2E8F0"/></w:pBdr>
            <w:spacing w:before="240" w:after="240"/>
          </w:pPr>
        </w:p>`;
        break;
      }
    }
  }

  // Section properties with Header & Footer references
  const docXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
            xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <w:body>
    ${bodyXml}
    <w:sectPr>
      <w:headerReference w:type="default" r:id="rIdHeader1"/>
      <w:footerReference w:type="default" r:id="rIdFooter1"/>
      <w:pgSz w:w="11906" w:h="16838"/>
      <w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440" w:header="720" w:footer="720"/>
    </w:sectPr>
  </w:body>
</w:document>`;

  // Header XML
  const headerXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:hdr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:p>
    <w:pPr>
      <w:pBdr><w:bottom w:val="single" w:sz="4" w:space="2" w:color="CBD5E1"/></w:pBdr>
      <w:tabs><w:tab w:val="right" w:pos="9020"/></w:tabs>
    </w:pPr>
    <w:r><w:rPr><w:sz w:val="17"/><w:color w:val="64748B"/></w:rPr><w:t>${escapeXml(meta.headerLeft)}</w:t></w:r>
    <w:r><w:tab/></w:r>
    <w:r><w:rPr><w:sz w:val="17"/><w:color w:val="64748B"/></w:rPr><w:t>${escapeXml(meta.date)}</w:t></w:r>
  </w:p>
</w:hdr>`;

  // Footer XML with PAGE of NUMPAGES dynamic fields
  const footerXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:p>
    <w:pPr>
      <w:pBdr><w:top w:val="single" w:sz="4" w:space="2" w:color="CBD5E1"/></w:pBdr>
      <w:tabs><w:tab w:val="right" w:pos="9020"/></w:tabs>
    </w:pPr>
    <w:r><w:rPr><w:sz w:val="17"/><w:color w:val="64748B"/></w:rPr><w:t>${escapeXml(meta.footerLeft)}</w:t></w:r>
    <w:r><w:tab/></w:r>
    <w:r><w:rPr><w:b/><w:sz w:val="17"/><w:color w:val="64748B"/></w:rPr><w:t>Page </w:t></w:r>
    <w:fldSimple w:instr="PAGE"/>
    <w:r><w:rPr><w:b/><w:sz w:val="17"/><w:color w:val="64748B"/></w:rPr><w:t> of </w:t></w:r>
    <w:fldSimple w:instr="NUMPAGES"/>
  </w:p>
</w:ftr>`;

  // Relationships
  const docRelsXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
  <Relationship Id="rIdHeader1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/header" Target="header1.xml"/>
  <Relationship Id="rIdFooter1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/>
</Relationships>`;

  const contentTypesXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
  <Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>
  <Override PartName="/word/header1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.header+xml"/>
  <Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>
</Types>`;

  const pkgRelsXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>`;

  return {
    docXml,
    stylesXml,
    headerXml,
    footerXml,
    docRelsXml,
    contentTypesXml,
    pkgRelsXml
  };
}

function inlineToWordRuns(str) {
  if (!str) return '<w:r><w:t></w:t></w:r>';
  let xml = '';
  // Tokenize bold, italic, code
  const parts = str.split(/(\*\*[^*]+\*\*|\*[^*]+\*|`[^`]+`)/);
  for (const part of parts) {
    if (!part) continue;
    if (part.startsWith('**') && part.endsWith('**')) {
      const text = part.slice(2, -2);
      xml += `<w:r><w:rPr><w:b/><w:color w:val="0F172A"/></w:rPr><w:t xml:space="preserve">${escapeXml(text)}</w:t></w:r>`;
    } else if (part.startsWith('*') && part.endsWith('*')) {
      const text = part.slice(1, -1);
      xml += `<w:r><w:rPr><w:i/></w:rPr><w:t xml:space="preserve">${escapeXml(text)}</w:t></w:r>`;
    } else if (part.startsWith('`') && part.endsWith('`')) {
      const text = part.slice(1, -1);
      xml += `<w:r><w:rPr><w:rFonts w:ascii="Consolas"/><w:shd w:val="clear" w:color="auto" w:fill="F1F5F9"/><w:sz w:val="19"/><w:color w:val="0F172A"/></w:rPr><w:t xml:space="preserve">${escapeXml(text)}</w:t></w:r>`;
    } else {
      xml += `<w:r><w:t xml:space="preserve">${escapeXml(part)}</w:t></w:r>`;
    }
  }
  return xml;
}

// --- PACKAGE DOCX VIA POWERSHELL ---
function packageDocx(outputDocxPath, docxFiles) {
  const tempDir = path.join(path.dirname(outputDocxPath), `_docx_tmp_${Date.now()}`);
  try {
    fs.mkdirSync(path.join(tempDir, '_rels'), { recursive: true });
    fs.mkdirSync(path.join(tempDir, 'word', '_rels'), { recursive: true });

    fs.writeFileSync(path.join(tempDir, '[Content_Types].xml'), docxFiles.contentTypesXml, 'utf8');
    fs.writeFileSync(path.join(tempDir, '_rels', '.rels'), docxFiles.pkgRelsXml, 'utf8');
    fs.writeFileSync(path.join(tempDir, 'word', '_rels', 'document.xml.rels'), docxFiles.docRelsXml, 'utf8');
    fs.writeFileSync(path.join(tempDir, 'word', 'styles.xml'), docxFiles.stylesXml, 'utf8');
    fs.writeFileSync(path.join(tempDir, 'word', 'document.xml'), docxFiles.docXml, 'utf8');
    fs.writeFileSync(path.join(tempDir, 'word', 'header1.xml'), docxFiles.headerXml, 'utf8');
    fs.writeFileSync(path.join(tempDir, 'word', 'footer1.xml'), docxFiles.footerXml, 'utf8');

    const zipTemp = path.join(tempDir, 'bundle.zip');
    const psCmd = `Compress-Archive -Path '${tempDir}\\*' -DestinationPath '${zipTemp}' -Force`;
    execSync(`powershell -NoProfile -Command "${psCmd}"`, { stdio: 'pipe' });

    if (fs.existsSync(outputDocxPath)) {
      fs.unlinkSync(outputDocxPath);
    }
    fs.copyFileSync(zipTemp, outputDocxPath);
    return true;
  } finally {
    try {
      fs.rmSync(tempDir, { recursive: true, force: true });
    } catch (e) {}
  }
}

// --- MAIN CLI ---
function main() {
  const args = process.argv.slice(2);
  if (args.length === 0 || args.includes('--help') || args.includes('-h')) {
    console.log(`
Markdown Document Studio CLI (md-doc-studio)
Usage: node md-doc-studio.js <input.md> [options]

Options:
  --format <docx|html|pdf|all>   Target output format (default: all)
  --theme <theme>               Theme: executive | technical | scholar | minimal (default: executive)
  --cover                       Generate an executive cover page
  --title <title>               Override document title
  --subtitle <subtitle>         Override document subtitle
  --author <author>             Document author
  --out <dir-or-file>           Output directory or base file path
    `);
    process.exit(0);
  }

  const inputFile = args[0];
  if (!fs.existsSync(inputFile)) {
    console.error(`Error: File not found: ${inputFile}`);
    process.exit(1);
  }

  let format = 'all';
  let theme = 'executive';
  let overrideTitle = null;
  let overrideSubtitle = null;
  let overrideAuthor = null;
  let forceCover = false;
  let outPath = null;

  for (let i = 1; i < args.length; i++) {
    const a = args[i];
    if (a === '--format' && args[i + 1]) format = args[++i].toLowerCase();
    else if (a === '--theme' && args[i + 1]) theme = args[++i].toLowerCase();
    else if (a === '--title' && args[i + 1]) overrideTitle = args[++i];
    else if (a === '--subtitle' && args[i + 1]) overrideSubtitle = args[++i];
    else if (a === '--author' && args[i + 1]) overrideAuthor = args[++i];
    else if (a === '--cover') forceCover = true;
    else if (a === '--out' && args[i + 1]) outPath = args[++i];
  }

  const content = fs.readFileSync(inputFile, 'utf8');
  const { meta, tokens } = parseMarkdown(content);

  if (overrideTitle) meta.title = overrideTitle;
  if (overrideSubtitle) meta.subtitle = overrideSubtitle;
  if (overrideAuthor) meta.author = overrideAuthor;
  if (forceCover) meta.cover = true;
  if (theme) meta.theme = theme;

  const baseDir = outPath ? (fs.existsSync(outPath) && fs.statSync(outPath).isDirectory() ? outPath : path.dirname(outPath)) : path.dirname(inputFile);
  const baseName = outPath && !fs.existsSync(outPath) && !outPath.endsWith('/') && !outPath.endsWith('\\') ?
                   path.basename(outPath, path.extname(outPath)) :
                   path.basename(inputFile, path.extname(inputFile));

  const results = [];

  // Generate HTML (Print & PDF ready)
  if (format === 'all' || format === 'html' || format === 'pdf') {
    const htmlFile = path.join(baseDir, `${baseName}.html`);
    const htmlContent = renderHtmlDoc(meta, tokens, meta.theme);
    fs.writeFileSync(htmlFile, htmlContent, 'utf8');
    results.push({ type: 'HTML / PDF-Ready', path: htmlFile });
  }

  // Generate Word (.docx)
  if (format === 'all' || format === 'docx') {
    const docxFile = path.join(baseDir, `${baseName}.docx`);
    const docxFiles = buildDocxFiles(meta, tokens, meta.theme);
    packageDocx(docxFile, docxFiles);
    results.push({ type: 'Word (.docx)', path: docxFile });
  }

  console.log(`\n======================================================`);
  console.log(`Markdown Document Studio - Build Completed`);
  console.log(`Document: "${meta.title}" | Theme: ${meta.theme}`);
  console.log(`======================================================`);
  for (const r of results) {
    const size = fs.statSync(r.path).size;
    console.log(`[✔] ${r.type}: ${r.path} (${size} bytes)`);
  }
  console.log(`======================================================\n`);
}

if (require.main === module) {
  main();
}
