import test from 'node:test';
import assert from 'node:assert/strict';
import { resolveTheme, THEME_STORAGE_KEY } from '../src/lib/theme';

test('THEME_STORAGE_KEY is stable for persisted theme preference', () => {
  assert.equal(THEME_STORAGE_KEY, 'mac_theme');
});

test('resolveTheme defaults to light when unset or unrecognized and respects dark', () => {
  assert.equal(resolveTheme(null), 'light');
  assert.equal(resolveTheme(undefined), 'light');
  assert.equal(resolveTheme('unknown'), 'light');
  assert.equal(resolveTheme('light'), 'light');
  assert.equal(resolveTheme('dark'), 'dark');
});
