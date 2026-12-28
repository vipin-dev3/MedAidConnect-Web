import test from 'node:test';
import assert from 'node:assert/strict';
import { parseBoldSegments, parseChatBlocks } from '../src/lib/chatbot-format';

test('parseChatBlocks parses Markdown tables cleanly alongside paragraphs and bullets', () => {
  const sample = [
    'Here is the summary table:',
    '| Patient | Condition | Progress |',
    '| :--- | :--- | :--- |',
    '| Vikram Singh | Abdominal Emergency | ₹3,000 / ₹26,800 (11%) |',
    '| Aarav Nair | Cardiac Emergency | ₹1,000 / ₹34,500 (3%) |',
    '- Verified by clinical admin',
  ].join('\n');

  const blocks = parseChatBlocks(sample);
  assert.equal(blocks.length, 3);
  assert.deepEqual(blocks[0], { type: 'paragraph', text: 'Here is the summary table:' });
  assert.equal(blocks[1].type, 'table');
  if (blocks[1].type === 'table') {
    assert.deepEqual(blocks[1].headers, ['Patient', 'Condition', 'Progress']);
    assert.equal(blocks[1].rows.length, 2);
    assert.equal(blocks[1].rows[0][0], 'Vikram Singh');
  }
  assert.deepEqual(blocks[2], { type: 'bullet', text: 'Verified by clinical admin' });
});

test('parseBoldSegments extracts bold markdown spans safely', () => {
  const segments = parseBoldSegments('Donate via **Razorpay Escrow** for **100%** transparency.');
  assert.deepEqual(segments, [
    { text: 'Donate via ', bold: false },
    { text: 'Razorpay Escrow', bold: true },
    { text: ' for ', bold: false },
    { text: '100%', bold: true },
    { text: ' transparency.', bold: false },
  ]);
});
