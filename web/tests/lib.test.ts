import test from 'node:test';
import assert from 'node:assert/strict';
import { getDashboardPath, getRoleLabel } from '../src/lib/auth-utils';
import { getApiErrorMessage } from '../src/lib/api';

test('getDashboardPath routes every role to its dedicated portal', () => {
  assert.equal(getDashboardPath('DONOR'), '/dashboard/donor');
  assert.equal(getDashboardPath('HOSPITAL_ADMIN'), '/dashboard/hospital');
  assert.equal(getDashboardPath('REVIEW_ADMIN'), '/dashboard/review');
  assert.equal(getDashboardPath('SUPER_ADMIN'), '/dashboard/admin');
});

test('getDashboardPath falls back to donor portal for unknown roles', () => {
  assert.equal(getDashboardPath(undefined), '/dashboard/donor');
  assert.equal(getDashboardPath('UNKNOWN_ROLE'), '/dashboard/donor');
});

test('getRoleLabel formats human-readable names for every role', () => {
  assert.equal(getRoleLabel('DONOR'), 'Donor');
  assert.equal(getRoleLabel('HOSPITAL_ADMIN'), 'Hospital Administrator');
  assert.equal(getRoleLabel('REVIEW_ADMIN'), 'Review Administrator');
  assert.equal(getRoleLabel('SUPER_ADMIN'), 'Super Administrator');
  assert.equal(getRoleLabel(undefined), 'Member');
});

test('getApiErrorMessage extracts Error message and falls back cleanly', () => {
  assert.equal(getApiErrorMessage(new Error('Network down'), 'Fallback'), 'Network down');
  assert.equal(getApiErrorMessage(null, 'Fallback'), 'Fallback');
});
