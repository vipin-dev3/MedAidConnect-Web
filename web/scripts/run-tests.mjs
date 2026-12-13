import { readdirSync } from 'node:fs';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';

const testsDir = join(process.cwd(), '.test-dist', 'tests');
const testFiles = readdirSync(testsDir)
  .filter((file) => file.endsWith('.test.js'))
  .map((file) => join(testsDir, file));

if (testFiles.length === 0) {
  console.error('No compiled test files found in .test-dist/tests');
  process.exit(1);
}

const result = spawnSync(process.execPath, ['--test', ...testFiles], {
  stdio: 'inherit',
});

process.exit(result.status ?? 1);
