import test from 'node:test';
import assert from 'node:assert/strict';
import { resolveTheme, THEME_STORAGE_KEY } from '../src/lib/theme';

test('THEME_STORAGE_KEY is stable for persisted theme preference', () => {
  assert.equal(THEME_STORAGE_KEY, 'mac_theme');
});

test('resolveTheme defaults to dark when unset or unrecognized and respects light', () => {
  assert.equal(resolveTheme(null), 'dark');
  assert.equal(resolveTheme(undefined), 'dark');
  assert.equal(resolveTheme('unknown'), 'dark');
  assert.equal(resolveTheme('dark'), 'dark');
  assert.equal(resolveTheme('light'), 'light');
});
