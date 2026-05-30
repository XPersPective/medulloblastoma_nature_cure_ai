#!/usr/bin/env node

const path = require('path');
const fs = require('fs').promises;
const { ValidatorEngine, loadSchemaFromFile } = require('../core/validators/validate');
const ValidationError = require('../core/errors/ValidationError');

async function main() {
  const args = process.argv.slice(2);
  if (args.length < 2) {
    console.log(
      'Usage: node addk-validate.js <ARTIFACT_TYPE> <path_to_json_file> [path_to_schema_yaml]'
    );
    console.log(
      'Types: MANIFEST, DIRECTIVE_ARTIFACT, REVERSE_SYNC, BLUEPRINT, CONTRACT, DIAGNOSTIC_DATA, ESCALATION_SIGNAL'
    );
    process.exitCode = 1;
    return;
  }

  const artifactType = args[0];
  const targetFile = path.resolve(args[1]);
  // Default schema path if not provided
  const schemaPath = args[2]
    ? path.resolve(args[2])
    : path.join(__dirname, '../core/schemas/addk-schema.yaml');

  try {
    const schemaDoc = await loadSchemaFromFile(schemaPath);
    const engine = new ValidatorEngine();
    engine.initSchema(schemaDoc);

    const jsonData = await fs.readFile(targetFile, 'utf8');
    engine.validateContent(jsonData, artifactType);

    console.log(`[SUCCESS] Validation passed for ${artifactType} (${targetFile})`);
    process.exitCode = 0;
    return;
  } catch (err) {
    console.error(`[FAILED] Validation failed for ${artifactType} (${targetFile})`);

    if (err instanceof ValidationError) {
      if (err.schemaErrors.length > 0) {
        console.error('JSON Schema Errors:');
        err.schemaErrors.forEach((e) => console.error(`  - ${e}`));
      }
      if (err.customErrors.length > 0) {
        console.error('Custom Rule Errors:');
        err.customErrors.forEach((e) => console.error(`  - ${e}`));
      }
    } else {
      console.error(err.message);
    }

    process.exitCode = 1;
    return;
  }
}

main();
