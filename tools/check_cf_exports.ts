import { promises as fs } from 'fs';
import * as path from 'path';

async function main() {
  const targetFile = path.resolve('cloud_functions', 'src', 'index.ts');
  const requiredExports = [
    'onBookingCreated',
    'onAdminNotificationCreate',
    'onBookingUpdated',
  ];

  try {
    const contents = await fs.readFile(targetFile, 'utf8');
    const missing = requiredExports.filter((fn) => !contents.includes(`export const ${fn}`));

    if (missing.length === 0) {
      console.log('[check_cf_exports] PASS: required exports found.');
      requiredExports.forEach((fn) => console.log(`[check_cf_exports] export detected: ${fn}`));
    } else {
      console.log('[check_cf_exports] FAIL: missing exports ->', missing.join(', '));
      process.exitCode = 1;
    }
  } catch (error) {
    console.error('[check_cf_exports] ERROR reading cloud_functions/src/index.ts');
    console.error(error);
    process.exitCode = 1;
  }
}

main();
