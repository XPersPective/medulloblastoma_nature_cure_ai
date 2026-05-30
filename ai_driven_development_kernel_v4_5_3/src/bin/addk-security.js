#!/usr/bin/env node

const { scanFile } = require('../core/validators/security-gates');
const SecurityError = require('../core/errors/SecurityError');

async function main() {
  const args = process.argv.slice(2);
  if (args.length < 1) {
    console.log('Usage: node addk-security.js <file_path>');
    process.exitCode = 1;
    return;
  }

  const targetFile = args[0];

  try {
    await scanFile(targetFile);
    console.log(`[SECURITY GATE PASSED] ${targetFile}`);
    process.exitCode = 0;
    return;
  } catch (err) {
    console.error('[SECURITY GATE FAILED]');
    if (err instanceof SecurityError) {
      err.violations.forEach((v) => console.error(` - ${v}`));
    } else {
      console.error(` - ${err.message}`);
    }
    process.exitCode = 1;
    return;
  }
}

main();
