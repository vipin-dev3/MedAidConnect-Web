export type ChatContentBlock =
  | { type: 'paragraph'; text: string }
  | { type: 'bullet'; text: string }
  | { type: 'table'; headers: string[]; rows: string[][] };

export interface TextSegment {
  text: string;
  bold: boolean;
}

const TABLE_SEPARATOR_RE = /^\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)+\|?$/;

function splitTableCells(line: string): string[] {
  const trimmed = line.trim();
  const withoutOuterPipes = trimmed.replace(/^\|/, '').replace(/\|$/, '');
  return withoutOuterPipes.split('|').map((cell) => cell.trim());
}

function isPipeRow(line: string): boolean {
  const trimmed = line.trim();
  return trimmed.includes('|') && splitTableCells(trimmed).length >= 2;
}

/**
 * Parse assistant text into paragraphs, styled bullets, and GFM Markdown tables.
 */
export function parseChatBlocks(content: string): ChatContentBlock[] {
  const lines = content.split('\n');
  const blocks: ChatContentBlock[] = [];
  let i = 0;

  while (i < lines.length) {
    const trimmed = lines[i].trim();
    if (!trimmed) {
      i += 1;
      continue;
    }

    if (
      isPipeRow(trimmed) &&
      i + 1 < lines.length &&
      TABLE_SEPARATOR_RE.test(lines[i + 1].trim())
    ) {
      const headers = splitTableCells(trimmed);
      const rows: string[][] = [];
      i += 2;
      while (i < lines.length && isPipeRow(lines[i]) && !TABLE_SEPARATOR_RE.test(lines[i].trim())) {
        const rawCells = splitTableCells(lines[i]);
        const normalized = headers.map((_, colIdx) => rawCells[colIdx] ?? '');
        rows.push(normalized);
        i += 1;
      }
      blocks.push({ type: 'table', headers, rows });
      continue;
    }

    if (trimmed.startsWith('•') || trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
      const text = trimmed.replace(/^[•*-]\s*/, '');
      if (text) {
        blocks.push({ type: 'bullet', text });
      }
      i += 1;
      continue;
    }

    blocks.push({ type: 'paragraph', text: trimmed });
    i += 1;
  }

  return blocks;
}

/**
 * Split **bold** markers safely into JSX-ready text segments.
 */
export function parseBoldSegments(text: string): TextSegment[] {
  const segments: TextSegment[] = [];
  const parts = text.split(/(\*\*[^*]+\*\*)/g);
  for (const part of parts) {
    if (!part) continue;
    if (part.startsWith('**') && part.endsWith('**') && part.length > 4) {
      segments.push({ text: part.slice(2, -2), bold: true });
    } else {
      segments.push({ text: part, bold: false });
    }
  }
  return segments;
}
